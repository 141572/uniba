import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniba/services/search_engine/thesis_search_engine.dart';

/// Tab Mode Kaprodi:
/// Memungkinkan Kaprodi meninjau daftar pengajuan judul skripsi mahasiswa,
/// melihat skor kemiripan hybrid & dokumen pembanding terdekat dari Search Engine,
/// serta memberikan keputusan: ACC (Disetujui), Revisi, atau Tolak beserta catatan.
class KaprodiTab extends StatefulWidget {
  final List<Map<String, dynamic>> submissions;
  final ThesisSearchEngine engine;
  final Future<void> Function(int index, String status, String catatan)
  onUpdateStatus;
  final void Function(Map<String, dynamic> item) onInspectSimilarity;

  const KaprodiTab({
    super.key,
    required this.submissions,
    required this.engine,
    required this.onUpdateStatus,
    required this.onInspectSimilarity,
  });

  @override
  State<KaprodiTab> createState() => _KaprodiTabState();
}

class _KaprodiTabState extends State<KaprodiTab> {
  String _filterStatus = 'Semua';

  List<MapEntry<int, Map<String, dynamic>>> get _filteredEntries {
    final all = widget.submissions.asMap().entries.toList();
    if (_filterStatus == 'Semua') return all;
    return all.where((e) {
      final s = (e.value['status_verifikasi'] ?? '').toString().toLowerCase();
      if (_filterStatus == 'Menunggu') {
        return s.contains('menunggu');
      } else if (_filterStatus == 'Disetujui') {
        return s.contains('disetujui') || s.contains('acc oleh kaprodi');
      } else if (_filterStatus == 'Revisi') {
        return s.contains('revisi');
      } else if (_filterStatus == 'Ditolak') {
        return s.contains('ditolak');
      }
      return true;
    }).toList();
  }

