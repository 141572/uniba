import 'package:flutter_test/flutter_test.dart';
import 'package:uniba/services/search_engine/search_evaluator.dart';
import 'package:uniba/services/search_engine/text_preprocessor.dart';
import 'package:uniba/services/search_engine/thesis_repository_data.dart';
import 'package:uniba/services/search_engine/thesis_search_engine.dart';

void main() {
  late ThesisSearchEngine engine;

  setUp(() {
    engine = ThesisSearchEngine()..addAll(ThesisRepositoryData.all);
  });

  test('Korpus memuat 80 skripsi alumni', () {
    expect(ThesisRepositoryData.all.length, 80);
    expect(engine.documentCount, 80);
    expect(engine.vocabularySize, greaterThan(150));
  });

  test('Stemmer Nazief-Adriani mengekstrak kata dasar dengan benar', () {
    expect(TextPreprocessor.stem('mengklasifikasikan'), 'klasifikasi');
    expect(TextPreprocessor.stem('pengelompokan'), 'kelompok');
    expect(TextPreprocessor.stem('mendeteksi'), 'deteksi');
    expect(TextPreprocessor.stem('peramalan'), 'ramal');
  });

  test('QueryParser mem-parsing frasa, pengecualian, field, dan rentang tahun', () {
    final parsed = QueryParser.parse(
      '"penyakit daun" -svm metode:cnn tahun:2023..2025 padi',
    );
    expect(parsed.phrases, ['penyakit daun']);
    expect(parsed.excluded, ['svm']);
    expect(parsed.fields['metode'], 'cnn');
    expect(parsed.yearFrom, 2023);
    expect(parsed.yearTo, 2025);
    expect(parsed.freeText, 'padi');
  });

  test('Pencarian dengan operator metode dan pengecualian bekerja akurat', () {
    final resp = engine.search('klasifikasi -svm metode:cnn');
    expect(resp.hits, isNotEmpty);
    for (final h in resp.hits) {
      expect(h.doc.method.toLowerCase(), contains('cnn'));
      expect(h.doc.title.toLowerCase(), isNot(contains('svm')));
    }
  });

  test('Deteksi kemiripan membedakan judul plagiat dan judul baru', () {
    final plagiat = engine.checkSimilarity(
      title:
          'Implementasi Metode Simple Additive Weighting (SAW) pada Sistem Pendukung Keputusan Penerima Bansos di Kecamatan Cipocok Jaya',
      method: 'Simple Additive Weighting (SAW)',
      caseStudy: 'Kecamatan Cipocok Jaya',
    );
    expect(plagiat.verdict, SimilarityVerdict.tinggi);
    expect(plagiat.maxScore, greaterThanOrEqualTo(50));
    expect(plagiat.riskyTerms, isNotEmpty);

    final aman = engine.checkSimilarity(
      title:
          'Deteksi Anomali Transaksi Keuangan Mikro Berbasis Spatio-Temporal Graph Neural Network pada Koperasi Syariah',
      method: 'Spatio-Temporal GNN',
      caseStudy: 'Koperasi Syariah Kota Serang',
    );
    expect(aman.verdict, SimilarityVerdict.aman);
    expect(aman.maxScore, lessThan(25));
  });

  test('Evaluasi IR: BM25F + Semantik mengungguli BM25F murni pada MAP & Recall', () {
    final summaries = SearchEvaluator.runAll(engine);
    final lexical = summaries[0];
    final semantic = summaries[1];

    expect(semantic.map, greaterThanOrEqualTo(lexical.map));
    expect(semantic.meanRecallAt10, greaterThanOrEqualTo(lexical.meanRecallAt10));
    expect(semantic.meanNdcgAt10, greaterThan(0.65));
  });
}
