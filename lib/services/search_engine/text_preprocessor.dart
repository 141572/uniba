import 'semantic_lexicon.dart';

/// Pipeline pra-pemrosesan teks Bahasa Indonesia untuk mesin pencari:
/// 1. Case folding & normalisasi karakter
/// 2. Augmentasi akronim (mis. "convolutional neural network" -> "cnn")
/// 3. Tokenisasi
/// 4. Stopword removal
/// 5. Stemming (versi ringan algoritma Nazief-Adriani berbasis aturan imbuhan)
class TextPreprocessor {
  TextPreprocessor._();

  static const Set<String> stopwords = {
    // Kata fungsi Bahasa Indonesia
    'yang', 'dan', 'di', 'ke', 'dari', 'pada', 'dalam', 'untuk', 'dengan',
    'atau', 'serta', 'oleh', 'sebagai', 'terhadap', 'ini', 'itu', 'adalah',
    'akan', 'juga', 'secara', 'guna', 'agar', 'bagi', 'tersebut', 'dapat',
    'melalui', 'antara', 'tentang', 'sehingga', 'lebih', 'tidak', 'telah',
    'yaitu', 'kami', 'kita', 'saya', 'maka', 'karena', 'setiap', 'masih',
    'para', 'pun', 'hal', 'nya', 'ada', 'sudah', 'belum', 'bisa', 'jika',
    'saat', 'sangat', 'masing', 'tiap', 'suatu', 'sebuah', 'berupa', 'hingga',
    'mampu', 'menjadi', 'merupakan', 'memiliki', 'sedangkan', 'namun', 'kemudian',
    // Kata umum judul/abstrak akademik (bernilai informasi rendah)
    'menggunakan', 'berbasis', 'metode', 'studi', 'kasus', 'implementasi',
    'penerapan', 'rancang', 'bangun', 'perancangan', 'pembangunan', 'penelitian',
    'bertujuan', 'digunakan', 'hasil', 'diharapkan', 'dilakukan', 'menunjukkan',
    'memperoleh', 'diperoleh', 'sebesar', 'mengusulkan', 'membangun', 'membuat',
    // Bahasa Inggris
    'the', 'of', 'and', 'for', 'in', 'on', 'with', 'a', 'an', 'to', 'using',
    'based', 'by', 'at', 'is', 'are', 'from',
  };

  /// Kata yang tidak boleh di-stem karena akan berubah makna.
  static const Set<String> _protected = {
    'penyakit', 'pertanian', 'sentimen', 'semantik', 'sekolah', 'seleksi',
    'sensor', 'server', 'metode', 'teknik', 'teknologi', 'network', 'deteksi',
    'data', 'model', 'media', 'mobile', 'kendaraan', 'kecamatan', 'keamanan',
    'keuangan', 'kesehatan', 'kepegawaian', 'kepuasan', 'keputusan',
    'pemrograman', 'pelanggan', 'pegawai', 'penduduk', 'pendidikan',
  };

  static const Map<String, String> _exceptions = {
    'pemodelan': 'model',
    'permodelan': 'model',
    'pemrograman': 'program',
    'pembelajaran': 'ajar',
    'belajar': 'ajar',
    'mengajar': 'ajar',
    'pengajaran': 'ajar',
    'penjualan': 'jual',
    'menjual': 'jual',
    'pembelian': 'beli',
    'membeli': 'beli',
    'pengenalan': 'kenal',
    'mengenali': 'kenal',
    'mengenal': 'kenal',
    'peramalan': 'ramal',
    'meramalkan': 'ramal',
    'meramal': 'ramal',
    'penilaian': 'nilai',
    'menilai': 'nilai',
    'pengelompokan': 'kelompok',
    'mengelompokkan': 'kelompok',
    'pengklasifikasian': 'klasifikasi',
    'mengklasifikasikan': 'klasifikasi',
    'pendeteksian': 'deteksi',
    'mendeteksi': 'deteksi',
    'mengidentifikasi': 'identifikasi',
    'memprediksi': 'prediksi',
    'pelayanan': 'layan',
    'layanan': 'layan',
    'pelanggan': 'langgan',
  };

  static final Map<String, String> _stemCache = {};

  /// Normalisasi: huruf kecil, buang tanda baca, rapikan spasi.
  static String normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Tokenisasi mentah (tanpa stopword removal / stemming).
  static List<String> tokenize(String text) {
    final norm = normalize(text);
    if (norm.isEmpty) return const [];
    return norm.split(' ');
  }

