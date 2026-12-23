import 'dart:math' as math;

import 'query_parser.dart';
import 'semantic_lexicon.dart';
import 'text_preprocessor.dart';
import 'thesis_document.dart';

export 'query_parser.dart';
export 'thesis_document.dart';

/// Satu hasil pencarian.
class SearchHit {
  final ThesisDocument doc;
  final double score;
  final double relevance; // 0-100, relatif terhadap hasil teratas
  final double coverage; // proporsi term kueri yang ditemukan (0-1)
  final Set<String> matchedTerms; // stem yang cocok persis
  final Set<String> semanticTerms; // stem hasil perluasan semantik yang cocok
  final String snippet;

  const SearchHit({
    required this.doc,
    required this.score,
    required this.relevance,
    required this.coverage,
    required this.matchedTerms,
    required this.semanticTerms,
    required this.snippet,
  });
}

/// Respon pencarian lengkap beserta metadata.
class SearchResponse {
  final String query;
  final List<SearchHit> hits;
  final List<String> queryTerms;
  final List<String> expandedTerms;
  final String? didYouMean;
  final String? correctedFrom;
  final int totalDocuments;
  final int totalMatches;
  final Duration elapsed;
  final ParsedQuery? parsed;
  final Map<String, int> prodiFacets;
  final Map<int, int> yearFacets;

  const SearchResponse({
    required this.query,
    required this.hits,
    required this.queryTerms,
    required this.expandedTerms,
    required this.totalDocuments,
    required this.elapsed,
    this.totalMatches = 0,
    this.didYouMean,
    this.correctedFrom,
    this.parsed,
    this.prodiFacets = const {},
    this.yearFacets = const {},
  });

  static SearchResponse empty(String query, int total) => SearchResponse(
    query: query,
    hits: const [],
    queryTerms: const [],
    expandedTerms: const [],
    totalDocuments: total,
    elapsed: Duration.zero,
  );
}

enum SimilarityVerdict { aman, review, tinggi }

/// Rincian kemiripan judul baru terhadap satu dokumen.
class SimilarityResult {
  final ThesisDocument doc;
  final double lexical; // cosine TF-IDF (0-1)
  final double semantic; // cosine vektor konsep (0-1)
  final double structural; // jaccard bigram judul (0-1)
  final double entity; // kemiripan metode + objek (0-1)
  final double hybrid; // skor akhir (0-100)
  final Set<String> sharedTerms;
  final Set<String> sharedConcepts; // kelompok konsep semantik yang sama
  final Set<String> sharedBigrams; // frasa 2-kata judul yang sama

  const SimilarityResult({
    required this.doc,
    required this.lexical,
    required this.semantic,
    required this.structural,
    required this.entity,
    required this.hybrid,
    required this.sharedTerms,
    this.sharedConcepts = const {},
    this.sharedBigrams = const {},
  });
}

class SimilarityReport {
  final List<SimilarityResult> results;
  final double maxScore;
  final SimilarityVerdict verdict;
  final String recommendation;

  /// Term (stem) yang paling banyak menyumbang kemiripan → saran untuk diganti.
  final List<String> riskyTerms;

  const SimilarityReport({
    required this.results,
    required this.maxScore,
    required this.verdict,
    required this.recommendation,
    this.riskyTerms = const [],
  });

  SimilarityResult? get top => results.isEmpty ? null : results.first;
}

/// Mesin pencari skripsi offline:
/// - Inverted index dengan pembobotan per-field (BM25F)
/// - Perluasan kueri semantik berbasis tesaurus domain
/// - Koreksi ejaan "Mungkin maksud Anda" (Levenshtein)
/// - Autocomplete berbasis kosakata indeks
/// - Deteksi kemiripan judul hybrid (TF-IDF cosine + konsep + struktur + entitas)
class ThesisSearchEngine {
  static const double k1 = 1.2;
  static const double b = 0.75;
  static const double semanticWeight = 0.4;