  void _openDecisionDialog(
    int index,
    Map<String, dynamic> item,
    String presetDecision,
  ) {
    final noteController = TextEditingController(
      text:
          (item['catatan_kaprodi'] ??
                  _defaultNoteFor(presetDecision, item['skor_kemiripan']))
              .toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          'Keputusan Kaprodi: $presetDecision',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['judul'].toString(),
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteController,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 12.5),
              decoration: InputDecoration(
                labelText: 'Catatan Kaprodi / Saran Pembimbing',
                labelStyle: GoogleFonts.poppins(fontSize: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await widget.onUpdateStatus(
                index,
                presetDecision,
                noteController.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
            ),
            child: Text(
              'Simpan Keputusan',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _defaultNoteFor(String decision, dynamic rawScore) {
    final score = (rawScore is num) ? rawScore.toDouble() : 0.0;
    if (decision.contains('Disetujui')) {
      return 'Judul disetujui (skor kemiripan ${score.toStringAsFixed(1)}% aman). Silakan lanjut menyusun Bab 1–3 bersama dosen pembimbing.';
    }
    if (decision.contains('Revisi')) {
      return 'Judul perlu diperjelas fokus metode atau studi kasusnya agar berbeda dari skripsi terdahulu (${score.toStringAsFixed(1)}%).';
    }
    return 'Judul ditolak karena kemiripan tinggi (${score.toStringAsFixed(1)}%) dengan arsip skripsi UNIBA. Silakan ajukan topik baru.';
  }

  @override
  Widget build(BuildContext context) {
    final entries = _filteredEntries;
    final total = widget.submissions.length;
    final approvedCount = widget.submissions
        .where(
          (e) => (e['status_verifikasi'] ?? '')
              .toString()
              .toLowerCase()
              .contains('disetujui'),
        )
        .length;
    final pendingCount = widget.submissions
        .where(
          (e) => (e['status_verifikasi'] ?? '')
              .toString()
              .toLowerCase()
              .contains('menunggu'),
        )
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ringkasan Verifikasi Kaprodi
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      color: Color(0xFF1E3A8A),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Dashboard Verifikasi Kaprodi',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Kaprodi memeriksa hasil deteksi kemiripan dari Search Engine sebelum menyetujui (ACC), meminta revisi, atau menolak judul skripsi mahasiswa.',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _statBox('Total Masuk', '$total', const Color(0xFF1E3A8A)),
                    const SizedBox(width: 8),
                    _statBox(
                      'Menunggu',
                      '$pendingCount',
                      const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    _statBox(
                      'Disetujui (ACC)',
                      '$approvedCount',
                      const Color(0xFF10B981),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Filter Status
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Semua', 'Menunggu', 'Disetujui', 'Revisi', 'Ditolak']
                  .map((label) {
                    final selected = _filterStatus == label;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          label,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : Colors.black87,
                          ),
                        ),
                        selected: selected,
                        selectedColor: const Color(0xFF1E3A8A),
                        onSelected: (_) =>
                            setState(() => _filterStatus = label),
                      ),
                    );
                  })
                  .toList(),
            ),
          ),

          const SizedBox(height: 12),

          if (entries.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Tidak ada pengajuan pada kategori "$_filterStatus".',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: Colors.grey[600],
                ),
              ),
            )
          else
            ...entries.map((entry) => _buildSubmissionCard(entry.key, entry.value)),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 10.5, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmissionCard(int idx, Map<String, dynamic> item) {
    final skor = (item['skor_kemiripan'] as num?)?.toDouble() ?? 0.0;
    final status = (item['status_verifikasi'] ?? 'Menunggu').toString();
    final catatan = (item['catatan_kaprodi'] ?? '').toString();
    final id = 'SUB-${item['id'] ?? item['judul'].hashCode}';

    // Cari 1 dokumen arsip paling mirip sebagai referensi cepat Kaprodi
    final report = widget.engine.checkSimilarity(
      title: (item['judul'] ?? '').toString(),
      method: (item['metode'] ?? '').toString(),
      caseStudy: (item['studi_kasus'] ?? '').toString(),
      abstractText: (item['abstrak'] ?? '').toString(),
      excludeId: id,
      limit: 1,
    );
    final closest = report.top;

    final badgeColor = skor >= 50
        ? const Color(0xFFEF4444)
        : (skor >= 25 ? const Color(0xFFF59E0B) : const Color(0xFF10B981));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E3A8A),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Kemiripan: ${skor.toStringAsFixed(1)}%',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item['judul'].toString(),
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Mahasiswa: ${item['nama']} (${item['nim']}) • ${item['prodi']}',
            style: GoogleFonts.poppins(fontSize: 11.5, color: Colors.grey[700]),
          ),
          Text(
            'Metode: ${item['metode']} • Studi Kasus: ${item['studi_kasus']} • ${item['created_at']}',
            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
          ),
          if (closest != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.compare_arrows_rounded,
                    size: 16,
                    color: Color(0xFF4F46E5),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Arsip terdekat (${closest.hybrid.toStringAsFixed(1)}%): "${closest.doc.title}" (${closest.doc.author}, ${closest.doc.year})',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF334155),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onInspectSimilarity(item),
                    child: Text(
                      'Bedah',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (catatan.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEFCE8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE047)),
              ),
              child: Text(
                'Catatan Kaprodi: $catatan',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: const Color(0xFF713F12),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openDecisionDialog(
                    idx,
                    item,
                    'Disetujui (ACC oleh Kaprodi)',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF047857),
                    side: const BorderSide(color: Color(0xFF047857)),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 15),
                  label: Text(
                    'ACC',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openDecisionDialog(
                    idx,
                    item,
                    'Perlu Revisi Judul (Kaprodi)',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD97706),
                    side: const BorderSide(color: Color(0xFFD97706)),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  icon: const Icon(Icons.edit_note, size: 15),
                  label: Text(
                    'Revisi',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _openDecisionDialog(idx, item, 'Ditolak oleh Kaprodi'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFDC2626)),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  icon: const Icon(Icons.cancel_outlined, size: 15),
                  label: Text(
                    'Tolak',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
