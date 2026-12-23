import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniba/services/search_engine/search_evaluator.dart';
import 'package:uniba/services/search_engine/thesis_search_engine.dart';

/// Tab Evaluasi Kualitas Search Engine (Information Retrieval Evaluation):
/// Membandingkan performa BM25F Leksikal vs BM25F + Ekspansi Semantik AI
/// menggunakan metrik P@5, Recall@10, MAP, nDCG@10, dan MRR pada 16 kueri uji.
class IrEvaluationTab extends StatefulWidget {
  final ThesisSearchEngine engine;
  final void Function(String query) onTryQuery;

  const IrEvaluationTab({
    super.key,
    required this.engine,
    required this.onTryQuery,
  });

  @override
  State<IrEvaluationTab> createState() => _IrEvaluationTabState();
}

class _IrEvaluationTabState extends State<IrEvaluationTab> {
  List<EvalSummary> _summaries = const [];
  int _selectedConfigIndex = 1; // default: BM25F + Semantik

  @override
  void initState() {
    super.initState();
    _runEvaluation();
  }

  void _runEvaluation() {
    final results = SearchEvaluator.runAll(widget.engine);
    setState(() {
      _summaries = results;
      if (_selectedConfigIndex >= _summaries.length) {
        _selectedConfigIndex = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_summaries.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final lexical = _summaries.first;
    final semantic = _summaries.length > 1 ? _summaries[1] : _summaries.first;
    final current = _summaries[_selectedConfigIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kartu Ringkasan Perbandingan BM25F vs BM25F + Semantik
          Container(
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
                    const Icon(
                      Icons.science_outlined,
                      color: Color(0xFF1E3A8A),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Evaluasi Kualitas IR (${SearchEvaluator.testQueries.length} Kueri Uji • ${widget.engine.documentCount} Skripsi)',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Jalankan ulang evaluasi',
                      onPressed: _runEvaluation,
                      icon: const Icon(Icons.refresh, size: 18),
                    ),
                  ],
                ),
                Text(
                  'Perbandingan metrik temu kembali informasi antara pencarian kata kunci biasa (BM25F) dan pencarian dengan perluasan sinonim & akronim (BM25F + Semantik).',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 12),
                _buildComparisonRow(
                  'MAP (Mean Avg Precision)',
                  lexical.map,
                  semantic.map,
                ),
                _buildComparisonRow(
                  'nDCG@10 (Kualitas Urutan)',
                  lexical.meanNdcgAt10,
                  semantic.meanNdcgAt10,
                ),
                _buildComparisonRow(
                  'Recall@10 (Cakupan Temuan)',
                  lexical.meanRecallAt10,
                  semantic.meanRecallAt10,
                ),
                _buildComparisonRow(
                  'Precision@5 (Akurasi Top-5)',
                  lexical.meanPrecisionAt5,
                  semantic.meanPrecisionAt5,
                ),
                _buildComparisonRow(
                  'MRR (Mean Reciprocal Rank)',
                  lexical.mrr,
                  semantic.mrr,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Pilihan Konfigurasi untuk Rincian Per-Kueri
          Row(
            children: List.generate(_summaries.length, (i) {
              final s = _summaries[i];
              final selected = i == _selectedConfigIndex;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 0 ? 8 : 0),
                  child: InkWell(
                    onTap: () => setState(() => _selectedConfigIndex = i),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF1E3A8A)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF1E3A8A)
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            s.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF1E3A8A),
                            ),
                          ),
                          Text(
                            'MAP ${(s.map * 100).toStringAsFixed(1)}% • ${s.elapsed.inMilliseconds} ms',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 12),

          Text(
            'Rincian Hasil Per Kueri Uji (${current.name})',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          ...current.perQuery.map(_buildQueryMetricCard),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String label, double baseVal, double semVal) {
    final diff = (semVal - baseVal) * 100;
    final diffText = diff >= 0
        ? '+${diff.toStringAsFixed(1)}%'
        : '${diff.toStringAsFixed(1)}%';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${(baseVal * 100).toStringAsFixed(1)}% → ',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  color: Colors.grey[700],
                ),
              ),
              Text(
                '${(semVal * 100).toStringAsFixed(1)}%',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E3A8A),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  diffText,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF047857),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: semVal.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF1E3A8A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueryMetricCard(QueryMetrics m) {
    final foundRelevant = m.retrieved
        .take(10)
        .where(m.q.relevant.contains)
        .toList();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '"${m.q.query}"',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => widget.onTryQuery(m.q.query),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search,
                        size: 13,
                        color: Color(0xFF1E3A8A),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Uji',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E3A8A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Text(
            'Topik: ${m.q.note} • Relevan ditemukan: ${foundRelevant.length}/${m.q.relevant.length} (${foundRelevant.join(", ")})',
            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _metricPill('P@5', m.precisionAt5),
              _metricPill('R@10', m.recallAt10),
              _metricPill('AP', m.averagePrecision),
              _metricPill('nDCG', m.ndcgAt10),
              _metricPill('RR', m.reciprocalRank),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricPill(String name, double val) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$name: ${(val * 100).toStringAsFixed(0)}%',
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1E3A8A),
        ),
      ),
    );
  }
}