  static const double thresholdReview = 25.0;
  static const double thresholdTinggi = 50.0;

  static const Map<String, double> fieldWeights = {
    'title': 3.0,
    'keywords': 2.0,
    'method': 2.0,
    'caseStudy': 1.5,
    'abstract': 1.0,
  };

  final Map<String, ThesisDocument> _docs = {};
  final Map<String, Map<String, double>> _docTf = {};
  final Map<String, double> _docLen = {};
  final Map<String, Map<String, double>> _inverted = {};
  final Map<String, Map<String, double>> _docConcepts = {};
  final Map<String, int> _conceptDf = {};
  final Map<String, List<String>> _titleStems = {};
  final Map<String, int> _vocab = {}; // kata asli -> frekuensi
  final Map<String, Map<String, double>> _tfidfCache = {};
  double _avgLen = 1;

  int get documentCount => _docs.length;
  int get vocabularySize => _inverted.length;
  List<ThesisDocument> get documents => _docs.values.toList();

  List<String> get prodiList {
    final set = _docs.values.map((d) => d.prodi).toSet().toList()..sort();
    return set;
  }

  ThesisDocument? getById(String id) => _docs[id];

  // ===================== INDEXING =====================

  void addAll(Iterable<ThesisDocument> docs) {
    for (final d in docs) {
      if (_docs.containsKey(d.id)) _unindex(d.id);
      _docs[d.id] = d;
      _indexDoc(d);
    }
    _refreshStats();
  }

  void add(ThesisDocument doc) => addAll([doc]);

  void remove(String id) {
    if (!_docs.containsKey(id)) return;
    _unindex(id);
    _docs.remove(id);
    _refreshStats();
  }

  /// Indexing inkremental: hanya dokumen baru yang diproses.
  void _indexDoc(ThesisDocument doc) {
    final tf = _weightedTf(
      title: doc.title,
      keywords: doc.keywords.join(' '),
      method: doc.method,
      caseStudy: doc.caseStudy,
      abstractText: doc.abstractText,
    );
    _docTf[doc.id] = tf;
    _docLen[doc.id] = tf.values.fold(0.0, (a, v) => a + v);
    tf.forEach((term, w) {
      _inverted.putIfAbsent(term, () => {})[doc.id] = w;
    });

    final allStems = TextPreprocessor.process(
      '${doc.title} ${doc.method} ${doc.keywords.join(' ')} ${doc.abstractText}',
    );
    final concepts = SemanticLexicon.conceptVector(allStems);
    _docConcepts[doc.id] = concepts;
    for (final c in concepts.keys) {
      _conceptDf[c] = (_conceptDf[c] ?? 0) + 1;
    }

    _titleStems[doc.id] = TextPreprocessor.process(doc.title);

    for (final w in TextPreprocessor.contentWords(
      '${doc.title} ${doc.method} ${doc.keywords.join(' ')}',
    )) {
      _vocab[w] = (_vocab[w] ?? 0) + 1;
    }
  }

  void _unindex(String id) {
    final doc = _docs[id];
    final tf = _docTf.remove(id);
    _docLen.remove(id);
    tf?.keys.forEach((term) {
      final postings = _inverted[term];
      postings?.remove(id);
      if (postings != null && postings.isEmpty) _inverted.remove(term);
    });
    final concepts = _docConcepts.remove(id);
    concepts?.keys.forEach((c) {
      final v = (_conceptDf[c] ?? 1) - 1;
      if (v <= 0) {
        _conceptDf.remove(c);
      } else {
        _conceptDf[c] = v;
      }
    });
    _titleStems.remove(id);
    if (doc != null) {
      for (final w in TextPreprocessor.contentWords(
        '${doc.title} ${doc.method} ${doc.keywords.join(' ')}',
      )) {
        final v = (_vocab[w] ?? 1) - 1;
        if (v <= 0) {
          _vocab.remove(w);
        } else {
          _vocab[w] = v;
        }
      }
    }
  }

