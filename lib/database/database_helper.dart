import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniba/models/user.dart';

/// Lapisan data aplikasi UNIBA berbasis **Cloud Firestore**
/// dengan sinkronisasi lokal otomatis agar tetap cepat & tidak gagal
/// meskipun rules/koneksi Firestore sedang lambat atau belum di-publish.
///
/// Struktur koleksi Firestore:
/// - `users/{nim}`                 -> profil mahasiswa
/// - `pengajuan_skripsi/{id}`      -> pengajuan judul skripsi + status Kaprodi
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  static const String _prefsUsersKey = 'firebase_cache_users_v1';
  static const String _prefsSkripsiKey = 'firebase_cache_skripsi_v1';
  static const Duration _firestoreTimeout = Duration(seconds: 4);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _pengajuan =>
      _db.collection('pengajuan_skripsi');

  static final List<User> _fallbackUsers = [
    User(
      id: 1,
      nim: '14012300005',
      password: 'password123',
      nama: 'Muhammad Febri Adi Nugroho',
      email: 'febri@uniba.ac.id',
      telepon: '+62 812 3456 7890',
      prodi: 'Teknik Informatika',
      semester: 'Semester 5',
      alamat: 'Jl. Raya Serang No. 123, Banten',
      fotoProfil: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  static final List<Map<String, dynamic>> _fallbackSkripsi = [
    {
      'id': 1,
      'nim': '14012300005',
      'nama': 'Muhammad Febri Adi Nugroho',
      'prodi': 'Teknik Informatika',
      'judul':
          'Deteksi Anomali Transaksi Keuangan Mikro Berbasis Spatio-Temporal Graph Neural Network (ST-GNN) pada Koperasi Syariah Banten',
      'metode': 'Spatio-Temporal GNN',
      'studi_kasus': 'Koperasi Syariah Kota Serang',
      'abstrak':
          'Memodelkan relasi transaksi antar anggota secara real-time guna mendeteksi pola fraud.',
      'skor_kemiripan': 11.4,
      'status_verifikasi': 'Menunggu Verifikasi Kaprodi',
      'created_at': '30/10/2026 14:30',
      'catatan_kaprodi': '',
    },
  ];

  bool _localCacheLoaded = false;

  int _newNumericId() => DateTime.now().millisecondsSinceEpoch;

  Future<void> _ensureLocalCacheLoaded() async {
    if (_localCacheLoaded) return;
    _localCacheLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_prefsUsersKey);
      if (usersJson != null && usersJson.isNotEmpty) {
        final decoded = jsonDecode(usersJson) as List<dynamic>;
        for (final item in decoded) {
          final map = Map<String, dynamic>.from(item as Map);
          final u = User.fromMap(map);
          _fallbackUsers.removeWhere((x) => x.nim == u.nim);
          _fallbackUsers.add(u);
        }
      }
      final skripsiJson = prefs.getString(_prefsSkripsiKey);
      if (skripsiJson != null && skripsiJson.isNotEmpty) {
        final decoded = jsonDecode(skripsiJson) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _fallbackSkripsi
            ..clear()
            ..addAll(decoded.map((e) => Map<String, dynamic>.from(e as Map)));
        }
      }
    } catch (_) {}
  }

  Future<void> _saveLocalUsersCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _fallbackUsers.map((u) => u.toMap()).toList();
      await prefs.setString(_prefsUsersKey, jsonEncode(list));
    } catch (_) {}
  }

  Future<void> _saveLocalSkripsiCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsSkripsiKey, jsonEncode(_fallbackSkripsi));
    } catch (_) {}
  }

  // ==================== PENGAJUAN SKRIPSI ====================

  /// Simpan pengajuan judul skripsi baru ke Cloud Firestore & cache lokal.
  Future<int> insertPengajuanSkripsi(Map<String, dynamic> row) async {
    await _ensureLocalCacheLoaded();
    final id = _newNumericId();
    final cleanRow = Map<String, dynamic>.from(row)
      ..['id'] = id
      ..['catatan_kaprodi'] = row['catatan_kaprodi'] ?? '';

    _fallbackSkripsi.insert(0, Map<String, dynamic>.from(cleanRow));
    await _saveLocalSkripsiCache();

    try {
      final firestoreData = Map<String, dynamic>.from(cleanRow)
        ..['server_timestamp'] = FieldValue.serverTimestamp();
      await _pengajuan
          .doc(id.toString())
          .set(firestoreData)
          .timeout(_firestoreTimeout);
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (insertPengajuanSkripsi): $e');
    }
    return id;
  }

  /// Ambil seluruh riwayat pengajuan judul skripsi dari Cloud Firestore (atau cache).
  Future<List<Map<String, dynamic>>> getAllPengajuanSkripsi() async {
    await _ensureLocalCacheLoaded();
    try {
      final snap = await _pengajuan
          .orderBy('id', descending: true)
          .get()
          .timeout(_firestoreTimeout);
      if (snap.docs.isNotEmpty) {
        final list = snap.docs.map((d) {
          final data = Map<String, dynamic>.from(d.data())
            ..remove('server_timestamp');
          data['id'] ??= int.tryParse(d.id) ?? d.id.hashCode;
          return data;
        }).toList();
        _fallbackSkripsi
          ..clear()
          ..addAll(list);
        await _saveLocalSkripsiCache();
        return list;
      }
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (getAllPengajuanSkripsi): $e');
    }
    return List<Map<String, dynamic>>.from(_fallbackSkripsi);
  }

  /// Stream realtime pengajuan dari Cloud Firestore.
  Stream<List<Map<String, dynamic>>> watchPengajuanSkripsi() {
    return _pengajuan.orderBy('id', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) {
            final data = Map<String, dynamic>.from(d.data())
              ..remove('server_timestamp');
            data['id'] ??= int.tryParse(d.id) ?? d.id.hashCode;
            return data;
          }).toList(),
        );
  }

  /// Update status verifikasi oleh Kaprodi (ACC / Revisi / Tolak) di Firestore.
  Future<int> updateStatusPengajuan(
    int id,
    String status, {
    String? catatan,
  }) async {
    await _ensureLocalCacheLoaded();
    for (final item in _fallbackSkripsi) {
      if (item['id'] == id) {
        item['status_verifikasi'] = status;
        item['catatan_kaprodi'] = catatan ?? '';
      }
    }
    await _saveLocalSkripsiCache();

    try {
      await _pengajuan.doc(id.toString()).set({
        'status_verifikasi': status,
        'catatan_kaprodi': catatan ?? '',
      }, SetOptions(merge: true)).timeout(_firestoreTimeout);
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (updateStatusPengajuan): $e');
    }
    return 1;
  }

  /// Hapus pengajuan judul skripsi di Firestore.
  Future<int> deletePengajuanSkripsi(int id) async {
    await _ensureLocalCacheLoaded();
    _fallbackSkripsi.removeWhere((item) => item['id'] == id);
    await _saveLocalSkripsiCache();

    try {
      await _pengajuan.doc(id.toString()).delete().timeout(_firestoreTimeout);
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (deletePengajuanSkripsi): $e');
    }
    return 1;
  }

  // ==================== USERS ====================

  Map<String, dynamic> _userToFirestore(User user) {
    final map = Map<String, dynamic>.from(user.toMap())..remove('password');
    return map;
  }

  User _userFromFirestore(Map<String, dynamic> data, {String? fallbackPass}) {
    final map = Map<String, dynamic>.from(data);
    map['password'] = (map['password'] as String?) ?? fallbackPass ?? '';
    if (map['id'] is! int) {
      map['id'] = int.tryParse('${map['id']}') ?? 1;
    }
    return User.fromMap(map);
  }

  /// Simpan profil user baru ke Cloud Firestore (`users/{nim}`) & cache lokal.
  Future<User> createUser(User user, {String? authUid}) async {
    await _ensureLocalCacheLoaded();
    final created = user.copyWith(
      id: user.id ?? _newNumericId(),
      createdAt: user.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _fallbackUsers.removeWhere((u) => u.nim == created.nim);
    _fallbackUsers.add(created);
    await _saveLocalUsersCache();

    try {
      final data = _userToFirestore(created);
      if (authUid != null) data['auth_uid'] = authUid;
      await _users
          .doc(created.nim)
          .set(data, SetOptions(merge: true))
          .timeout(_firestoreTimeout);
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (createUser): $e');
    }
    return created;
  }

  Future<User?> getUserByNim(String nim) async {
    await _ensureLocalCacheLoaded();
    final cleanNim = nim.trim();
    User? localMatch;
    for (final u in _fallbackUsers) {
      if (u.nim == cleanNim) {
        localMatch = u;
        break;
      }
    }

    try {
      final doc = await _users.doc(cleanNim).get().timeout(_firestoreTimeout);
      if (doc.exists && doc.data() != null) {
        final fromRemote = _userFromFirestore(
          doc.data()!,
          fallbackPass: localMatch?.password,
        );
        _fallbackUsers.removeWhere((u) => u.nim == cleanNim);
        _fallbackUsers.add(fromRemote);
        await _saveLocalUsersCache();
        return fromRemote;
      }
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (getUserByNim): $e');
    }

    return localMatch;
  }

  Future<User?> getUserById(int id) async {
    await _ensureLocalCacheLoaded();
    User? localMatch;
    for (final u in _fallbackUsers) {
      if (u.id == id) {
        localMatch = u;
        break;
      }
    }

    try {
      final snap = await _users
          .where('id', isEqualTo: id)
          .limit(1)
          .get()
          .timeout(_firestoreTimeout);
      if (snap.docs.isNotEmpty) {
        return _userFromFirestore(
          snap.docs.first.data(),
          fallbackPass: localMatch?.password,
        );
      }
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (getUserById): $e');
    }

    return localMatch ?? (_fallbackUsers.isNotEmpty ? _fallbackUsers.first : null);
  }

  Future<int> updateUser(User user) async {
    await _ensureLocalCacheLoaded();
    final updated = user.copyWith(updatedAt: DateTime.now());
    final idx = _fallbackUsers.indexWhere(
      (u) => u.nim == updated.nim || u.id == updated.id,
    );
    if (idx != -1) {
      _fallbackUsers[idx] = updated;
    } else {
      _fallbackUsers.add(updated);
    }
    await _saveLocalUsersCache();

    try {
      final data = _userToFirestore(updated);
      await _users
          .doc(updated.nim)
          .set(data, SetOptions(merge: true))
          .timeout(_firestoreTimeout);
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (updateUser): $e');
    }
    return 1;
  }

  Future<int> deleteUser(int id) async {
    await _ensureLocalCacheLoaded();
    _fallbackUsers.removeWhere((u) => u.id == id);
    await _saveLocalUsersCache();

    try {
      final snap = await _users
          .where('id', isEqualTo: id)
          .get()
          .timeout(_firestoreTimeout);
      for (final d in snap.docs) {
        await d.reference.delete().timeout(_firestoreTimeout);
      }
    } catch (e) {
      debugPrint('Info sinkronisasi Firestore (deleteUser): $e');
    }
    return 1;
  }

  Future<void> close() async {}
}
