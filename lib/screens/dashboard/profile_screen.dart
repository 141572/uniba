// lib/screens/profile_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uniba/database/database_helper.dart';
import 'package:uniba/models/user.dart';
import 'package:uniba/screens/dashboard/edit_profile_screen.dart';
import 'package:uniba/services/auth_service.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  User? _user;
  File? _profileImage;
  bool _isLoading = true;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user =
          await _authService.getCurrentUser() ??
          await _dbHelper.getUserByNim('14012300005') ??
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
          );
      setState(() {
        _user = user;
        if (user.fotoProfil != null && user.fotoProfil!.isNotEmpty) {
          _profileImage = File(user.fotoProfil!);
        }
      });
    } catch (e) {
      setState(() {
        _user = User(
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
        );
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      // Simpan file ke lokal
      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'profile_${_user?.nim}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImage = await File(
        pickedFile.path,
      ).copy('${appDir.path}/$fileName');

      // Update database
      if (_user != null) {
        final updatedUser = _user!.copyWith(fotoProfil: savedImage.path);
        await _dbHelper.updateUser(updatedUser);

        setState(() {
          _user = updatedUser;
          _profileImage = savedImage;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Foto profil berhasil diubah',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'profile_${_user?.nim}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImage = await File(
        pickedFile.path,
      ).copy('${appDir.path}/$fileName');

      if (_user != null) {
        final updatedUser = _user!.copyWith(fotoProfil: savedImage.path);
        await _dbHelper.updateUser(updatedUser);

        setState(() {
          _user = updatedUser;
          _profileImage = savedImage;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Foto profil berhasil diambil',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Ubah Foto Profil',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Take Photo
                Column(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _takePhoto();
                      },
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 30,
                          color: Color(0xFF7494EC),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kamera',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                // Choose from Gallery
                Column(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage();
                      },
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: const Icon(
                          Icons.photo_library,
                          size: 30,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Galeri',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                // Remove Photo
                if (_user?.fotoProfil != null && _user!.fotoProfil!.isNotEmpty)
                  Column(
                    children: [
                      InkWell(
                        onTap: () async {
                          Navigator.pop(context);
                          await _removePhoto();
                        },
                        borderRadius: BorderRadius.circular(15),
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: const Icon(
                            Icons.delete,
                            size: 30,
                            color: Colors.red,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Hapus',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Batal',
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removePhoto() async {
    if (_user != null) {
      // Delete file if exists
      if (_user!.fotoProfil != null) {
        try {
          final file = File(_user!.fotoProfil!);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (e) {
          print('Error deleting file: $e');
        }
      }

      final updatedUser = _user!.copyWith(fotoProfil: null);
      await _dbHelper.updateUser(updatedUser);

      setState(() {
        _user = updatedUser;
        _profileImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Foto profil berhasil dihapus',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF7494EC)),
      );
    }

    if (_user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_off, size: 60, color: Colors.grey),
            const SizedBox(height: 20),
            Text(
              'Data profil tidak ditemukan',
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Color(0xFFE3F2FD)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),

            // Profile Photo with Edit Button
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                GestureDetector(
                  onTap: _showImagePickerDialog,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF7494EC),
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: const Color(0xFF7494EC),
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : null,
                      child: _profileImage == null
                          ? const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF7494EC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, size: 20, color: Colors.white),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Name and NIM
            Text(
              _user!.nama,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Text(
              'NIM: ${_user!.nim}',
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[700]),
            ),

            const SizedBox(height: 30),

            // Edit Profile Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProfileScreen(user: _user!),
                      ),
                    );
                    if (result == true) {
                      await _loadUserData();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7494EC),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.edit),
                  label: Text(
                    'Edit Profile',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Info Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildInfoCard(
                    icon: Icons.email,
                    title: 'Email',
                    value: _user!.email,
                  ),
                  _buildInfoCard(
                    icon: Icons.phone,
                    title: 'Telepon',
                    value: _user!.telepon ?? '-',
                  ),
                  _buildInfoCard(
                    icon: Icons.school,
                    title: 'Program Studi',
                    value: _user!.prodi ?? '-',
                  ),
                  _buildInfoCard(
                    icon: Icons.calendar_today,
                    title: 'Semester',
                    value: _user!.semester ?? '-',
                  ),
                  _buildInfoCard(
                    icon: Icons.location_on,
                    title: 'Alamat',
                    value: _user!.alamat ?? '-',
                  ),
                  _buildInfoCard(
                    icon: Icons.update,
                    title: 'Terakhir Diperbarui',
                    value: _formatDate(""),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF7494EC).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF7494EC), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final dateTime = DateTime.parse(isoDate);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return isoDate;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Apakah Anda yakin ingin logout?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement logout logic
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Logout berhasil',
                    style: GoogleFonts.poppins(),
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(
              'Logout',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
