import 'package:uniba/models/user.dart';

import '../database/database_helper.dart';

class UserService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Get user by ID
  Future<User?> getUserById(int id) async {
    try {
      return await _dbHelper.getUserById(id);
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    required int userId,
    String? nama,
    String? email,
    String? telepon,
    String? prodi,
    String? semester,
    String? alamat,
    String? fotoProfil,
  }) async {
    try {
      final user = await _dbHelper.getUserById(userId);
      if (user == null) return false;

      final updatedUser = user.copyWith(
        nama: nama ?? user.nama,
        email: email ?? user.email,
        telepon: telepon ?? user.telepon,
        prodi: prodi ?? user.prodi,
        semester: semester ?? user.semester,
        alamat: alamat ?? user.alamat,
        fotoProfil: fotoProfil ?? user.fotoProfil,
      );

      await _dbHelper.updateUser(updatedUser);
      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // Update password
  Future<bool> updatePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final user = await _dbHelper.getUserById(userId);
      if (user == null) return false;

      // Verify old password
      if (user.password != oldPassword) {
        return false;
      }

      final updatedUser = user.copyWith(password: newPassword);
      await _dbHelper.updateUser(updatedUser);
      return true;
    } catch (e) {
      print('Error updating password: $e');
      return false;
    }
  }

  // Update foto profil
  Future<bool> updateFotoProfil({required int userId, String? fotoPath}) async {
    try {
      final user = await _dbHelper.getUserById(userId);
      if (user == null) return false;

      final updatedUser = user.copyWith(fotoProfil: fotoPath);
      await _dbHelper.updateUser(updatedUser);
      return true;
    } catch (e) {
      print('Error updating foto profil: $e');
      return false;
    }
  }

  // Delete user account
  Future<bool> deleteAccount(int userId) async {
    try {
      await _dbHelper.deleteUser(userId);
      return true;
    } catch (e) {
      print('Error deleting account: $e');
      return false;
    }
  }
}
