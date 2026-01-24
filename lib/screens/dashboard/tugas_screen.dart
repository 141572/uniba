import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TugasPage extends StatelessWidget {
  const TugasPage({super.key});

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
          _buildTugasCard(
            judul: 'Membuat Aplikasi Mobile',
            mataKuliah: 'Pemrograman Mobile',
            deadline: '25 Jan 2026',
            status: 'Belum Selesai',
            statusColor: Colors.orange,
          ),
          _buildTugasCard(
            judul: 'ERD Database Perpustakaan',
            mataKuliah: 'Basis Data',
            deadline: '28 Jan 2026',
            status: 'Belum Selesai',
            statusColor: Colors.orange,
          ),
          _buildTugasCard(
            judul: 'Algoritma Sorting',
            mataKuliah: 'Algoritma Pemrograman',
            deadline: '20 Jan 2026',
            status: 'Selesai',
            statusColor: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildTugasCard({
    required String judul,
    required String mataKuliah,
    required String deadline,
    required String status,
    required Color statusColor,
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
              Expanded(
                child: Text(
                  judul,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.poppins(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.book, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                mataKuliah,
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
              const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                'Deadline: $deadline',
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