  void _refreshStats() {
    // IDF berubah ketika korpus berubah → cache TF-IDF dikosongkan.
    _tfidfCache.clear();
    _avgLen = _docLen.isEmpty
        ? 1
        : _docLen.values.fold(0.0, (a, v) => a + v) / _docLen.length;
  }

  Map<String, double> _weightedTf({
    required String title,
    String keywords = '',
    String method = '',
    String caseStudy = '',
    String abstractText = '',
  }) {
    final tf = <String, double>{};
    void addField(String text, double weight) {
      for (final t in TextPreprocessor.process(text)) {
        tf[t] = (tf[t] ?? 0) + weight;
      }
    }

    addField(title, fieldWeights['title']!);
    addField(keywords, fieldWeights['keywords']!);
    addField(method, fieldWeights['method']!);
    addField(caseStudy, fieldWeights['caseStudy']!);
    addField(abstractText, fieldWeights['abstract']!);
    return tf;
  }

  // ===================== SCORING HELPERS =====================

  double _idf(String term) {
    final n = _inverted[term]?.length ?? 0;
    final total = _docs.length;
    return math.log(1 + (total - n + 0.5) / (n + 0.5));
  }

  double _bm25(String term, String docId) {
    final tf = _docTf[docId]?[term];
    if (tf == null || tf == 0) return 0;
    final len = _docLen[docId] ?? _avgLen;
    final norm = tf * (k1 + 1) / (tf + k1 * (1 - b + b * len / _avgLen));
    return _idf(term) * norm;
  }

  Map<String, double> _tfidf(Map<String, double> tf) {
    final v = <String, double>{};
    tf.forEach((t, f) {
      final idf = _idf(t);
      if (idf > 0) v[t] = (1 + math.log(f)) * idf;
    });
    return v;
  }

  Map<String, double> _docTfidf(String id) =>
      _tfidfCache.putIfAbsent(id, () => _tfidf(_docTf[id] ?? const {}));

  Map<String, double> _conceptTfidf(Map<String, double> concepts) {
    final total = _docs.length;
    final v = <String, double>{};
    concepts.forEach((c, f) {
      final df = _conceptDf[c] ?? 0;
      v[c] = (1 + math.log(f)) * math.log(1 + (total + 1) / (df + 1));
    });
    return v;
  }

  static double cosine(Map<String, double> a, Map<String, double> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final small = a.length <= b.length ? a : b;
    final large = identical(small, a) ? b : a;
    double dot = 0;
    small.forEach((k, v) {
      final o = large[k];
      if (o != null) dot += v * o;
    });
    if (dot == 0) return 0;
    double na = 0, nb = 0;
    for (final v in a.values) {
      na += v * v;
    }
    for (final v in b.values) {
      nb += v * v;
    }
    return dot / (math.sqrt(na) * math.sqrt(nb));
  }

  static double jaccard(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final inter = a.intersection(b).length;
    return inter / a.union(b).length;
  }

  static Set<String> _bigrams(List<String> tokens) {
    final out = <String>{};
    for (var i = 0; i < tokens.length - 1; i++) {
      out.add('${tokens[i]} ${tokens[i + 1]}');
    }
    return out;
  }

  // ===================== SEARCH =====================

