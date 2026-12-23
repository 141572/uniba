import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniba/screens/dashboard/absensi_screen.dart';
import 'package:uniba/screens/dashboard/informasi_screen.dart';
import 'package:uniba/screens/dashboard/input_matakuliah_screen.dart';
import 'package:uniba/screens/dashboard/jadwal_screen.dart';
import 'package:uniba/screens/dashboard/matakuliah_screen.dart';
import 'package:uniba/screens/dashboard/pengajuan_skripsi_screen.dart';
import 'package:uniba/screens/dashboard/profile_screen.dart';
import 'package:uniba/screens/dashboard/tugas_screen.dart';
import 'package:uniba/services/auth_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _currentPage = 'Beranda';

  Widget _getCurrentPage() {
    switch (_currentPage) {
      case 'Beranda':
        return HomePage(
          onOpenPengajuanSkripsi: () {
            setState(() {
              _currentPage = 'Pengajuan Skripsi';
            });
          },
        );
      case 'Pengajuan Skripsi':
        return const PengajuanSkripsiScreen();
      case 'informasi':
        return InformasiPage();
      case 'Absensi':
        return AbsensiPage();
      case 'Mata Kuliah':
        return MataKuliahPage();
      case 'Input Mata Kuliah':
        return InputMatakuliahScreen();
      case 'Jadwal':
        return JadwalPage();
      case 'Tugas':
        return TugasPage();
      case 'Profil':
        return ProfilPage();
      default:
        return HomePage(
          onOpenPengajuanSkripsi: () {
            setState(() {
              _currentPage = 'Pengajuan Skripsi';
            });
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentPage,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF7494EC),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: Container(
          color: Colors.white,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF7494EC), Color(0xFF9BB6F7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/binabangsa.png',
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.school,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Dashboard UNIBA',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Sistem Pengajuan Skripsi & Kuliah',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDrawerItem(
                icon: Icons.home,
                title: 'Beranda',
                isSelected: _currentPage == 'Beranda',
                onTap: () {
                  setState(() {
                    _currentPage = 'Beranda';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.find_in_page_rounded,
                title: 'Pengajuan Skripsi (AI)',
                isSelected: _currentPage == 'Pengajuan Skripsi',
                onTap: () {
                  setState(() {
                    _currentPage = 'Pengajuan Skripsi';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.info_outline,
                title: 'informasi Seputar Uniba',
                isSelected: _currentPage == 'informasi',
                onTap: () {
                  setState(() {
                    _currentPage = 'informasi';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.present_to_all,
                title: 'Absensi',
                isSelected: _currentPage == 'Absensi',
                onTap: () {
                  setState(() {
                    _currentPage = 'Absensi';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.book,
                title: 'Mata Kuliah',
                isSelected: _currentPage == 'Mata Kuliah',
                onTap: () {
                  setState(() {
                    _currentPage = 'Mata Kuliah';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.calendar_today,
                title: 'Jadwal',
                isSelected: _currentPage == 'Jadwal',
                onTap: () {
                  setState(() {
                    _currentPage = 'Jadwal';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.assignment,
                title: 'Tugas',
                isSelected: _currentPage == 'Tugas',
                onTap: () {
                  setState(() {
                    _currentPage = 'Tugas';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.book,
                title: 'Input Mata Kuliah',
                isSelected: _currentPage == 'Input Mata Kuliah',
                onTap: () {
                  setState(() {
                    _currentPage = 'Input Mata Kuliah';
                  });
                  Navigator.pop(context);
                },
              ),
              const Divider(),
              _buildDrawerItem(
                icon: Icons.person,
                title: 'Profil',
                isSelected: _currentPage == 'Profil',
                onTap: () {
                  setState(() {
                    _currentPage = 'Profil';
                  });
                  Navigator.pop(context);
                },
              ),
              _buildDrawerItem(
                icon: Icons.logout,
                title: 'Logout',
                iconColor: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  _showLogoutDialog();
                },
              ),
            ],
          ),
        ),
      ),
      body: _getCurrentPage(),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    bool isSelected = false,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? const Color(0xFF7494EC)
            : (iconColor ?? Colors.grey[700]),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          color: isSelected ? const Color(0xFF7494EC) : Colors.black,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: const Color(0xFF7494EC).withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onTap: onTap,
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Konfirmasi Logout',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Apakah Anda yakin ingin keluar?',
            style: GoogleFonts.poppins(),
          ),
          actions: [
            TextButton(
              child: Text(
                'Batal',
                style: GoogleFonts.poppins(color: Colors.grey),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                'Logout',
                style: GoogleFonts.poppins(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logout berhasil'),
                    backgroundColor: Colors.green,
                  ),
                );
                AuthService().logout();
                context.goNamed("login");
              },
            ),
          ],
        );
      },
    );
  }
}

// ==================== HALAMAN BERANDA ====================
class HomePage extends StatelessWidget {
  final VoidCallback? onOpenPengajuanSkripsi;

  const HomePage({super.key, this.onOpenPengajuanSkripsi});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Color(0xFFE3F2FD)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          bool isMobile = constraints.maxWidth < 600;
          double padding = isMobile ? 16.0 : 32.0;

          return Padding(
            padding: EdgeInsets.all(padding),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sambutan
                  Center(
                    child: Column(
                      children: [
                        ClipOval(
                          child: Image.asset(
                            'assets/binabangsa.png',
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.school,
                                size: 100,
                                color: Color(0xFF7494EC),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        FutureBuilder(
                          future: AuthService().getCurrentUser(),
                          builder: (context, snapshot) {
                            final namaUser =
                                snapshot.data?.nama ??
                                'Muhammad Febri Adi Nugroho';
                            final nimUser = snapshot.data?.nim ?? '14012300005';
                            final prodiUser =
                                snapshot.data?.prodi ?? 'Teknik Informatika';
                            return Column(
                              children: [
                                Text(
                                  'Selamat Datang, $namaUser!',
                                  style: GoogleFonts.poppins(
                                    fontSize: isMobile ? 15 : 28,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF7494EC,
                                    ).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'NIM: $nimUser • $prodiUser',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF7494EC),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sistem Akademik & Pengajuan Judul Skripsi Universitas Bina Bangsa',
                          style: GoogleFonts.poppins(
                            fontSize: isMobile ? 14 : 16,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: onOpenPengajuanSkripsi,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7494EC),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: Text(
                            'Ajukan & Cek Kemiripan Judul Skripsi (AI)',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Statistik Cards
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isMobile ? 2 : 4,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isMobile ? 1.2 : 1.5,
                    children: [
                      _buildStatCard(
                        icon: Icons.book,
                        title: 'Mata Kuliah Saat ini',
                        value: '7',
                        color: Colors.blue,
                      ),
                      _buildStatCard(
                        icon: Icons.assignment,
                        title: 'Total SKS Saat ini',
                        value: '21',
                        color: Colors.orange,
                      ),
                      _buildStatCard(
                        icon: Icons.check_circle,
                        title: 'keseluruhan sks',
                        value: '80',
                        color: Colors.green,
                      ),
                      _buildStatCard(
                        icon: Icons.notifications,
                        title: 'Pengumuman',
                        value: '3',
                        color: Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Info Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7494EC),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Aktivitas Hari Ini',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        _buildActivityItem(
                          'Pengajuan Judul Skripsi AI siap digunakan',
                        ),
                        _buildActivityItem('3 Kuliah dijadwalkan'),
                        _buildActivityItem('2 Tugas mendekati deadline'),
                        _buildActivityItem('1 Pengingat aktif'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
