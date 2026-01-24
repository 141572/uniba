import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MataKuliahPage extends StatelessWidget {
  const MataKuliahPage({super.key});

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
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMKCard(
            kode: 'TIF101',
            nama: 'Pemrograman Mobile',
            sks: '3 SKS',
            dosen: 'Dr. Ahmad',
            semester: 'Semester 5',
          ),
          _buildMKCard(
            kode: 'TIF102',
            nama: 'Basis Data',
            sks: '3 SKS',
            dosen: 'Prof. Budi',
            semester: 'Semester 5',
          ),
          _buildMKCard(
            kode: 'TIF103',
            nama: 'Algoritma Pemrograman',
            sks: '4 SKS',
            dosen: 'Dr. Citra',
            semester: 'Semester 5',
          ),
          _buildMKCard(
            kode: 'TIF104',
            nama: 'Jaringan Komputer',
            sks: '3 SKS',
            dosen: 'Dr. Doni',
            semester: 'Semester 5',
          ),
        ],
      ),
    );
  }

  Widget _buildMKCard({
    required String kode,
    required String nama,
    required String sks,
    required String dosen,
    required String semester,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF7494EC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  kode,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                sks,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            nama,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                dosen,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.school, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                semester,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