  SearchResponse search(
    String query, {
    bool semantic = true,
    String? prodi,
    String? source,
    int? yearFrom,
    int? yearTo,
    bool sortByYear = false,
    int limit = 50,
    bool allowCorrection = true,
  }) {
    final sw = Stopwatch()..start();
    final parsed = QueryParser.parse(query);
    final qTerms = TextPreprocessor.process(parsed.scoringText).toSet().toList();
    final excludedStems = parsed.excluded
        .expand((e) => TextPreprocessor.process(e))
        .toSet();
    final yFrom = parsed.yearFrom ?? yearFrom;
    final yTo = parsed.yearTo ?? yearTo;

    // Kueri hanya berisi filter (mis. "tahun:2024" / "prodi:akuntansi")
    final filterOnly = qTerms.isEmpty && parsed.hasOperators;
    if (qTerms.isEmpty && !filterOnly) {
      return SearchResponse.empty(query, _docs.length);
    }

    final didYouMean = parsed.hasOperators ? null : _suggestCorrection(query);
    final expanded = semantic
        ? SemanticLexicon.expand(qTerms)
              .where((t) => _inverted.containsKey(t))
              .toSet()
        : <String>{};

    final normQuery = TextPreprocessor.normalize(parsed.freeText);
    final raw = <_RawHit>[];

    for (final doc in _docs.values) {
      if (prodi != null && doc.prodi != prodi) continue;
      if (source != null && doc.source != source) continue;
      if (yFrom != null && doc.year < yFrom) continue;
      if (yTo != null && doc.year > yTo) continue;
      if (!_passesOperators(doc, parsed, excludedStems)) continue;

      if (filterOnly) {
        raw.add(_RawHit(doc, 1.0, 1.0, <String>{}, <String>{}));
        continue;
      }

      double score = 0;
      final matched = <String>{};
      final semMatched = <String>{};

      for (final t in qTerms) {
        final s = _bm25(t, doc.id);
        if (s > 0) {
          score += s;
          matched.add(t);
        }
      }
      for (final t in expanded) {
        final s = _bm25(t, doc.id);
        if (s > 0) {
          score += semanticWeight * s;
          semMatched.add(t);
        }
      }
      if (score <= 0) continue;

      final coverage = matched.length / qTerms.length;
      // Bonus cakupan: dokumen yang memuat lebih banyak term kueri diutamakan
      score *= 0.6 + 0.4 * coverage;
      // Bonus frasa: kueri muncul utuh di judul
      if (normQuery.length > 3 &&
          TextPreprocessor.normalize(doc.title).contains(normQuery)) {
        score *= 1.5;
      }
      if (parsed.phrases.isNotEmpty) score *= 1.3;

      raw.add(_RawHit(doc, score, coverage, matched, semMatched));
    }

    raw.sort((a, b) => b.score.compareTo(a.score));
    final top = raw.isEmpty ? 1.0 : raw.first.score;

    final prodiFacets = <String, int>{};
    final yearFacets = <int, int>{};
    for (final r in raw) {
      prodiFacets[r.doc.prodi] = (prodiFacets[r.doc.prodi] ?? 0) + 1;
      yearFacets[r.doc.year] = (yearFacets[r.doc.year] ?? 0) + 1;
    }

    var hits = raw.take(limit).map((r) {
      return SearchHit(
        doc: r.doc,
        score: r.score,
        relevance: (r.score / top * 100).clamp(0, 100).toDouble(),
        coverage: r.coverage,
        matchedTerms: r.matched,
        semanticTerms: r.semMatched,
        snippet: _snippet(r.doc.abstractText, {...r.matched, ...r.semMatched}),
      );
    }).toList();

    if (sortByYear || filterOnly) {
      hits.sort((a, b) => b.doc.year.compareTo(a.doc.year));
    }

    sw.stop();

    // Jika tidak ada hasil tapi ada koreksi ejaan, cari otomatis dengan koreksi
    if (hits.isEmpty && didYouMean != null && allowCorrection) {
      final corrected = search(
        didYouMean,
        semantic: semantic,
        prodi: prodi,
        source: source,
        yearFrom: yearFrom,
        yearTo: yearTo,
        sortByYear: sortByYear,
        limit: limit,
        allowCorrection: false,
      );
      return SearchResponse(
        query: didYouMean,
        hits: corrected.hits,
        queryTerms: corrected.queryTerms,
        expandedTerms: corrected.expandedTerms,
        totalDocuments: _docs.length,
        totalMatches: corrected.totalMatches,
        elapsed: sw.elapsed + corrected.elapsed,
        correctedFrom: query,
        parsed: corrected.parsed,
        prodiFacets: corrected.prodiFacets,
        yearFacets: corrected.yearFacets,
      );
    }

    return SearchResponse(
      query: query,
      hits: hits,
      queryTerms: qTerms,
      expandedTerms: expanded.toList(),
      totalDocuments: _docs.length,
      totalMatches: raw.length,
      elapsed: sw.elapsed,
      didYouMean: didYouMean,
      parsed: parsed,
      prodiFacets: prodiFacets,
      yearFacets: yearFacets,
    );
  }

