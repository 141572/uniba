/// Parser sintaks kueri lanjutan untuk Search Engine Skripsi.
///
/// Sintaks yang didukung:
/// - `"frasa tepat"`        → dokumen wajib memuat frasa tersebut
/// - `-kata`                → dokumen yang memuat kata ini dikecualikan
/// - `metode:cnn`           → filter field metode
/// - `prodi:informatika`    → filter program studi
/// - `penulis:budi`         → filter nama penulis
/// - `objek:serang`         → filter studi kasus / objek penelitian
/// - `tahun:2023`           → tahun tertentu
/// - `tahun:2022..2024`     → rentang tahun
class ParsedQuery {
  final String freeText;
  final List<String> phrases;
  final List<String> excluded;
  final Map<String, String> fields;
  final int? yearFrom;
  final int? yearTo;

  const ParsedQuery({
    required this.freeText,
    this.phrases = const [],
    this.excluded = const [],
    this.fields = const {},
    this.yearFrom,
    this.yearTo,
  });

  /// Teks yang dipakai untuk scoring BM25 (teks bebas + isi frasa + nilai field).
  String get scoringText => [
    freeText,
    ...phrases,
    ...fields.values,
  ].where((s) => s.isNotEmpty).join(' ');

  bool get hasOperators =>
      phrases.isNotEmpty ||
      excluded.isNotEmpty ||
      fields.isNotEmpty ||
      yearFrom != null ||
      yearTo != null;

  /// Ringkasan operator untuk ditampilkan di UI.
  List<String> describe() {
    final out = <String>[];
    for (final p in phrases) {
      out.add('Frasa: "$p"');
    }
    for (final e in excluded) {
      out.add('Kecualikan: $e');
    }
    fields.forEach((k, v) => out.add('$k: $v'));
    if (yearFrom != null || yearTo != null) {
      if (yearFrom == yearTo) {
        out.add('Tahun: $yearFrom');
      } else {
        out.add('Tahun: ${yearFrom ?? '…'}–${yearTo ?? '…'}');
      }
    }
    return out;
  }
}

class QueryParser {
  QueryParser._();

  static const Set<String> supportedFields = {
    'metode',
    'prodi',
    'penulis',
    'objek',
  };

  static ParsedQuery parse(String input) {
    var text = input;
    final phrases = <String>[];
    final excluded = <String>[];
    final fields = <String, String>{};
    int? yearFrom;
    int? yearTo;

    // 1. Frasa dalam tanda kutip
    final phraseRe = RegExp(r'"([^"]+)"');
    for (final m in phraseRe.allMatches(text)) {
      final p = m.group(1)!.trim();
      if (p.isNotEmpty) phrases.add(p.toLowerCase());
    }
    text = text.replaceAll(phraseRe, ' ');

    // 2. Token per token: field:nilai, -exclude, sisanya teks bebas
    final free = <String>[];
    for (final token in text.split(RegExp(r'\s+'))) {
      if (token.isEmpty) continue;
      final lower = token.toLowerCase();

      final colon = lower.indexOf(':');
      if (colon > 0 && colon < lower.length - 1) {
        final key = lower.substring(0, colon);
        final value = lower.substring(colon + 1);
        if (key == 'tahun') {
          final range = RegExp(r'^(\d{4})?\.\.(\d{4})?$').firstMatch(value);
          if (range != null) {
            yearFrom = int.tryParse(range.group(1) ?? '');
            yearTo = int.tryParse(range.group(2) ?? '');
          } else {
            final y = int.tryParse(value);
            if (y != null) {
              yearFrom = y;
              yearTo = y;
            }
          }
          continue;
        }
        if (supportedFields.contains(key)) {
          fields[key] = value.replaceAll('_', ' ');
          continue;
        }
      }

      if (lower.startsWith('-') && lower.length > 1) {
        excluded.add(lower.substring(1));
        continue;
      }
      free.add(token);
    }

    return ParsedQuery(
      freeText: free.join(' ').trim(),
      phrases: phrases,
      excluded: excluded,
      fields: fields,
      yearFrom: yearFrom,
      yearTo: yearTo,
    );
  }
}
