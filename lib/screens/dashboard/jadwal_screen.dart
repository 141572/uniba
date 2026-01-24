import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class JadwalPage extends StatelessWidget {
  const JadwalPage({super.key});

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
          _buildJadwalCard(
            hari: 'Senin',
            waktu: '08:00 - 10:00',
            mataKuliah: 'Pemrograman Mobile',
            ruangan: 'Lab Komputer 1',
            dosen: 'Dr. Ahmad',
          ),
          _buildJadwalCard(
            hari: 'Senin',
            waktu: '10:00 - 12:00',
            mataKuliah: 'Basis Data',
            ruangan: 'Ruang 201',
            dosen: 'Prof. Budi',
          ),
          _buildJadwalCard(
            hari: 'Selasa',
            waktu: '13:00 - 15:00',
            mataKuliah: 'Algoritma Pemrograman',
            ruangan: 'Lab Komputer 2',
            dosen: 'Dr. Citra',
          ),
          _buildJadwalCard(
            hari: 'Rabu',
            waktu: '08:00 - 10:00',
            mataKuliah: 'Jaringan Komputer',
            ruangan: 'Ruang 305',
            dosen: 'Dr. Doni',
          ),
        ],
      ),
    );
  }

  Widget _buildJadwalCard({
    required String hari,
    required String waktu,
    required String mataKuliah,
    required String ruangan,
    required String dosen,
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
                  hari,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                waktu,
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            mataKuliah,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                ruangan,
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
        ],
      ),
    );
  }
}
