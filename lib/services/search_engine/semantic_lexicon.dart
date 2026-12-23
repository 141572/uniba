import 'text_preprocessor.dart';

/// Leksikon semantik offline: akronim + kelompok konsep (tesaurus domain).
/// Dipakai untuk memperluas kueri (query expansion) dan membangun
/// vektor konsep sehingga judul dengan makna mirip tetap terdeteksi walau
/// kata yang dipakai berbeda (mis. "identifikasi" ~ "klasifikasi").
class SemanticLexicon {
  SemanticLexicon._();

  /// Akronim -> frasa lengkap (sudah dinormalisasi).
  static const Map<String, String> acronyms = {
    'cnn': 'convolutional neural network',
    'rnn': 'recurrent neural network',
    'gnn': 'graph neural network',
    'lstm': 'long short term memory',
    'svm': 'support vector machine',
    'knn': 'k nearest neighbor',
    'vit': 'vision transformer',
    'nlp': 'natural language processing',
    'ai': 'kecerdasan buatan',
    'ml': 'machine learning',
    'dl': 'deep learning',
    'iot': 'internet of things',
    'spk': 'sistem pendukung keputusan',
    'saw': 'simple additive weighting',
    'ahp': 'analytical hierarchy process',
    'wp': 'weighted product',
    'tfidf': 'tf idf',
    'bansos': 'bantuan sosial',
    'umkm': 'usaha mikro kecil menengah',
    'pkh': 'program keluarga harapan',
    'gis': 'sistem informasi geografis',
    'erp': 'enterprise resource planning',
    'crm': 'customer relationship management',
  };

  /// Kelompok konsep. Kata dalam satu kelompok dianggap berdekatan maknanya.
  static const Map<String, List<String>> conceptGroups = {
    'deteksi': [
      'deteksi',
      'identifikasi',
      'klasifikasi',
      'pengenalan',
      'kategorisasi',
      'detection',
      'classification',
      'recognition',
      'diagnosis',
      'diagnosa',
    ],
    'prediksi': [
      'prediksi',
      'peramalan',
      'forecasting',
      'estimasi',
      'proyeksi',
      'prakiraan',
      'regresi',
      'tren',
    ],
    'deep_learning': [
      'cnn',
      'rnn',
      'lstm',
      'gnn',
      'neural',
      'transformer',
      'vit',
      'bert',
      'yolo',
      'resnet',
      'mobilenet',
      'deep',
      'saraf',
      'attention',
    ],
    'machine_learning': [
      'svm',
      'knn',
      'naive',
      'bayes',
      'forest',
      'random',
      'decision',
      'tree',
      'c45',
      'xgboost',
      'ml',
      'machine',
      'learning',
      'algoritma',
      'supervised',
    ],
    'clustering': [
      'clustering',
      'kmeans',
      'means',
      'klaster',
      'cluster',
      'pengelompokan',
      'segmentasi',
      'dbscan',
      'klasterisasi',
    ],
    'spk': [
      'spk',
      'saw',
      'topsis',
      'ahp',
      'wp',
      'moora',
      'electre',
      'mcdm',
      'keputusan',
      'pendukung',
      'rekomendasi',
      'pemeringkatan',
      'kriteria',
      'seleksi',
      'pemilihan',
    ],
    'sentimen': [
      'sentimen',
      'opini',
      'ulasan',
      'review',
      'komentar',
      'tweet',
      'twitter',
      'emosi',
      'tanggapan',
      'persepsi',
      'warganet',
      'sosmed',
    ],
    'teks': [
      'teks',
      'dokumen',
      'nlp',
      'artikel',
      'berita',
      'judul',
      'skripsi',
      'plagiarisme',
      'kemiripan',
      'similarity',
      'tfidf',
      'cosine',
      'pencarian',
      'search',
      'semantik',
    ],
    'citra': [
      'citra',
      'gambar',
      'image',
      'foto',
      'visual',
      'kamera',
      'video',
      'piksel',
      'computer',
      'vision',
    ],
    'pertanian': [
      'padi',
      'jagung',
      'tanaman',
      'daun',
      'pertanian',
      'cabai',
      'tomat',
      'sawah',
      'petani',
      'panen',
      'kebun',
      'perkebunan',
    ],
    'penyakit_tanaman': ['penyakit', 'hama', 'hawar', 'blas', 'jamur', 'busuk'],
    'keuangan': [
      'keuangan',
      'transaksi',
      'fraud',
      'kecurangan',
      'anomali',
      'koperasi',
      'bank',
      'perbankan',
      'kredit',
      'pinjaman',
      'finansial',
      'dompet',
      'pembayaran',
      'ewallet',
      'saham',
      'investasi',
      'akuntansi',
      'laporan',
    ],
    'kesehatan': [
      'kesehatan',
      'pasien',
      'medis',
      'puskesmas',
      'klinik',
      'diabetes',
      'stunting',
      'balita',
      'gizi',
      'jantung',
      'dokter',
      'obat',
    ],
    'pendidikan': [
      'siswa',
      'mahasiswa',
      'sekolah',
      'akademik',
      'kelulusan',
      'prestasi',
      'ajar',
      'dosen',
      'kampus',
      'universitas',
      'beasiswa',
      'kuliah',
      'guru',
    ],
    'sosial': [
      'bansos',
      'bantuan',
      'sosial',
      'pkh',
      'miskin',
      'kemiskinan',
      'penerima',
      'blt',
      'warga',
      'desa',
      'kelurahan',
      'masyarakat',
    ],
    'aplikasi': [
      'web',
      'website',
      'android',
      'mobile',
      'aplikasi',
      'flutter',
      'laravel',
      'framework',
      'platform',
      'online',
    ],
    'bisnis': [
      'umkm',
      'jual',
      'toko',
      'inventori',
      'stok',
      'persediaan',
      'pemasaran',
      'produk',
      'pelanggan',
      'langgan',
      'beli',
      'marketing',
      'bisnis',
      'crm',
    ],
    'sdm': [
      'karyawan',
      'pegawai',
      'kinerja',
      'kepegawaian',
      'sdm',
      'rekrutmen',
      'motivasi',
      'kepuasan',
      'kerja',
      'organisasi',
      'kepemimpinan',
    ],
    'keamanan': [
      'keamanan',
      'enkripsi',
      'kriptografi',
      'aes',
      'rsa',
      'serangan',
      'intrusi',
      'malware',
      'phishing',
      'otentikasi',
    ],
    'iot': [
      'iot',
      'sensor',
      'arduino',
      'mikrokontroler',
      'monitoring',
      'esp32',
      'otomatis',
      'realtime',
    ],
    'geografis': ['gis', 'geografis', 'peta', 'lokasi', 'spasial', 'pemetaan'],
  };