  bool _passesOperators(
    ThesisDocument doc,
    ParsedQuery parsed,
    Set<String> excludedStems,
  ) {
    if (excludedStems.isNotEmpty) {
      final terms = _docTf[doc.id]?.keys ?? const <String>[];
      if (terms.any(excludedStems.contains)) return false;
    }
    if (parsed.phrases.isNotEmpty) {
      final full = TextPreprocessor.normalize(
        '${doc.title} ${doc.abstractText} ${doc.method} ${doc.caseStudy} ${doc.keywords.join(' ')}',
      );
      for (final p in parsed.phrases) {
        if (!full.contains(TextPreprocessor.normalize(p))) return false;
      }
    }
    bool fieldHas(String fieldText, String value) {
      final norm = TextPreprocessor.normalize(fieldText);
      final aug = SemanticLexicon.augmentAcronyms(norm);
      final v = TextPreprocessor.normalize(value);
      return norm.contains(v) || aug.contains(v);
    }

    for (final e in parsed.fields.entries) {
      switch (e.key) {
        case 'metode':
          if (!fieldHas('${doc.method} ${doc.keywords.join(' ')}', e.value)) {
            return false;
          }
          break;
        case 'prodi':
          if (!fieldHas(doc.prodi, e.value)) return false;
          break;
        case 'penulis':
          if (!fieldHas(doc.author, e.value)) return false;
          break;
        case 'objek':
          if (!fieldHas(doc.caseStudy, e.value)) return false;
          break;
      }
    }
    return true;
  }

  // ===================== MORE LIKE THIS =====================

  /// Rekomendasi skripsi serupa: 0.6 cosine TF-IDF + 0.4 cosine konsep.
  List<SimilarityResult> moreLikeThis(String docId, {int limit = 5}) {
    final base = _docs[docId];
    if (base == null) return const [];
    final r = checkSimilarity(
      title: base.title,
      method: base.method,
      caseStudy: base.caseStudy,
      abstractText: base.abstractText,
      excludeId: docId,
      limit: limit,
    );
    return r.results;
  }

  /// Jumlah dokumen per prodi & tahun di seluruh korpus.
  Map<String, int> get corpusProdiStats {
    final m = <String, int>{};
    for (final d in _docs.values) {
      m[d.prodi] = (m[d.prodi] ?? 0) + 1;
    }
    return m;
  }

  List<int> get years {
    final ys = _docs.values.map((d) => d.year).toSet().toList()..sort();
    return ys;
  }

  String _snippet(String text, Set<String> terms, {int maxLen = 200}) {
    if (text.isEmpty) return '';
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    var best = sentences.isEmpty ? text : sentences.first;
    var bestScore = -1;
    for (final s in sentences) {
      final score = TextPreprocessor.process(
        s,
      ).where((t) => terms.contains(t)).length;
      if (score > bestScore) {
        bestScore = score;
        best = s;
      }
    }
    best = best.trim();
    return best.length > maxLen ? '${best.substring(0, maxLen)}…' : best;
  }

  // ===================== SPELL CORRECTION =====================

  String? _suggestCorrection(String query) {
    final words = TextPreprocessor.tokenize(query);
    var changed = false;
    final out = <String>[];
    for (final w in words) {
      if (w.length < 4 ||
          TextPreprocessor.stopwords.contains(w) ||
          _inverted.containsKey(TextPreprocessor.stem(w)) ||
          SemanticLexicon.acronyms.containsKey(w)) {
        out.add(w);
        continue;
      }
      final fix = _closestWord(w);
      if (fix != null && fix != w) {
        out.add(fix);
        changed = true;
      } else {
        out.add(w);
      }
    }
    return changed ? out.join(' ') : null;
  }

