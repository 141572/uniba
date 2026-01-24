import 'package:uniba/models/user.dart';

import '../database/database_helper.dart';
import 'session_service.dart';

class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final SessionService _sessionService = SessionService();

  // Login
  Future<AuthResult> login({
    required String nim,
    required String password,
  }) async {
    try {
      // Validasi input
      if (nim.isEmpty || password.isEmpty) {
        return AuthResult(
          success: false,
          message: 'NIM dan password tidak boleh kosong',
        );
      }

      // Cari user berdasarkan NIM
      final user = await _dbHelper.getUserByNim(nim);

      if (user == null) {
        return AuthResult(success: false, message: 'NIM tidak ditemukan');
      }

      // Verifikasi password
      if (user.password != password) {
        return AuthResult(success: false, message: 'Password salah');
      }

      // Simpan session
      await _sessionService.saveSession(user.id!);

      return AuthResult(success: true, message: 'Login berhasil', user: user);
    } catch (e) {
      return AuthResult(success: false, message: 'Terjadi kesalahan: $e');
    }
  }

  // Register
  Future<AuthResult> register({
    required String nim,
    required String password,
    required String nama,
    required String email,
    String? telepon,
    String? prodi,
    String? semester,
  }) async {
    try {
      // Validasi input
      if (nim.isEmpty || password.isEmpty || nama.isEmpty || email.isEmpty) {
        return AuthResult(
          success: false,
          message: 'NIM, password, nama, dan email wajib diisi',
        );
      }

      // Cek apakah NIM sudah terdaftar
      final existingUser = await _dbHelper.getUserByNim(nim);
      if (existingUser != null) {
        return AuthResult(success: false, message: 'NIM sudah terdaftar');
      }

      // Buat user baru
      final newUser = User(
        nim: nim,
        password: password,
        nama: nama,
        email: email,
        telepon: telepon,
        prodi: prodi,
        semester: semester,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Simpan ke database
      final user = await _dbHelper.createUser(newUser);

      return AuthResult(
        success: true,
        message: 'Registrasi berhasil',
        user: user,
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Terjadi kesalahan: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    await _sessionService.clearSession();
  }

  // Check login status
  Future<bool> isLoggedIn() async {
    return await _sessionService.isLoggedIn();
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    final userId = await _sessionService.getUserId();
    if (userId != null) {
      return await _dbHelper.getUserById(userId);
    }
    return null;
  }
}

// Model untuk response authentication
class AuthResult {
  final bool success;
  final String message;
  final User? user;

  AuthResult({required this.success, required this.message, this.user});
}
