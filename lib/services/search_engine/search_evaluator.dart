import 'dart:math' as math;

import 'thesis_search_engine.dart';

/// Satu kueri uji beserta daftar dokumen yang relevan (ground truth / qrels).
class EvalQuery {
  final String query;
  final Set<String> relevant;
  final String note;

  const EvalQuery(this.query, this.relevant, {this.note = ''});
}

/// Metrik untuk satu kueri pada satu konfigurasi.
class QueryMetrics {
  final EvalQuery q;
  final List<String> retrieved;
  final double precisionAt5;
  final double recallAt10;
  final double averagePrecision;
  final double ndcgAt10;
  final double reciprocalRank;

  const QueryMetrics({
    required this.q,
    required this.retrieved,
    required this.precisionAt5,
    required this.recallAt10,
    required this.averagePrecision,
    required this.ndcgAt10,
    required this.reciprocalRank,
  });
}

/// Ringkasan metrik rata-rata untuk satu konfigurasi mesin pencari.
class EvalSummary {
  final String name;
  final String description;
  final List<QueryMetrics> perQuery;
  final Duration elapsed;

  const EvalSummary({
    required this.name,
    required this.description,
    required this.perQuery,
    required this.elapsed,
  });

  double _avg(double Function(QueryMetrics m) f) => perQuery.isEmpty
      ? 0
      : perQuery.map(f).reduce((a, b) => a + b) / perQuery.length;

  double get meanPrecisionAt5 => _avg((m) => m.precisionAt5);
  double get meanRecallAt10 => _avg((m) => m.recallAt10);
  double get map => _avg((m) => m.averagePrecision);
  double get meanNdcgAt10 => _avg((m) => m.ndcgAt10);
  double get mrr => _avg((m) => m.reciprocalRank);
}

/// Evaluator kualitas Search Engine berbasis metrik standar Information Retrieval:
/// Precision@5, Recall@10, MAP, nDCG@10, dan MRR.
class SearchEvaluator {
  SearchEvaluator._();

  /// Kumpulan kueri uji. Relevansi ditentukan manual berdasarkan topik
  /// skripsi (bukan kecocokan kata), sehingga kueri dengan sinonim
  /// menguji kemampuan ekspansi semantik.
  static const List<EvalQuery> testQueries = [
    EvalQuery(
      'diagnosa hama kebun berbasis foto',
      {'A-001', 'A-014', 'A-031', 'A-032'},
      note: 'Sinonim: diagnosa~klasifikasi, foto~citra',
    ),
    EvalQuery('seleksi penerima blt mcdm', {
      'A-002',
      'A-008',
      'A-019',
      'A-030',
      'A-061',
      'A-062',
    }, note: 'Sinonim: blt~bansos, mcdm~spk/saw'),
    EvalQuery(
      'tanggapan warganet sosmed',
      {'A-003', 'A-020', 'A-035', 'A-058'},
      note: 'Sinonim: tanggapan~sentimen, sosmed~twitter',
    ),
    EvalQuery(
      'deteksi anomali finansial',
      {'A-007', 'A-078'},
      note: 'Sinonim: anomali~fraud/kecurangan, finansial~keuangan',
    ),
    EvalQuery('prakiraan harga komoditas', {
      'A-015',
      'A-040',
    }, note: 'Sinonim: prakiraan~peramalan/prediksi'),
    EvalQuery('monitoring air berbasis iot', {
      'A-011',
      'A-041',
      'A-042',
    }, note: 'Akronim IoT -> Internet of Things'),
    EvalQuery('kemiripan dokumen skripsi', {
      'A-013',
      'A-037',
      'A-054',
    }, note: 'Plagiarisme / similarity teks'),
    EvalQuery('pengenalan wajah absensi', {
      'A-021',
      'A-034',
    }, note: 'Sinonim: absensi ~ presensi'),
    EvalQuery('enkripsi data aes', {
      'A-018',
      'A-044',
    }, note: 'Kriptografi & keamanan dokumen'),
    EvalQuery('status gizi balita', {
      'A-012',
      'A-047',
      'A-063',
    }, note: 'Kesehatan anak & stunting'),
    EvalQuery(
      'klasterisasi langganan toko',
      {'A-006', 'A-057'},
      note: 'Sinonim: klasterisasi~clustering/kmeans',
    ),
    EvalQuery('chatbot layanan akademik', {
      'A-025',
      'A-036',
    }, note: 'NLP percakapan kampus'),
    EvalQuery(
      'mesin pencari teks bahasa indonesia',
      {'A-038', 'A-051', 'A-052'},
      note: 'Information retrieval & stemming',
    ),
    EvalQuery('pemetaan lokasi rawan banjir', {
      'A-017',
      'A-064',
    }, note: 'Sistem Informasi Geografis (GIS)'),
    EvalQuery('laporan keuangan umkm', {
      'A-077',
      'A-010',
      'A-005',
    }, note: 'Akuntansi UMKM'),
    EvalQuery('kinerja karyawan motivasi', {
      'A-009',
      'A-072',
    }, note: 'Manajemen SDM'),
  ];

