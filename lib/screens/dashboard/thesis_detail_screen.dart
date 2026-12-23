import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniba/services/search_engine/thesis_search_engine.dart';

/// Halaman detail dokumen skripsi + rekomendasi "Skripsi Serupa" (More Like This).
class ThesisDetailScreen extends StatelessWidget {
  final ThesisDocument doc;
  final ThesisSearchEngine engine;
  final Set<String> highlightStems;
  final void Function(ThesisDocument doc)? onCompare;

  const ThesisDetailScreen({
    super.key,
    required this.doc,
    required this.engine,
    this.highlightStems = const {},
    this.onCompare,
  });

  static const _primary = Color(0xFF1E3A8A);

  @override
  Widget build(BuildContext context) {
    final similar = engine.moreLikeThis(doc.id, limit: 5);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        title: Text(
          'Detail Skripsi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF3B5BDB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _pill(doc.isSubmission ? 'PENGAJUAN' : 'ARSIP ALUMNI'),
                    _pill(doc.prodi),
                    _pill('${doc.year}'),
                    _pill(doc.id),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  doc.title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${doc.author} • NIM ${doc.nim}',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _section(
            icon: Icons.info_outline,
            title: 'Metadata',
            child: Column(
              children: [
                _metaRow('Metode', doc.method),
                _metaRow('Objek / Studi Kasus', doc.caseStudy),
                _metaRow('Status', doc.status),
              ],
            ),
          ),
          _section(
            icon: Icons.description_outlined,
            title: 'Abstrak',
            child: Text(
              doc.abstractText,
              textAlign: TextAlign.justify,
              style: GoogleFonts.poppins(
                fontSize: 12.8,
                height: 1.6,
                color: const Color(0xFF334155),
              ),
            ),
          ),
          if (doc.keywords.isNotEmpty)
            _section(
              icon: Icons.sell_outlined,
              title: 'Kata Kunci',
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: doc.keywords
                    .map(
                      (k) => Chip(
                        label: Text(k, style: GoogleFonts.poppins(fontSize: 11)),
                        backgroundColor: const Color(0xFFEEF2FF),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            ),
          if (onCompare != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    onCompare!(doc);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.compare_arrows, color: Colors.white),
                  label: Text(
                    'Uji Kemiripan dengan Judul Saya',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          _section(
            icon: Icons.auto_awesome,
            title: 'Skripsi Serupa (More Like This)',
            subtitle: 'Diurutkan dengan skor hybrid TF-IDF + konsep semantik',
            child: similar.isEmpty
                ? Text(
                    'Belum ada dokumen serupa.',
                    style: GoogleFonts.poppins(fontSize: 12),
                  )
                : Column(
                    children: similar
                        .map((r) => _similarTile(context, r))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _similarTile(BuildContext context, SimilarityResult r) {
    final color = r.hybrid >= 50
        ? const Color(0xFFEF4444)
        : (r.hybrid >= 25 ? const Color(0xFFF59E0B) : const Color(0xFF10B981));
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ThesisDetailScreen(
            doc: r.doc,
            engine: engine,
            onCompare: onCompare,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${r.hybrid.toStringAsFixed(0)}%',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.doc.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${r.doc.prodi} • ${r.doc.year} • ${r.doc.method}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _metaRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _section({
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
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
              Icon(icon, size: 18, color: _primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 26),
              child: Text(
                subtitle,
                style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
              ),
            ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