  /// Pipeline lengkap: normalisasi -> akronim -> token -> stopword -> stem.
  static List<String> process(String text) {
    final norm = normalize(text);
    if (norm.isEmpty) return const [];
    final augmented = SemanticLexicon.augmentAcronyms(norm);
    final result = <String>[];
    for (final token in augmented.split(' ')) {
      if (token.length < 2 || stopwords.contains(token)) continue;
      result.add(stem(token));
    }
    return result;
  }

  /// Token tanpa stopword yang belum di-stem (dipakai untuk saran kata).
  static List<String> contentWords(String text) {
    return tokenize(text)
        .where((t) => t.length > 2 && !stopwords.contains(t))
        .toList();
  }

  static bool _isVowel(String c) => 'aiueo'.contains(c);

  /// Stemmer ringan Bahasa Indonesia. Yang utama adalah konsistensi:
  /// kata dalam kueri dan dokumen melewati aturan yang sama.
  static String stem(String word) {
    final w = word.toLowerCase();
    final exception = _exceptions[w];
    if (exception != null) return exception;
    if (w.length <= 4 || RegExp(r'\d').hasMatch(w) || _protected.contains(w)) {
      return w;
    }
    return _stemCache.putIfAbsent(w, () => _stem(w));
  }

  static String _stem(String word) {
    var s = word;

    // 1. Partikel
    for (final p in const ['lah', 'kah', 'tah', 'pun']) {
      if (s.endsWith(p) && s.length - p.length >= 4) {
        s = s.substring(0, s.length - p.length);
        break;
      }
    }
    // 2. Kata ganti kepunyaan
    for (final p in const ['nya', 'ku', 'mu']) {
      if (s.endsWith(p) && s.length - p.length >= 4) {
        s = s.substring(0, s.length - p.length);
        break;
      }
    }
    // 3. Akhiran turunan
    if (s.endsWith('kan') && s.length - 3 >= 4) {
      s = s.substring(0, s.length - 3);
    } else if (s.endsWith('an') && s.length - 2 >= 4) {
      s = s.substring(0, s.length - 2);
    } else if (s.endsWith('i') &&
        s.length >= 6 &&
        !_isVowel(s[s.length - 2]) &&
        !s.endsWith('si') &&
        !s.endsWith('ti')) {
      s = s.substring(0, s.length - 1);
    }

    // 4. Awalan
    s = _stripPrefix(s);
    return s;
  }

  static String _stripPrefix(String s) {
    String? cut(int n) => s.length - n >= 4 ? s.substring(n) : null;

    if (s.length < 6) return s;
    final c3 = s.length > 3 ? s[3] : '';
    final c4 = s.length > 4 ? s[4] : '';

    // meng-/peng- + vokal|g|h|k
    if ((s.startsWith('meng') || s.startsWith('peng')) &&
        (c4.isNotEmpty && (_isVowel(c4) || 'ghk'.contains(c4)))) {
      return cut(4) ?? s;
    }
    // meny-/peny- + vokal -> s + sisa
    if ((s.startsWith('meny') || s.startsWith('peny')) && _isVowel(c4)) {
      final r = cut(4);
      return r == null ? s : 's$r';
    }
    // mem-/pem- + b|f|v
    if ((s.startsWith('mem') || s.startsWith('pem')) && 'bfv'.contains(c3)) {
      return cut(3) ?? s;
    }
    // mem-/pem- + vokal -> p + sisa
    if ((s.startsWith('mem') || s.startsWith('pem')) && _isVowel(c3)) {
      final r = cut(3);
      return r == null ? s : 'p$r';
    }
    // men-/pen- + c|d|j|z
    if ((s.startsWith('men') || s.startsWith('pen')) && 'cdjz'.contains(c3)) {
      return cut(3) ?? s;
    }
    // men-/pen- + vokal -> buang me-/pe- saja (konsisten antar bentuk)
    if ((s.startsWith('men') || s.startsWith('pen')) && _isVowel(c3)) {
      return cut(2) ?? s;
    }
    // me-/pe- + l|r|w|y + vokal
    if ((s.startsWith('me') || s.startsWith('pe')) &&
        'lrwy'.contains(s[2]) &&
        _isVowel(c3)) {
      return cut(2) ?? s;
    }
    // ber-, ter-, per-
    for (final p in const ['ber', 'ter', 'per']) {
      if (s.startsWith(p)) return cut(3) ?? s;
    }
    // di-, ke-
    for (final p in const ['di', 'ke']) {
      if (s.startsWith(p)) return cut(2) ?? s;
    }
    return s;
  }
}
