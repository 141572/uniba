import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:uniba/models/user.dart';

import '../database/database_helper.dart';
import 'session_service.dart';

/// Autentikasi mahasiswa memakai **Firebase Authentication** (Email/Password)
/// dan **Cloud Firestore** (`users/{nim}`), dilengkapi fallback otomatis jika
/// provider Email/Password di Firebase Console belum diaktifkan.
class AuthService {
  static const String defaultNim = '14012300005';
  static const String defaultPassword = 'password123';
  static const String _authDomain = 'mhs.uniba.ac.id';
  static const Duration _authTimeout = Duration(seconds: 5);

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final SessionService _sessionService = SessionService();

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  static String nimToAuthEmail(String nim) => '${nim.trim()}@$_authDomain';

  static bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  static User _defaultUser({
    String nim = defaultNim,
    String password = defaultPassword,
  }) {
    return User(
      id: 1,
      nim: nim,
      password: password,
      nama: 'Muhammad Febri Adi Nugroho',
      email: 'febri@uniba.ac.id',
      telepon: '+62 812 3456 7890',
      prodi: 'Teknik Informatika',
      semester: 'Semester 5',
      alamat: 'Jl. Raya Serang No. 123, Banten',
      fotoProfil: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // ==================== LOGIN ====================
  Future<AuthResult> login({
    required String nim,
    required String password,
  }) async {
    final cleanNim = nim.trim();

    if (cleanNim.isEmpty || password.isEmpty) {
      return AuthResult(
        success: false,
        message: 'NIM dan password tidak boleh kosong',
      );
    }

    String? authUid;
    bool firebaseAuthVerified = false;

    if (isFirebaseReady) {
      try {
        final cred = await _auth
            .signInWithEmailAndPassword(
              email: nimToAuthEmail(cleanNim),
              password: password,
            )
            .timeout(_authTimeout);
        authUid = cred.user?.uid;
        firebaseAuthVerified = true;
      } on fb.FirebaseAuthException catch (e) {
        debugPrint('FirebaseAuth login info (${e.code}): ${e.message}');
        if (e.code == 'wrong-password') {
          return AuthResult(
            success: false,
            message: cleanNim == defaultNim
                ? 'Password salah (Gunakan: $defaultPassword)'
                : 'Password yang Anda masukkan salah.',
          );
        }
        // Jika akun default belum terdaftar di Firebase Auth, daftarkan otomatis
        if (cleanNim == defaultNim && password == defaultPassword) {
          try {
            final seeded = await _auth
                .createUserWithEmailAndPassword(
                  email: nimToAuthEmail(defaultNim),
                  password: defaultPassword,
                )
                .timeout(_authTimeout);
            authUid = seeded.user?.uid;
            firebaseAuthVerified = true;
          } catch (_) {}
        }
      } catch (e) {
        debugPrint('FirebaseAuth login fallback: $e');
      }
    }

    // Ambil profil dari Cloud Firestore / cache lokal
    User? profile = await _dbHelper.getUserByNim(cleanNim);

    if (profile == null && cleanNim == defaultNim) {
      profile = await _dbHelper.createUser(
        _defaultUser(),
        authUid: authUid,
      );
    }

    if (profile == null) {
      return AuthResult(
        success: false,
        message:
            'NIM $cleanNim belum terdaftar. Silakan gunakan menu Registrasi Mahasiswa Baru.',
      );
    }

    // Jika Firebase Auth belum memverifikasi password (misal provider belum aktif di Console),
    // verifikasi password berdasarkan profil
    if (!firebaseAuthVerified) {
      if (cleanNim == defaultNim && password != defaultPassword) {
        if (profile.password.isNotEmpty && profile.password != password) {
          return AuthResult(
            success: false,
            message: 'Password salah (Gunakan: $defaultPassword)',
          );
        } else if (profile.password.isEmpty) {
          return AuthResult(
            success: false,
            message: 'Password salah (Gunakan: $defaultPassword)',
          );
        }
      } else if (cleanNim != defaultNim &&
          profile.password.isNotEmpty &&
          profile.password != password) {
        return AuthResult(
          success: false,
          message: 'Password yang Anda masukkan salah.',
        );
      }
    }

    await _sessionService.saveSession(profile.id ?? 1, nim: profile.nim);

    return AuthResult(
      success: true,
      message: 'Login berhasil! Selamat datang, ${profile.nama}.',
      user: profile,
    );
  }

  // ==================== REGISTER ====================
  Future<AuthResult> register({
    required String nim,
    required String password,
    required String nama,
    required String email,
    String? telepon,
    String? prodi,
    String? semester,
    String? alamat,
    bool autoLogin = true,
  }) async {
    final cleanNim = nim.trim();
    final cleanNama = nama.trim();
    final cleanEmail = email.trim();

    if (cleanNim.isEmpty ||
        password.isEmpty ||
        cleanNama.isEmpty ||
        cleanEmail.isEmpty) {
      return AuthResult(
        success: false,
        message: 'NIM, password, nama lengkap, dan email wajib diisi',
      );
    }

    // Cek apakah NIM sudah ada di Firestore / cache lokal
    final existing = await _dbHelper.getUserByNim(cleanNim);
    if (existing != null) {
      return AuthResult(
        success: false,
        message: 'NIM $cleanNim sudah terdaftar. Silakan langsung masuk.',
      );
    }

    String? authUid;
    if (isFirebaseReady) {
      try {
        final cred = await _auth
            .createUserWithEmailAndPassword(
              email: nimToAuthEmail(cleanNim),
              password: password,
            )
            .timeout(_authTimeout);
        authUid = cred.user?.uid;
        await cred.user?.updateDisplayName(cleanNama);
        if (!autoLogin) {
          await _auth.signOut();
        }
      } on fb.FirebaseAuthException catch (e) {
        debugPrint('FirebaseAuth register info (${e.code}): ${e.message}');
        if (e.code == 'email-already-in-use') {
          return AuthResult(
            success: false,
            message: 'NIM $cleanNim sudah terdaftar di Firebase. Silakan masuk.',
          );
        } else if (e.code == 'weak-password') {
          return AuthResult(
            success: false,
            message: 'Password terlalu lemah (minimal 6 karakter).',
          );
        }
        // Untuk error konfigurasi Console (operation-not-allowed / configuration-not-found),
        // tetap lanjutkan penyimpanan ke Firestore & cache lokal agar registrasi tidak gagal.
      } catch (e) {
        debugPrint('FirebaseAuth register fallback: $e');
      }
    }

    final newUser = User(
      nim: cleanNim,
      password: password,
      nama: cleanNama,
      email: cleanEmail,
      telepon: (telepon == null || telepon.trim().isEmpty)
          ? '-'
          : telepon.trim(),
      prodi: prodi ?? 'Teknik Informatika',
      semester: semester ?? 'Semester 1',
      alamat: (alamat == null || alamat.trim().isEmpty)
          ? 'Serang, Banten'
          : alamat.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final user = await _dbHelper.createUser(newUser, authUid: authUid);

    if (autoLogin) {
      await _sessionService.saveSession(user.id ?? 1, nim: user.nim);
    }

    return AuthResult(
      success: true,
      message:
          'Registrasi mahasiswa baru berhasil! Selamat datang, ${user.nama}.',
      user: user,
    );
  }

  // ==================== GANTI PASSWORD ====================
  Future<AuthResult> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final user = await getCurrentUser();
      if (user != null) {
        if (user.password.isNotEmpty && user.password != oldPassword) {
          return AuthResult(success: false, message: 'Password lama salah');
        }
        await _dbHelper.updateUser(user.copyWith(password: newPassword));
      }
      if (isFirebaseReady && _auth.currentUser != null) {
        final current = _auth.currentUser!;
        if (current.email != null) {
          final credential = fb.EmailAuthProvider.credential(
            email: current.email!,
            password: oldPassword,
          );
          await current.reauthenticateWithCredential(credential);
          await current.updatePassword(newPassword);
        }
      }
      return AuthResult(success: true, message: 'Password berhasil diubah');
    } on fb.FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        message: 'Gagal mengubah password (${e.code})',
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Gagal mengubah password: $e');
    }
  }

