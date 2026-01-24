import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InformasiPage extends StatelessWidget {
  const InformasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),

      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Informasi diperbarui'),
              duration: Duration(seconds: 1),
            ),
          );
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
          children: [
            _buildPostCard(
              profileName: 'UNIBA Official',
              profileImage: Icons.school,
              timeAgo: '2 jam yang lalu',
              postImage: Icons.event,
              postImageColor: Colors.blue,
              caption: 'Pendaftaran Seminar Nasional IT 2026',
              description:
                  'Yuk daftarkan dirimu untuk mengikuti Seminar Nasional Teknologi Informasi 2026! Tema: "AI & Machine Learning in Modern Era".\n\n📅 Tanggal: 15 Februari 2026\n📍 Lokasi: Auditorium UNIBA\n💰 HTM: Gratis untuk mahasiswa',
            ),
            _buildPostCard(
              profileName: 'Himpunan Teknik Informatika',
              profileImage: Icons.groups,
              timeAgo: '5 jam yang lalu',
              postImage: Icons.code,
              postImageColor: Colors.green,
              caption: 'Workshop: Flutter Development',
              description:
                  'Halo teman-teman! 🎉\n\nHMTI mengadakan workshop Flutter Development untuk pemula.\n\n✨ Materi:\n- Dasar Flutter\n- State Management\n- API Integration\n\n📆 Sabtu, 25 Januari 2026\n⏰ 09:00 - 15:00 WIB\n📍 Lab Komputer 1\n\nDaftar sekarang, slot terbatas!',
            ),
            _buildPostCard(
              profileName: 'Perpustakaan UNIBA',
              profileImage: Icons.local_library,
              timeAgo: '1 hari yang lalu',
              postImage: Icons.book,
              postImageColor: Colors.orange,
              caption: 'Buku Baru Telah Tiba! 📚',
              description:
                  'Perpustakaan UNIBA telah menambah koleksi buku terbaru:\n\n📖 Clean Code - Robert C. Martin\n📖 Design Patterns - Gang of Four\n📖 The Pragmatic Programmer\n📖 Introduction to Algorithms\n\nYuk kunjungi perpustakaan dan pinjam bukunya sekarang!',
            ),
            _buildPostCard(
              profileName: 'Unit Kemahasiswaan',
              profileImage: Icons.celebration,
              timeAgo: '2 hari yang lalu',
              postImage: Icons.sports_esports,
              postImageColor: Colors.purple,
              caption: 'Turnamen E-Sport UNIBA Cup 2026',
              description:
                  '🎮 UNIBA E-Sport Tournament 2026!\n\nGame:\n• Mobile Legends\n• PUBG Mobile\n• Free Fire\n• Valorant\n\n🏆 Total hadiah: Rp 50.000.000\n📝 Registrasi: 20-30 Januari\n🎯 Turnamen: 5-10 Februari\n\nDaftar tim kamu sekarang!',
            ),
            _buildPostCard(
              profileName: 'Karir & Alumni UNIBA',
              profileImage: Icons.work,
              timeAgo: '3 hari yang lalu',
              postImage: Icons.business,
              postImageColor: Colors.teal,
              caption: 'Job Fair 2026',
              description:
                  '💼 Job Fair UNIBA 2026\n\nBertemu langsung dengan 50+ perusahaan ternama:\n• Google Indonesia\n• Tokopedia\n• Gojek\n• Bank BCA\n• Telkomsel\n• Dan banyak lagi!\n\n📅 20-21 Februari 2026\n📍 Gedung Serba Guna UNIBA\n\nSiapkan CV terbaikmu!',
            ),
            _buildPostCard(
              profileName: 'BEM UNIBA',
              profileImage: Icons.campaign,
              timeAgo: '4 hari yang lalu',
              postImage: Icons.volunteer_activism,
              postImageColor: Colors.red,
              caption: 'Bakti Sosial: Berbagi untuk Negeri',
              description:
                  '❤️ BEM UNIBA mengajak seluruh mahasiswa untuk berpartisipasi dalam kegiatan bakti sosial.\n\nKegiatan:\n• Donor darah\n• Pembagian sembako\n• Pengajaran gratis\n• Renovasi rumah\n\n📅 Minggu, 26 Januari 2026\n📍 Desa Sukamaju, Banten\n\nMari berbagi kebahagiaan!',
            ),
            _buildPostCard(
              profileName: 'UNIBA Official',
              profileImage: Icons.school,
              timeAgo: '5 hari yang lalu',
              postImage: Icons.auto_awesome,
              postImageColor: Colors.amber,
              caption: 'Pengumuman: Beasiswa Prestasi',
              description:
                  '🎓 Beasiswa Prestasi Semester Genap 2025/2026\n\nSyarat:\n✅ IPK minimal 3.50\n✅ Aktif di organisasi\n✅ Tidak sedang menerima beasiswa lain\n\nKuota: 100 mahasiswa\n💰 Nominal: Full biaya kuliah\n\n📝 Pendaftaran: 23-30 Januari 2026\n🌐 Portal: akademik.uniba.ac.id',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard({
    required String profileName,
    required IconData profileImage,
    required String timeAgo,
    required IconData postImage,
    required Color postImageColor,
    required String caption,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (Profile Info)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF7494EC),
                  child: Icon(profileImage, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profileName,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        timeAgo,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {},
                  iconSize: 20,
                  color: Colors.grey[700],
                ),
              ],
            ),
          ),

          // Post Image (Icon based)
          Container(
            width: double.infinity,
            height: 250,
            color: postImageColor.withOpacity(0.1),
            child: Center(
              child: Icon(postImage, size: 120, color: postImageColor),
            ),
          ),

          // Action Buttons

          // Caption & Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$profileName ',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: caption,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              description,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, size: 26, color: Colors.black87),
    );
  }
}