  /// Konfigurasi yang dibandingkan.
  static Map<String, String> get configurations => const {
    'BM25F': 'Pencarian leksikal murni (tanpa perluasan semantik)',
    'BM25F + Semantik': 'BM25F + ekspansi sinonim & akronim (default aplikasi)',
  };

  static List<EvalSummary> runAll(ThesisSearchEngine engine) {
    return [
      run(engine, name: 'BM25F', semantic: false),
      run(engine, name: 'BM25F + Semantik', semantic: true),
    ];
  }

  static EvalSummary run(
    ThesisSearchEngine engine, {
    required String name,
    required bool semantic,
  }) {
    final sw = Stopwatch()..start();
    final per = <QueryMetrics>[];
    for (final q in testQueries) {
      final resp = engine.search(
        q.query,
        semantic: semantic,
        source: 'arsip',
        limit: 10,
        allowCorrection: false,
      );
      final ids = resp.hits.map((h) => h.doc.id).toList();
      per.add(evaluate(q, ids));
    }
    sw.stop();
    return EvalSummary(
      name: name,
      description: configurations[name] ?? '',
      perQuery: per,
      elapsed: sw.elapsed,
    );
  }

  static QueryMetrics evaluate(EvalQuery q, List<String> ranked) {
    final rel = q.relevant;
    final top5 = ranked.take(5).toList();
    final top10 = ranked.take(10).toList();

    final p5 = top5.where(rel.contains).length / 5.0;
    final r10 = rel.isEmpty
        ? 0.0
        : top10.where(rel.contains).length / rel.length;

    // Average Precision
    var hits = 0;
    var sumPrec = 0.0;
    for (var i = 0; i < ranked.length; i++) {
      if (rel.contains(ranked[i])) {
        hits++;
        sumPrec += hits / (i + 1);
      }
    }
    final ap = rel.isEmpty ? 0.0 : sumPrec / rel.length;

    // nDCG@10 (relevansi biner)
    var dcg = 0.0;
    for (var i = 0; i < top10.length; i++) {
      if (rel.contains(top10[i])) dcg += 1 / (math.log(i + 2) / math.ln2);
    }
    var idcg = 0.0;
    for (var i = 0; i < math.min(rel.length, 10); i++) {
      idcg += 1 / (math.log(i + 2) / math.ln2);
    }
    final ndcg = idcg == 0 ? 0.0 : dcg / idcg;

    // Reciprocal Rank
    var rr = 0.0;
    for (var i = 0; i < ranked.length; i++) {
      if (rel.contains(ranked[i])) {
        rr = 1 / (i + 1);
        break;
      }
    }

    return QueryMetrics(
      q: q,
      retrieved: ranked,
      precisionAt5: p5,
      recallAt10: r10,
      averagePrecision: ap,
      ndcgAt10: ndcg,
      reciprocalRank: rr,
    );
  }
}