  // ==================== LOGOUT ====================
  Future<void> logout() async {
    try {
      if (isFirebaseReady) await _auth.signOut();
    } catch (_) {}
    await _sessionService.clearSession();
  }

  Future<bool> isLoggedIn() async {
    try {
      if (await _sessionService.isLoggedIn()) return true;
      if (isFirebaseReady && _auth.currentUser != null) return true;
    } catch (_) {}
    return false;
  }

  /// NIM mahasiswa yang sedang login (dari sesi lokal / Firebase Auth).
  Future<String?> currentNim() async {
    final sessionNim = await _sessionService.getNim();
    if (sessionNim != null && sessionNim.isNotEmpty) {
      return sessionNim;
    }
    if (isFirebaseReady) {
      final email = _auth.currentUser?.email;
      if (email != null && email.endsWith('@$_authDomain')) {
        return email.split('@').first;
      }
    }
    return null;
  }

  // ==================== CURRENT USER ====================
  Future<User?> getCurrentUser() async {
    try {
      final nim = await currentNim();
      if (nim != null && nim.isNotEmpty) {
        final u = await _dbHelper.getUserByNim(nim);
        if (u != null) return u;
      }
      final userId = await _sessionService.getUserId();
      if (userId != null) {
        final u = await _dbHelper.getUserById(userId);
        if (u != null) return u;
      }
    } catch (_) {}
    return _defaultUser();
  }
}

// Model untuk response authentication
class AuthResult {
  final bool success;
  final String message;
  final User? user;

  AuthResult({required this.success, required this.message, this.user});
}
