import 'thesis_document.dart';
import 'thesis_repository_extra.dart';

/// Korpus arsip skripsi alumni UNIBA yang diindeks mesin pencari.
/// (Data contoh; dapat diganti dengan data dari API/backend kampus.)
class ThesisRepositoryData {
  ThesisRepositoryData._();

  /// Seluruh korpus: 30 arsip inti + 50 arsip tambahan = 80 skripsi.
  static List<ThesisDocument> get all => [
    ...archive,
    ...ThesisRepositoryExtra.archive,
  ];

  static const List<ThesisDocument> archive = [
    ThesisDocument(
      id: 'A-001',
      title:
          'Implementasi Algoritma Convolutional Neural Network (CNN) untuk Klasifikasi Penyakit Daun Padi di Kabupaten Pandeglang',
      abstractText:
          'Penyakit daun padi seperti hawar daun bakteri dan blas menurunkan hasil panen petani. Penelitian ini membangun model CNN untuk mengklasifikasikan citra daun padi ke dalam empat kelas penyakit. Model mencapai akurasi 94% pada data uji dari sawah di Kabupaten Pandeglang.',
      author: 'Budi Santoso',
      nim: '14012000042',
      prodi: 'Teknik Informatika',
      year: 2024,
      method: 'Convolutional Neural Network (CNN)',
      caseStudy: 'Kabupaten Pandeglang',
      keywords: ['cnn', 'citra', 'padi', 'penyakit tanaman', 'deep learning'],
    ),
    ThesisDocument(
      id: 'A-002',
      title:
          'Implementasi Metode Simple Additive Weighting (SAW) pada Sistem Pendukung Keputusan Penerima Bansos di Kecamatan Cipocok Jaya',
      abstractText:
          'Penyaluran bantuan sosial sering tidak tepat sasaran. Sistem pendukung keputusan berbasis web dibangun dengan metode SAW menggunakan kriteria penghasilan, tanggungan, dan kondisi rumah. Sistem membantu kelurahan menentukan prioritas penerima bansos secara objektif.',
      author: 'Rizky Pratama',
      nim: '14012000088',
      prodi: 'Sistem Informasi',
      year: 2024,
      method: 'Simple Additive Weighting (SAW)',
      caseStudy: 'Kecamatan Cipocok Jaya',
      keywords: ['spk', 'saw', 'bansos', 'bantuan sosial'],
    ),
    ThesisDocument(
      id: 'A-003',
      title:
          'Analisis Sentimen Ulasan Pengguna Aplikasi Dompet Digital Menggunakan Support Vector Machine (SVM)',
      abstractText:
          'Ulasan pengguna di Google Play mencerminkan kepuasan terhadap layanan dompet digital. Data ulasan diproses dengan TF-IDF lalu diklasifikasikan menjadi sentimen positif dan negatif menggunakan SVM. Akurasi terbaik sebesar 88% dengan kernel linear.',
      author: 'Dewi Lestari',
      nim: '14012000019',
      prodi: 'Teknik Informatika',
      year: 2024,
      method: 'Support Vector Machine (SVM)',
      caseStudy: 'Aplikasi Dompet Digital',
      keywords: ['sentimen', 'svm', 'tfidf', 'ulasan', 'ewallet'],
    ),
    ThesisDocument(
      id: 'A-004',
      title:
          'Prediksi Kelulusan Mahasiswa Tepat Waktu Menggunakan Algoritma Naive Bayes di Universitas Bina Bangsa',
      abstractText:
          'Tingkat kelulusan tepat waktu menjadi indikator akreditasi. Penelitian ini memprediksi kelulusan mahasiswa berdasarkan IPK, jumlah SKS, dan kehadiran menggunakan Naive Bayes. Model menghasilkan akurasi 85% dan dapat menjadi sistem peringatan dini bagi dosen wali.',
      author: 'Siti Nurhaliza',
      nim: '14011900033',
      prodi: 'Teknik Informatika',
      year: 2023,
      method: 'Naive Bayes',
      caseStudy: 'Universitas Bina Bangsa',
      keywords: ['prediksi', 'kelulusan', 'naive bayes', 'data mining'],
    ),
    ThesisDocument(
      id: 'A-005',
      title:
          'Sistem Informasi Inventori Barang Berbasis Web pada UMKM Kerajinan Kota Serang',
      abstractText:
          'Pencatatan stok manual menyebabkan selisih persediaan. Dibangun sistem informasi inventori berbasis web dengan Laravel untuk mencatat barang masuk, keluar, dan laporan stok secara realtime pada UMKM kerajinan.',
      author: 'Ahmad Fauzi',
      nim: '14022000011',
      prodi: 'Sistem Informasi',
      year: 2023,
      method: 'Waterfall',
      caseStudy: 'UMKM Kerajinan Kota Serang',
      keywords: ['inventori', 'stok', 'umkm', 'laravel', 'web'],
    ),
    ThesisDocument(
      id: 'A-006',
      title:
          'Pengelompokan Data Penjualan Produk Menggunakan Algoritma K-Means Clustering pada Minimarket Cilegon',
      abstractText:
          'Data transaksi penjualan dikelompokkan untuk menemukan produk laris, sedang, dan kurang laku. K-Means menghasilkan tiga klaster yang digunakan untuk strategi penataan stok dan promosi.',
      author: 'Lina Marlina',
      nim: '14012000071',
      prodi: 'Teknik Informatika',
      year: 2022,
      method: 'K-Means Clustering',
      caseStudy: 'Minimarket Cilegon',
      keywords: ['clustering', 'kmeans', 'penjualan', 'data mining'],
    ),
    ThesisDocument(
      id: 'A-007',
      title:
          'Deteksi Kecurangan Transaksi Kartu Kredit Menggunakan Random Forest dengan Penanganan Data Tidak Seimbang SMOTE',
      abstractText:
          'Fraud kartu kredit merugikan perbankan. Penelitian ini menerapkan Random Forest dengan oversampling SMOTE untuk mendeteksi transaksi anomali. Nilai recall meningkat menjadi 91% dibandingkan model tanpa SMOTE.',
      author: 'Hendra Gunawan',
      nim: '14012000105',
      prodi: 'Teknik Informatika',
      year: 2024,
      method: 'Random Forest, SMOTE',
      caseStudy: 'Dataset Transaksi Kartu Kredit',
      keywords: ['fraud', 'random forest', 'smote', 'keuangan', 'anomali'],
    ),
    ThesisDocument(
      id: 'A-008',
      title:
          'Sistem Pendukung Keputusan Pemilihan Karyawan Terbaik Menggunakan Metode TOPSIS di PT Krakatau Steel',
      abstractText:
          'Penilaian karyawan terbaik dilakukan secara subjektif. Metode TOPSIS digunakan untuk merangking karyawan berdasarkan kriteria kedisiplinan, kinerja, dan kerja sama tim sehingga keputusan lebih objektif.',
      author: 'Yusuf Maulana',
      nim: '14022000045',
      prodi: 'Sistem Informasi',
      year: 2022,
      method: 'TOPSIS',
      caseStudy: 'PT Krakatau Steel',
      keywords: ['spk', 'topsis', 'karyawan', 'kinerja'],
    ),
    ThesisDocument(
      id: 'A-009',
      title:
          'Pengaruh Motivasi dan Lingkungan Kerja terhadap Kinerja Pegawai Dinas Pendidikan Provinsi Banten',
      abstractText:
          'Penelitian kuantitatif ini menguji pengaruh motivasi dan lingkungan kerja terhadap kinerja pegawai dengan regresi linear berganda. Hasil menunjukkan motivasi berpengaruh signifikan terhadap kinerja.',
      author: 'Rina Kartika',
      nim: '14032000017',
      prodi: 'Manajemen',
      year: 2023,
      method: 'Regresi Linear Berganda',
      caseStudy: 'Dinas Pendidikan Provinsi Banten',
      keywords: ['motivasi', 'lingkungan kerja', 'kinerja', 'sdm'],
    ),
    ThesisDocument(
      id: 'A-010',
      title:
          'Analisis Laporan Keuangan untuk Menilai Kinerja Keuangan Koperasi Simpan Pinjam di Kota Serang',
      abstractText:
          'Kinerja keuangan koperasi dinilai menggunakan rasio likuiditas, solvabilitas, dan rentabilitas. Hasil analisis menunjukkan koperasi berada pada kategori cukup sehat.',
      author: 'Dian Puspita',
      nim: '14042000009',
      prodi: 'Akuntansi',
      year: 2023,
      method: 'Analisis Rasio Keuangan',
      caseStudy: 'Koperasi Simpan Pinjam Kota Serang',
      keywords: ['laporan keuangan', 'koperasi', 'rasio', 'akuntansi'],
    ),
    ThesisDocument(
      id: 'A-011',
      title:
          'Sistem Monitoring Kualitas Air Tambak Udang Berbasis Internet of Things (IoT) Menggunakan ESP32',
      abstractText:
          'Kualitas air tambak memengaruhi produktivitas udang. Sensor pH, suhu, dan kekeruhan dipasang pada ESP32 dan dikirim ke aplikasi Android secara realtime sehingga petambak dapat melakukan tindakan cepat.',
      author: 'Fajar Nugraha',
      nim: '14012100014',
      prodi: 'Teknik Informatika',
      year: 2025,
      method: 'Internet of Things (IoT)',
      caseStudy: 'Tambak Udang Kabupaten Serang',
      keywords: ['iot', 'sensor', 'esp32', 'monitoring', 'android'],
    ),
    ThesisDocument(
      id: 'A-012',
      title:
          'Klasifikasi Status Gizi Balita Menggunakan Algoritma K-Nearest Neighbor (KNN) di Puskesmas Walantaka',
      abstractText:
          'Stunting masih menjadi masalah kesehatan. Data berat badan, tinggi badan, dan usia balita diklasifikasikan menjadi gizi baik, kurang, dan buruk menggunakan KNN dengan akurasi 90%.',
      author: 'Nurul Aini',
      nim: '14012100027',
      prodi: 'Teknik Informatika',
      year: 2025,
      method: 'K-Nearest Neighbor (KNN)',
      caseStudy: 'Puskesmas Walantaka',
      keywords: ['knn', 'gizi', 'balita', 'stunting', 'kesehatan'],
    ),
    ThesisDocument(
      id: 'A-013',
      title:
          'Sistem Deteksi Kemiripan Judul Skripsi Menggunakan TF-IDF dan Cosine Similarity',
      abstractText:
          'Banyak judul skripsi yang diajukan memiliki kemiripan dengan judul terdahulu. Sistem ini menghitung bobot kata dengan TF-IDF dan mengukur kemiripan dengan cosine similarity untuk membantu program studi menyeleksi judul.',
      author: 'Agus Setiawan',
      nim: '14012000150',
      prodi: 'Teknik Informatika',
      year: 2023,
      method: 'TF-IDF, Cosine Similarity',
      caseStudy: 'Program Studi Teknik Informatika UNIBA',
      keywords: ['tfidf', 'cosine', 'plagiarisme', 'skripsi', 'teks'],
    ),
    ThesisDocument(
      id: 'A-014',
      title:
          'Identifikasi Hama Tanaman Cabai Berbasis Citra Menggunakan YOLOv8 pada Aplikasi Android',
      abstractText:
          'Petani cabai kesulitan mengenali jenis hama sejak dini. Model YOLOv8 dilatih untuk mendeteksi kutu daun, thrips, dan ulat pada citra tanaman cabai dan diintegrasikan ke aplikasi Android.',
      author: 'Rudi Hartono',
      nim: '14012100066',
      prodi: 'Teknik Informatika',
      year: 2025,
      method: 'YOLOv8',
      caseStudy: 'Kelompok Tani Cabai Lebak',
      keywords: ['yolo', 'hama', 'cabai', 'citra', 'android'],
    ),
    ThesisDocument(
      id: 'A-015',
      title:
          'Peramalan Harga Beras di Provinsi Banten Menggunakan Long Short Term Memory (LSTM)',
      abstractText:
          'Fluktuasi harga beras memengaruhi inflasi daerah. Model LSTM digunakan untuk meramalkan harga beras bulanan berdasarkan data historis lima tahun dengan nilai MAPE 4,2%.',
      author: 'Wahyu Hidayat',
      nim: '14012000123',
      prodi: 'Teknik Informatika',
      year: 2024,
      method: 'Long Short Term Memory (LSTM)',
      caseStudy: 'Provinsi Banten',
      keywords: ['lstm', 'peramalan', 'harga beras', 'time series'],
    ),
    ThesisDocument(
      id: 'A-016',
      title:
          'Pengaruh Kualitas Pelayanan dan Harga terhadap Kepuasan Pelanggan pada Toko Online Shopee',
      abstractText:
          'Penelitian ini menganalisis pengaruh kualitas pelayanan dan harga terhadap kepuasan pelanggan menggunakan regresi linear berganda pada 100 responden pengguna Shopee di Kota Serang.',
      author: 'Maya Sari',
      nim: '14032100021',
      prodi: 'Manajemen',
      year: 2025,
      method: 'Regresi Linear Berganda',
      caseStudy: 'Pengguna Shopee Kota Serang',
      keywords: ['kepuasan pelanggan', 'kualitas pelayanan', 'harga', 'pemasaran'],
    ),
    ThesisDocument(
      id: 'A-017',
      title:
          'Sistem Informasi Geografis Pemetaan Lokasi Rawan Banjir di Kabupaten Serang Berbasis Web',
      abstractText:
          'Pemetaan wilayah rawan banjir membantu BPBD melakukan mitigasi. Sistem informasi geografis dibangun dengan Leaflet untuk menampilkan peta sebaran titik banjir dan tingkat kerawanannya.',
      author: 'Irfan Hakim',
      nim: '14022100008',
      prodi: 'Sistem Informasi',
      year: 2024,
      method: 'Sistem Informasi Geografis (GIS)',
      caseStudy: 'BPBD Kabupaten Serang',
      keywords: ['gis', 'pemetaan', 'banjir', 'web', 'peta'],
    ),
    ThesisDocument(
      id: 'A-018',
      title:
          'Implementasi Algoritma AES untuk Enkripsi Data Rekam Medis Pasien pada Klinik Pratama',
      abstractText:
          'Kerahasiaan rekam medis harus dijaga. Algoritma kriptografi AES-256 diterapkan untuk mengenkripsi data pasien sebelum disimpan di basis data sehingga aman dari akses tidak sah.',
      author: 'Teguh Prasetyo',
      nim: '14012000099',
      prodi: 'Teknik Informatika',
      year: 2022,
      method: 'Advanced Encryption Standard (AES)',
      caseStudy: 'Klinik Pratama Sehat Serang',
      keywords: ['aes', 'enkripsi', 'kriptografi', 'rekam medis', 'keamanan'],
    ),
    ThesisDocument(
      id: 'A-019',
      title:
          'Sistem Rekomendasi Penerima Beasiswa Menggunakan Metode Analytical Hierarchy Process (AHP)',
      abstractText:
          'Seleksi penerima beasiswa membutuhkan banyak kriteria. Metode AHP digunakan untuk membobot kriteria IPK, penghasilan orang tua, dan prestasi non-akademik sehingga rekomendasi penerima lebih adil.',
      author: 'Putri Ayu',
      nim: '14022000063',
      prodi: 'Sistem Informasi',
      year: 2023,
      method: 'Analytical Hierarchy Process (AHP)',
      caseStudy: 'Universitas Bina Bangsa',
      keywords: ['ahp', 'beasiswa', 'spk', 'rekomendasi'],
    ),
    ThesisDocument(
      id: 'A-020',
      title:
          'Analisis Sentimen Masyarakat terhadap Kebijakan Kenaikan Harga BBM di Twitter Menggunakan Naive Bayes',
      abstractText:
          'Opini masyarakat di Twitter terkait kenaikan harga BBM dikumpulkan dan diklasifikasikan menjadi positif, negatif, dan netral menggunakan Naive Bayes. Mayoritas tweet bersentimen negatif.',
      author: 'Dimas Saputra',
      nim: '14012000137',
      prodi: 'Teknik Informatika',
      year: 2023,
      method: 'Naive Bayes',
      caseStudy: 'Twitter',
      keywords: ['sentimen', 'twitter', 'naive bayes', 'opini'],
    ),
    ThesisDocument(
      id: 'A-021',
      title:
          'Pengenalan Wajah untuk Sistem Absensi Mahasiswa Menggunakan Metode FaceNet',
      abstractText:
          'Absensi manual rawan titip absen. Sistem pengenalan wajah dengan FaceNet mengekstraksi embedding wajah mahasiswa dari kamera dan mencocokkannya dengan basis data untuk mencatat kehadiran otomatis.',
      author: 'Galih Permana',
      nim: '14012100039',
      prodi: 'Teknik Informatika',
      year: 2025,
      method: 'FaceNet',
      caseStudy: 'Universitas Bina Bangsa',
      keywords: ['pengenalan wajah', 'absensi', 'citra', 'deep learning'],
    ),
    ThesisDocument(
      id: 'A-022',
      title:
          'Pengaruh Literasi Keuangan terhadap Keputusan Investasi Saham Mahasiswa di Kota Serang',
      abstractText:
          'Penelitian ini menguji pengaruh literasi keuangan terhadap keputusan investasi saham pada mahasiswa. Data kuesioner dianalisis dengan regresi linear sederhana dan menunjukkan pengaruh positif signifikan.',
      author: 'Fitri Handayani',
      nim: '14042100012',
      prodi: 'Akuntansi',
      year: 2025,
      method: 'Regresi Linear Sederhana',
      caseStudy: 'Mahasiswa Kota Serang',
      keywords: ['literasi keuangan', 'investasi', 'saham'],
    ),
    ThesisDocument(
      id: 'A-023',
      title:
          'Aplikasi E-Learning Berbasis Android dengan Fitur Kuis Adaptif untuk Siswa SMA Negeri 1 Serang',
      abstractText:
          'Pembelajaran daring membutuhkan media yang interaktif. Aplikasi e-learning Android dibangun dengan Flutter dan Firebase, dilengkapi kuis adaptif yang menyesuaikan tingkat kesulitan soal dengan kemampuan siswa.',
      author: 'Andi Wijaya',
      nim: '14012000160',
      prodi: 'Teknik Informatika',
      year: 2022,
      method: 'Flutter, Firebase',
      caseStudy: 'SMA Negeri 1 Serang',
      keywords: ['e-learning', 'android', 'flutter', 'pendidikan', 'siswa'],
    ),
    ThesisDocument(
      id: 'A-024',
      title:
          'Deteksi Penyakit Jantung Menggunakan Algoritma Decision Tree C4.5',
      abstractText:
          'Penyakit jantung merupakan penyebab kematian tertinggi. Data rekam medis pasien seperti tekanan darah, kolesterol, dan usia diolah dengan Decision Tree C4.5 untuk mendeteksi risiko penyakit jantung.',
      author: 'Sri Wahyuni',
      nim: '14011900058',
      prodi: 'Teknik Informatika',
      year: 2022,
      method: 'Decision Tree C4.5',
      caseStudy: 'RSUD dr. Dradjat Prawiranegara',
      keywords: ['decision tree', 'c45', 'jantung', 'kesehatan'],
    ),
    ThesisDocument(
      id: 'A-025',
      title:
          'Chatbot Layanan Informasi Akademik Mahasiswa Menggunakan Natural Language Processing',
      abstractText:
          'Pertanyaan berulang mahasiswa membebani bagian akademik. Chatbot berbasis NLP dengan intent classification dibangun untuk menjawab informasi jadwal, KRS, dan pembayaran kuliah secara otomatis.',
      author: 'Reza Firmansyah',
      nim: '14012100081',
      prodi: 'Teknik Informatika',
      year: 2025,
      method: 'Natural Language Processing (NLP)',
      caseStudy: 'BAAK Universitas Bina Bangsa',
      keywords: ['chatbot', 'nlp', 'akademik', 'teks'],
    ),
    ThesisDocument(
      id: 'A-026',
      title:
          'Strategi Pemasaran Digital untuk Meningkatkan Penjualan UMKM Kuliner di Kota Cilegon',
      abstractText:
          'Penelitian kualitatif ini menganalisis strategi pemasaran digital melalui media sosial Instagram dan marketplace untuk meningkatkan penjualan UMKM kuliner dengan analisis SWOT.',
      author: 'Nadia Rahma',
      nim: '14032000044',
      prodi: 'Manajemen',
      year: 2024,
      method: 'Analisis SWOT',
      caseStudy: 'UMKM Kuliner Kota Cilegon',
      keywords: ['pemasaran digital', 'umkm', 'penjualan', 'media sosial'],
    ),
    ThesisDocument(
      id: 'A-027',
      title:
          'Klasifikasi Jenis Sampah Organik dan Anorganik Menggunakan MobileNetV2 pada Aplikasi Android',
      abstractText:
          'Pemilahan sampah masih rendah. Model MobileNetV2 dengan transfer learning digunakan untuk mengklasifikasikan citra sampah organik dan anorganik secara realtime melalui kamera ponsel Android.',
      author: 'Bayu Kurniawan',
      nim: '14012100092',
      prodi: 'Teknik Informatika',
      year: 2025,
      method: 'MobileNetV2, Transfer Learning',
      caseStudy: 'Bank Sampah Kota Serang',
      keywords: ['mobilenet', 'citra', 'sampah', 'android', 'deep learning'],
    ),
    ThesisDocument(
      id: 'A-028',
      title:
          'Sistem Informasi Akuntansi Penggajian Karyawan Berbasis Web pada CV Maju Jaya',
      abstractText:
          'Perhitungan gaji manual rentan kesalahan. Sistem informasi akuntansi penggajian dibangun untuk menghitung gaji, potongan, dan menghasilkan jurnal serta slip gaji secara otomatis.',
      author: 'Eka Saputri',
      nim: '14042000031',
      prodi: 'Akuntansi',
      year: 2022,
      method: 'Waterfall',
      caseStudy: 'CV Maju Jaya',
      keywords: ['penggajian', 'akuntansi', 'karyawan', 'web'],
    ),
    ThesisDocument(
      id: 'A-029',
      title:
          'Prediksi Hasil Panen Padi Berdasarkan Data Cuaca Menggunakan Regresi Random Forest di Kabupaten Serang',
      abstractText:
          'Cuaca berpengaruh besar terhadap produktivitas padi. Random Forest Regression digunakan untuk memprediksi hasil panen berdasarkan curah hujan, suhu, dan luas lahan sehingga dinas pertanian dapat merencanakan distribusi pupuk.',
      author: 'Ilham Ramadhan',
      nim: '14012000174',
      prodi: 'Teknik Informatika',
      year: 2024,
      method: 'Random Forest Regression',
      caseStudy: 'Dinas Pertanian Kabupaten Serang',
      keywords: ['prediksi', 'panen', 'padi', 'random forest', 'cuaca'],
    ),
    ThesisDocument(
      id: 'A-030',
      title:
          'Perbandingan Metode SAW dan WP pada Sistem Pendukung Keputusan Pemilihan Supplier Bahan Baku',
      abstractText:
          'Pemilihan supplier memengaruhi kualitas produksi. Penelitian ini membandingkan metode SAW dan Weighted Product untuk merangking supplier berdasarkan harga, kualitas, dan ketepatan pengiriman.',
      author: 'Hana Pertiwi',
      nim: '14022100030',
      prodi: 'Sistem Informasi',
      year: 2025,
      method: 'SAW, Weighted Product (WP)',
      caseStudy: 'PT Sinar Pangan Cilegon',
      keywords: ['spk', 'saw', 'wp', 'supplier'],
    ),
  ];
}