  static Map<String, Set<String>>? _stemToConcepts;
  static Map<String, Set<String>>? _conceptToStems;

  static void _ensureBuilt() {
    if (_stemToConcepts != null) return;
    final s2c = <String, Set<String>>{};
    final c2s = <String, Set<String>>{};
    conceptGroups.forEach((concept, words) {
      for (final w in words) {
        final st = TextPreprocessor.stem(w);
        s2c.putIfAbsent(st, () => <String>{}).add(concept);
        c2s.putIfAbsent(concept, () => <String>{}).add(st);
      }
    });
    _stemToConcepts = s2c;
    _conceptToStems = c2s;
  }

  /// Menambahkan token akronim jika frasa lengkapnya muncul di teks.
  static String augmentAcronyms(String normalized) {
    final padded = ' $normalized ';
    final extra = StringBuffer();
    acronyms.forEach((acr, phrase) {
      if (padded.contains(' $phrase ')) extra.write(' $acr');
    });
    return extra.isEmpty ? normalized : '$normalized$extra';
  }

  /// Konsep yang terkait dengan sebuah stem.
  static Set<String> conceptsOf(String stem) {
    _ensureBuilt();
    return _stemToConcepts![stem] ?? const <String>{};
  }

  /// Hitung frekuensi konsep dari daftar stem.
  static Map<String, double> conceptVector(Iterable<String> stems) {
    final v = <String, double>{};
    for (final s in stems) {
      for (final c in conceptsOf(s)) {
        v[c] = (v[c] ?? 0) + 1;
      }
    }
    return v;
  }

  /// Perluasan kueri: semua stem lain yang satu konsep dengan stem kueri.
  static Set<String> expand(Iterable<String> stems) {
    _ensureBuilt();
    final original = stems.toSet();
    final out = <String>{};
    for (final s in original) {
      for (final c in conceptsOf(s)) {
        out.addAll(_conceptToStems![c]!);
      }
    }
    out.removeAll(original);
    return out;
  }
}
