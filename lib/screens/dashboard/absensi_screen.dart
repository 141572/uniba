import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  String selectedFilter = 'Semua';
  List<AbsensiData> absensiList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeLocale();
  }

  Future<void> _initializeLocale() async {
    await initializeDateFormatting('id_ID', null);
    _initializeData();
  }

  void _initializeData() {
    setState(() {
      // Data dummy absensi
      absensiList = [
        AbsensiData(
          mataKuliah: 'MANAJEMENT PROYEK TEKNOLOGI INFORMASI',
          dosen: 'R. Hudan Muchtadi S.Kom, MTI.',
          tanggal: DateTime(2026, 1, 20),
          waktu: '08:00 - 10:30',
          status: 'Hadir',
          pertemuan: 1,
          ruangan: 'Lab Komputer 1',
        ),
        AbsensiData(
          mataKuliah: 'KOMPUTASI PARALEL DAN TERDISTRIBUSI',
          dosen: 'Rudianto, S.Kom., M.T.I',
          tanggal: DateTime(2026, 1, 21),
          waktu: '10:30 - 13:00',
          status: 'Hadir',
          pertemuan: 2,
          ruangan: 'R. 301',
        ),
        AbsensiData(
          mataKuliah: 'METODE PENELITIAN',
          dosen: 'SIGIT AULIANA, S.Kom., M.Kom',
          tanggal: DateTime(2026, 1, 22),
          waktu: '13:00 - 15:30',
          status: 'Izin',
          pertemuan: 1,
          ruangan: 'R. 205',
          keterangan: 'Sakit dengan surat dokter',
        ),
        AbsensiData(
          mataKuliah: 'ANALISIS DAN DESAIN PERANGKAT LUNAK',
          dosen: 'HAMDAN, S.Kom, M.Kom',
          tanggal: DateTime(2026, 1, 23),
          waktu: '08:00 - 10:30',
          status: 'Alpha',
          pertemuan: 3,
          ruangan: 'R. 102',
        ),
      ];
      isLoading = false;
    });
  }

  // Statistik kehadiran
  Map<String, int> get statistik {
    if (absensiList.isEmpty) {
      return {'hadir': 0, 'izin': 0, 'alpha': 0, 'total': 0, 'persentase': 0};
    }

    int hadir = absensiList.where((a) => a.status == 'Hadir').length;
    int izin = absensiList.where((a) => a.status == 'Izin').length;
    int alpha = absensiList.where((a) => a.status == 'Alpha').length;
    int total = absensiList.length;

    return {
      'hadir': hadir,
      'izin': izin,
      'alpha': alpha,
      'total': total,
      'persentase': total > 0 ? ((hadir / total) * 100).round() : 0,
    };
  }

  List<AbsensiData> get filteredList {
    if (selectedFilter == 'Semua') return absensiList;
    return absensiList.where((a) => a.status == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Column(
        children: [
          // Header Statistik
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF7494EC),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Column(
              children: [
                // Card Persentase Kehadiran
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Persentase Kehadiran',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${statistik['persentase']}%',
                        style: GoogleFonts.poppins(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: _getPersentaseColor(statistik['persentase']!),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${statistik['hadir']} dari ${statistik['total']} pertemuan',
                        style: GoogleFonts.poppins(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Statistik Detail
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Hadir',
                        statistik['hadir']!,
                        Colors.green,
                        Icons.check_circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        'Izin',
                        statistik['izin']!,
                        Colors.orange,
                        Icons.event_note,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        'Alpha',
                        statistik['alpha']!,
                        Colors.red,
                        Icons.cancel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Hadir'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Izin'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Alpha'),
                ],
              ),
            ),
          ),

          // List Absensi
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada data absensi',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      return _buildAbsensiCard(filteredList[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAbsensiOptionsBottomSheet(context);
        },
        backgroundColor: const Color(0xFF7494EC),
        icon: const Icon(Icons.camera_alt),
        label: const Text('Absen Sekarang'),
      ),
    );
  }

  Widget _buildStatCard(String label, int value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 8),
          Text(
            value.toString(),
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = selectedFilter == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedFilter = label;
        });
      },
      backgroundColor: Colors.grey.shade200,
      selectedColor: const Color(0xFF7494EC),
      labelStyle: GoogleFonts.poppins(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      checkmarkColor: Colors.white,
    );
  }

  Widget _buildAbsensiCard(AbsensiData data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showDetailDialog(data),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      data.mataKuliah,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusBadge(data.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    data.dosen,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(data.tanggal),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    data.waktu,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.meeting_room,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    data.ruangan,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status) {
      case 'Hadir':
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade700;
        icon = Icons.check_circle;
        break;
      case 'Izin':
        backgroundColor = Colors.orange.shade100;
        textColor = Colors.orange.shade700;
        icon = Icons.event_note;
        break;
      case 'Alpha':
        backgroundColor = Colors.red.shade100;
        textColor = Colors.red.shade700;
        icon = Icons.cancel;
        break;
      default:
        backgroundColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 4),
          Text(
            status,
            style: GoogleFonts.poppins(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPersentaseColor(int persentase) {
    if (persentase >= 80) return Colors.green;
    if (persentase >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return DateFormat('EEEE, dd MMMM yyyy').format(date);
    }
  }

  String _formatDateTimeFull(DateTime dateTime) {
    try {
      return DateFormat(
        'EEEE, dd MMMM yyyy\nHH:mm:ss',
        'id_ID',
      ).format(dateTime);
    } catch (e) {
      return DateFormat('EEEE, dd MMMM yyyy\nHH:mm:ss').format(dateTime);
    }
  }

  void _showDetailDialog(AbsensiData data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          data.mataKuliah,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Dosen', data.dosen),
            _buildDetailRow('Pertemuan', 'Ke-${data.pertemuan}'),
            _buildDetailRow('Tanggal', _formatDate(data.tanggal)),
            _buildDetailRow('Waktu', data.waktu),
            _buildDetailRow('Ruangan', data.ruangan),
            _buildDetailRow('Status', data.status),
            if (data.keterangan != null)
              _buildDetailRow('Keterangan', data.keterangan!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Tutup',
              style: GoogleFonts.poppins(color: const Color(0xFF7494EC)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
          const Text(': '),
          Expanded(child: Text(value, style: GoogleFonts.poppins())),
        ],
      ),
    );
  }

  void _showAbsensiOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pilih Metode Absensi',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Opsi Scan Wajah
            _buildAbsensiOption(
              context: context,
              icon: Icons.face,
              title: 'Scan Wajah',
              subtitle: 'Absensi dengan pengenalan wajah',
              color: const Color(0xFF7494EC),
              onTap: () {
                Navigator.pop(context);
                _showFaceScanBottomSheet(context);
              },
            ),
            const SizedBox(height: 12),

            // Opsi Scan QR Code
            _buildAbsensiOption(
              context: context,
              icon: Icons.qr_code_scanner,
              title: 'Scan QR Code',
              subtitle: 'Scan QR yang ditampilkan dosen',
              color: Colors.green,
              onTap: () {
                Navigator.pop(context);
                _showQRScanBottomSheet(context);
              },
            ),
            const SizedBox(height: 12),

            // Opsi Manual (jika diperlukan)
            _buildAbsensiOption(
              context: context,
              icon: Icons.edit,
              title: 'Absensi Manual',
              subtitle: 'Input kode absensi manual',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                _showManualAbsensiDialog(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAbsensiOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  void _showFaceScanBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => FaceScanScreen(
        onSuccess: (String imagePath) {
          Navigator.pop(context);
          _processAbsensi('Face Scan', imagePath);
        },
        onCancel: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showQRScanBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Scan QR Code untuk Absensi',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 250,
              width: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(
                  Icons.qr_code_scanner,
                  size: 120,
                  color: Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Arahkan kamera ke QR Code\nyang ditampilkan oleh dosen',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Fitur scan QR akan segera tersedia',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: const Icon(Icons.camera_alt),
                label: const Text('Buka Kamera'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  void _showManualAbsensiDialog(BuildContext context) {
    final TextEditingController kodeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Absensi Manual',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Masukkan kode absensi yang diberikan oleh dosen',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: kodeController,
              decoration: InputDecoration(
                labelText: 'Kode Absensi',
                hintText: 'Contoh: ABC123',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.key),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (kodeController.text.isNotEmpty) {
                Navigator.pop(context);
                _processAbsensi('Manual', kodeController.text);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text('Absen', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _processAbsensi(String method, String data) {
    // Simulasi proses absensi
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Memproses absensi...',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Simulasi delay
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context);
      _showSuccessDialog(method);
    });
  }

  void _showSuccessDialog(String method) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 64,
                color: Colors.green.shade700,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Absensi Berhasil!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Metode: $method',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatDateTimeFull(DateTime.now()),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                // Tambah data absensi baru di posisi paling atas
                absensiList.insert(
                  0,
                  AbsensiData(
                    mataKuliah: 'MANAJEMEN PROYEK TEKNOLOGI INFORMASI',
                    dosen: 'R. Hudan Muchtadi S.Kom, MTI.',
                    tanggal: DateTime.now(),
                    waktu: DateFormat('HH:mm').format(DateTime.now()),
                    status: 'Hadir',
                    pertemuan: 4,
                    ruangan: 'Lab Komputer 1',
                  ),
                );
              });
            },
            child: Text(
              'OK',
              style: GoogleFonts.poppins(
                color: const Color(0xFF7494EC),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget untuk Face Scan
class FaceScanScreen extends StatefulWidget {
  final Function(String) onSuccess;
  final VoidCallback onCancel;

  const FaceScanScreen({
    super.key,
    required this.onSuccess,
    required this.onCancel,
  });

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _capturedImage;
  bool _isProcessing = false;

  Future<void> _captureImage() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _capturedImage = File(photo.path);
          _isProcessing = true;
        });

        // Simulasi proses face recognition
        await Future.delayed(const Duration(seconds: 2));

        setState(() {
          _isProcessing = false;
        });

        widget.onSuccess(photo.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengambil foto: $e',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Scan Wajah untuk Absensi',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          if (_capturedImage == null)
            Container(
              height: 300,
              width: 300,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF7494EC), width: 2),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade100,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.face, size: 100, color: const Color(0xFF7494EC)),
                  const SizedBox(height: 16),
                  Text(
                    'Posisikan wajah Anda\ndi dalam frame',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          else
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _capturedImage!,
                    height: 300,
                    width: 300,
                    fit: BoxFit.cover,
                  ),
                ),
                if (_isProcessing)
                  Container(
                    height: 300,
                    width: 300,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 16),
                          Text(
                            'Mengenali wajah...',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 24),
          if (_capturedImage == null)
            Column(
              children: [
                Text(
                  'Pastikan wajah Anda terlihat jelas\ndan pencahayaan cukup',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _captureImage,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Ambil Foto'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7494EC),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isProcessing
                        ? null
                        : () {
                            setState(() {
                              _capturedImage = null;
                            });
                          },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Ulangi'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isProcessing
                        ? null
                        : () {
                            widget.onSuccess(_capturedImage!.path);
                          },
                    icon: const Icon(Icons.check),
                    label: const Text('Konfirmasi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _isProcessing ? null : widget.onCancel,
            child: Text('Batal', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }
}

class AbsensiData {
  final String mataKuliah;
  final String dosen;
  final DateTime tanggal;
  final String waktu;
  final String status;
  final int pertemuan;
  final String ruangan;
  final String? keterangan;

  AbsensiData({
    required this.mataKuliah,
    required this.dosen,
    required this.tanggal,
    required this.waktu,
    required this.status,
    required this.pertemuan,
    required this.ruangan,
    this.keterangan,
  });
}