  String? _closestWord(String word) {
    final maxDist = word.length <= 5 ? 1 : 2;
    String? best;
    var bestDist = maxDist + 1;
    var bestFreq = 0;
    for (final entry in _vocab.entries) {
      final cand = entry.key;
      if ((cand.length - word.length).abs() > maxDist) continue;
      final d = _levenshtein(word, cand, maxDist);
      if (d > maxDist) continue;
      if (d < bestDist || (d == bestDist && entry.value > bestFreq)) {
        best = cand;
        bestDist = d;
        bestFreq = entry.value;
      }
    }
    return best;
  }

  static int _levenshtein(String a, String b, int maxDist) {
    if (a == b) return 0;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0);
      cur[0] = i;
      var rowMin = cur[0];
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        cur[j] = math.min(
          math.min(cur[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
        rowMin = math.min(rowMin, cur[j]);
      }
      if (rowMin > maxDist) return maxDist + 1;
      prev = cur;
    }
    return prev[b.length];
  }

  // ===================== AUTOCOMPLETE =====================

  /// Saran pelengkapan kueri berdasarkan kata terakhir yang sedang diketik.
  List<String> suggest(String input, {int limit = 6}) {
    final text = input.toLowerCase();
    if (text.trim().length < 2) return const [];
    final endsWithSpace = text.endsWith(' ');
    final words = TextPreprocessor.tokenize(text);
    if (words.isEmpty || endsWithSpace) return const [];

    final prefix = words.last;
    final head = words.sublist(0, words.length - 1).join(' ');
    final candidates =
        _vocab.entries
            .where((e) => e.key.startsWith(prefix) && e.key != prefix)
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return candidates
        .take(limit)
        .map((e) => head.isEmpty ? e.key : '$head ${e.key}')
        .toList();
  }

  /// Kata kunci paling sering muncul (untuk "Topik Populer").
  List<String> popularTerms({int limit = 10}) {
    final entries = _vocab.entries.where((e) => e.key.length > 3).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).map((e) => e.key).toList();
  }

  // ===================== SIMILARITY CHECK =====================

  SimilarityReport checkSimilarity({
    required String title,
    String method = '',
    String caseStudy = '',
    String abstractText = '',
    String? excludeId,
    int limit = 5,
  }) {
    final qTf = _weightedTf(
      title: title,
      method: method,
      caseStudy: caseStudy,
      abstractText: abstractText,
    );
    if (qTf.isEmpty || _docs.isEmpty) {
      return const SimilarityReport(
        results: [],
        maxScore: 0,
        verdict: SimilarityVerdict.aman,
        recommendation: 'Ketik judul untuk mulai memeriksa kemiripan.',
      );
    }

    final qVec = _tfidf(qTf);
    final qConcept = _conceptTfidf(
      SemanticLexicon.conceptVector(
        TextPreprocessor.process('$title $method $abstractText'),
      ),
    );
    final qTitle = TextPreprocessor.process(title);
    final qBigrams = _bigrams(qTitle);
    final qTitleSet = qTitle.toSet();
    final qMethod = TextPreprocessor.process(method).toSet();
    final qCase = TextPreprocessor.process(caseStudy).toSet();
    final hasEntity = qMethod.isNotEmpty || qCase.isNotEmpty;

    final results = <SimilarityResult>[];
    for (final doc in _docs.values) {
      if (doc.id == excludeId) continue;

      final lexical = cosine(qVec, _docTfidf(doc.id));
      final semantic = cosine(
        qConcept,
        _conceptTfidf(_docConcepts[doc.id] ?? const {}),
      );
      final dTitle = _titleStems[doc.id] ?? const [];
      final structural =
          0.5 * jaccard(qBigrams, _bigrams(dTitle)) +
          0.5 * jaccard(qTitleSet, dTitle.toSet());

      double entity = 0;
      if (hasEntity) {
        final mSim = jaccard(
          qMethod,
          TextPreprocessor.process(doc.method).toSet(),
        );
        final cSim = jaccard(
          qCase,
          TextPreprocessor.process(doc.caseStudy).toSet(),
        );
        entity = 0.5 * mSim + 0.5 * cSim;
      }

      double hybrid;
      if (hasEntity) {
        hybrid =
            0.45 * lexical + 0.30 * semantic + 0.15 * structural + 0.10 * entity;
      } else {
        hybrid = (0.45 * lexical + 0.30 * semantic + 0.15 * structural) / 0.90;
      }

      final shared = qTf.keys.toSet().intersection(
        (_docTf[doc.id] ?? const {}).keys.toSet(),
      );
      final sharedConcepts = qConcept.keys.toSet().intersection(
        (_docConcepts[doc.id] ?? const {}).keys.toSet(),
      );
      final sharedBigrams = qBigrams.intersection(_bigrams(dTitle));

      results.add(
        SimilarityResult(
          doc: doc,
          lexical: lexical,
          semantic: semantic,
          structural: structural,
          entity: entity,
          hybrid: (hybrid * 100).clamp(0, 100).toDouble(),
          sharedTerms: shared,
          sharedConcepts: sharedConcepts,
          sharedBigrams: sharedBigrams,
        ),
      );
    }

    results.sort((a, b) => b.hybrid.compareTo(a.hybrid));
    final topResults = results.take(limit).toList();
    final maxScore = topResults.isEmpty ? 0.0 : topResults.first.hybrid;
    final verdict = verdictFor(maxScore);
    final topTitle = topResults.isEmpty ? '' : topResults.first.doc.title;

    String recommendation;
    switch (verdict) {
      case SimilarityVerdict.tinggi:
        recommendation =
            'Kemiripan tinggi (${maxScore.toStringAsFixed(1)}%) dengan "$topTitle". '
            'Ganti objek studi kasus, metode, atau fokus masalah agar judul memiliki kebaruan.';
        break;
      case SimilarityVerdict.review:
        recommendation =
            'Kemiripan moderat (${maxScore.toStringAsFixed(1)}%) dengan "$topTitle". '
            'Judul dapat diajukan, namun perlu menegaskan kebaruan (novelty) kepada dosen pembimbing.';
        break;
      case SimilarityVerdict.aman:
        recommendation =
            'Aman diajukan (${maxScore.toStringAsFixed(1)}%). '
            'Judul memiliki tingkat keunikan tinggi dibanding repositori UNIBA.';
        break;
    }

    // Term berisiko: kontribusi (bobot TF-IDF kueri × dokumen teratas)
    final riskyTerms = <String>[];
    if (topResults.isNotEmpty && verdict != SimilarityVerdict.aman) {
      final topVec = _docTfidf(topResults.first.doc.id);
      final contrib = <String, double>{};
      qVec.forEach((t, w) {
        final o = topVec[t];
        if (o != null) contrib[t] = w * o;
      });
      final sorted = contrib.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      riskyTerms.addAll(sorted.take(5).map((e) => e.key));
    }

    return SimilarityReport(
      results: topResults,
      maxScore: maxScore,
      verdict: verdict,
      recommendation: recommendation,
      riskyTerms: riskyTerms,
    );
  }

  static SimilarityVerdict verdictFor(double score) {
    if (score >= thresholdTinggi) return SimilarityVerdict.tinggi;
    if (score >= thresholdReview) return SimilarityVerdict.review;
    return SimilarityVerdict.aman;
  }
}

class _RawHit {
  final ThesisDocument doc;
  final double score;
  final double coverage;
  final Set<String> matched;
  final Set<String> semMatched;

  _RawHit(this.doc, this.score, this.coverage, this.matched, this.semMatched);
}
