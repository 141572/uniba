import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniba/database/database_helper.dart';
import 'package:uniba/screens/dashboard/ir_evaluation_tab.dart';
import 'package:uniba/screens/dashboard/kaprodi_tab.dart';
import 'package:uniba/screens/dashboard/thesis_detail_screen.dart';
import 'package:uniba/services/auth_service.dart';
import 'package:uniba/services/search_engine/text_preprocessor.dart';
import 'package:uniba/services/search_engine/thesis_repository_data.dart';
import 'package:uniba/services/search_engine/thesis_search_engine.dart';
import 'package:uniba/services/search_history_service.dart';

class PengajuanSkripsiScreen extends StatefulWidget {
  const PengajuanSkripsiScreen({super.key});

  @override
  State<PengajuanSkripsiScreen> createState() => _PengajuanSkripsiScreenState();
}

class _PengajuanSkripsiScreenState extends State<PengajuanSkripsiScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ThesisSearchEngine _engine = ThesisSearchEngine();
  final SearchHistoryService _historyService = SearchHistoryService();

  // Controllers Tab 1: Search Engine
  final TextEditingController _searchController = TextEditingController();
  bool _semanticEnabled = true;
  bool _sortByYear = false;
  bool _showSyntaxHelp = false;
  String? _selectedFilterProdi;
  String? _selectedFilterSource; // null = semua, 'arsip', 'pengajuan'
  int? _selectedYear;
  int _pageSize = 15;
  List<String> _autocompleteSuggestions = [];
  List<String> _searchHistory = [];
  SearchResponse? _searchResponse;

  // Controllers Tab 2: Form Pengajuan & Cek Kemiripan
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _methodController = TextEditingController();
  final TextEditingController _caseStudyController = TextEditingController();
  final TextEditingController _abstractController = TextEditingController();

  String _selectedProdi = 'Teknik Informatika';
  final List<String> _prodiList = const [
    'Teknik Informatika',
    'Sistem Informasi',
    'Ilmu Komputer',
    'Manajemen',
    'Akuntansi',
  ];

  Timer? _debounce;
  bool _isSubmitting = false;
  SimilarityReport? _similarityReport;

  List<Map<String, dynamic>> _riwayatPengajuan = [
    {
      'id': 1,
      'nim': '14012300005',
      'nama': 'Muhammad Febri Adi Nugroho',
      'prodi': 'Teknik Informatika',
      'judul':
          'Deteksi Anomali Transaksi Keuangan Mikro Berbasis Spatio-Temporal Graph Neural Network (ST-GNN) pada Koperasi Syariah Banten',
      'metode': 'Spatio-Temporal GNN',
      'studi_kasus': 'Koperasi Syariah Kota Serang',
      'abstrak':
          'Memodelkan relasi transaksi antar anggota secara real-time guna mendeteksi pola fraud.',
      'skor_kemiripan': 11.4,
      'status_verifikasi': 'Menunggu Verifikasi Kaprodi',
      'created_at': '30/10/2026 14:30',
      'catatan_kaprodi': '',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initSearchEngine();
  }

  Future<void> _initSearchEngine() async {
    // Memuat seluruh 80 skripsi alumni (30 inti + 50 tambahan)
    _engine.addAll(ThesisRepositoryData.all);
    _searchHistory = await _historyService.load();
    await _loadSavedSubmissionsFromDb();
    _loadPreset('safe');
    _runSearch('klasifikasi penyakit padi cnn', true, false);
  }

  Future<void> _loadSavedSubmissionsFromDb() async {
    try {
      final rows = await DatabaseHelper.instance.getAllPengajuanSkripsi();
      if (rows.isNotEmpty) {
        _riwayatPengajuan = rows
            .map((r) => Map<String, dynamic>.from(r))
            .toList();
      }
    } catch (_) {}

    for (final row in _riwayatPengajuan) {
      final id = 'SUB-${row['id'] ?? row['judul'].hashCode}';
      _engine.add(
        ThesisDocument(
          id: id,
          title: (row['judul'] ?? '').toString(),
          abstractText: (row['abstrak'] ?? '').toString(),
          author: (row['nama'] ?? 'Muhammad Febri Adi Nugroho').toString(),
          nim: (row['nim'] ?? '14012300005').toString(),
          prodi: (row['prodi'] ?? 'Teknik Informatika').toString(),
          year: 2026,
          method: (row['metode'] ?? '-').toString(),
          caseStudy: (row['studi_kasus'] ?? '-').toString(),
          keywords: TextPreprocessor.contentWords(
            (row['judul'] ?? '').toString(),
          ),
          source: 'pengajuan',
          status: (row['status_verifikasi'] ?? 'Diajukan').toString(),
        ),
      );
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    _titleController.dispose();
    _methodController.dispose();
    _caseStudyController.dispose();
    _abstractController.dispose();
    super.dispose();
  }

  // ===================== LOGIKA TAB 1: SEARCH ENGINE =====================

  void _onSearchQueryChanged(String value) {
    final suggestions = _engine.suggest(value, limit: 5);
    setState(() {
      _autocompleteSuggestions = suggestions;
    });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      _runSearch(value, true, false);
    });
  }

  Future<void> _runSearch([
    String? customQuery,
    bool resetPage = true,
    bool saveHistory = true,
  ]) async {
    final q = (customQuery ?? _searchController.text).trim();
    if (customQuery != null && _searchController.text != customQuery) {
      _searchController.text = customQuery;
    }
    if (resetPage) _pageSize = 15;
    if (saveHistory && q.length >= 3) {
      _searchHistory = await _historyService.add(q);
    }
    if (!mounted) return;
    setState(() {
      _autocompleteSuggestions = [];
      if (q.isEmpty) {
        _searchResponse = null;
      } else {
        _searchResponse = _engine.search(
          q,
          semantic: _semanticEnabled,
          prodi: _selectedFilterProdi,
          source: _selectedFilterSource,
          yearFrom: _selectedYear,
          yearTo: _selectedYear,
          sortByYear: _sortByYear,
          limit: _pageSize,
        );
      }
    });
  }

  void _openDocDetail(ThesisDocument doc, {Set<String> highlights = const {}}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ThesisDetailScreen(
          doc: doc,
          engine: _engine,
          highlightStems: highlights,
          onCompare: (selectedDoc) {
            _titleController.text = selectedDoc.title;
            _methodController.text = selectedDoc.method;
            _caseStudyController.text = selectedDoc.caseStudy;
            _abstractController.text = selectedDoc.abstractText;
            _calculateRealSimilarity();
            _tabController.animateTo(1);
          },
        ),
      ),
    );
  }

  // ===================== LOGIKA TAB 2: CEK KEMIRIPAN & AJUKAN =====================

  void _onProposalInputChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 280),
      _calculateRealSimilarity,
    );
  }

  void _calculateRealSimilarity() {
    final report = _engine.checkSimilarity(
      title: _titleController.text.trim(),
      method: _methodController.text.trim(),
      caseStudy: _caseStudyController.text.trim(),
      abstractText: _abstractController.text.trim(),
      limit: 5,
    );
    if (mounted) {
      setState(() {
        _similarityReport = report;
      });
    }
  }

  void _loadPreset(String mode) {
    if (mode == 'safe') {
      _titleController.text =
          'Deteksi Anomali Transaksi Keuangan Mikro Berbasis Spatio-Temporal Graph Neural Network (ST-GNN) pada Koperasi Syariah Banten';
      _methodController.text = 'Spatio-Temporal GNN';
      _caseStudyController.text = 'Koperasi Syariah Kota Serang';
      _abstractController.text =
          'Penelitian ini mengusulkan arsitektur Spatio-Temporal Graph Neural Network untuk memodelkan relasi transaksi antar anggota secara real-time guna mendeteksi pola fraud.';
    } else if (mode == 'moderate') {
      _titleController.text =
          'Identifikasi Dini Penyakit Daun Tanaman Padi Menggunakan Arsitektur Vision Transformer (ViT) pada Lahan Pertanian Kabupaten Serang';
      _methodController.text = 'Vision Transformer (ViT)';
      _caseStudyController.text = 'Dinas Pertanian Kabupaten Serang';
      _abstractController.text =
          'Menerapkan self-attention mechanism pada Vision Transformer (ViT) untuk meningkatkan akurasi klasifikasi penyakit hawar daun bakteri dan blas pada tanaman padi di Serang.';
    } else {
      _titleController.text =
          'Implementasi Metode Simple Additive Weighting (SAW) pada Sistem Pendukung Keputusan Penerima Bansos di Kecamatan Cipocok Jaya';
      _methodController.text = 'Simple Additive Weighting (SAW)';
      _caseStudyController.text = 'Kecamatan Cipocok Jaya';
      _abstractController.text =
          'Merancang aplikasi sistem pendukung keputusan berbasis web untuk membantu aparat kelurahan menyeleksi warga penerima bantuan sosial dengan metode SAW.';
    }
    _calculateRealSimilarity();
  }

  Future<void> _submitProposal() async {
    final title = _titleController.text.trim();
    final method = _methodController.text.trim();
    final caseStudy = _caseStudyController.text.trim();
    final abstractText = _abstractController.text.trim();

    if (title.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Judul skripsi minimal 10 karakter.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    _calculateRealSimilarity();

    final maxScore = _similarityReport?.maxScore ?? 0.0;
    final verdict = _similarityReport?.verdict ?? SimilarityVerdict.aman;

    final now = DateTime.now();
    final formattedDate =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final statusVerifikasi = verdict == SimilarityVerdict.tinggi
        ? 'Menunggu Verifikasi (Kemiripan Tinggi)'
        : (verdict == SimilarityVerdict.review
              ? 'Menunggu Review Pembimbing'
              : 'Menunggu ACC Kaprodi (Aman)');

    final currentUser = await AuthService().getCurrentUser();
    final activeNim = currentUser?.nim ?? '14012300005';
    final activeNama = currentUser?.nama ?? 'Muhammad Febri Adi Nugroho';

    final newSubmission = <String, dynamic>{
      'nim': activeNim,
      'nama': activeNama,
      'prodi': _selectedProdi,
      'judul': title,
      'metode': method.isEmpty ? '-' : method,
      'studi_kasus': caseStudy.isEmpty ? '-' : caseStudy,
      'abstrak': abstractText.isEmpty ? '-' : abstractText,
      'skor_kemiripan': double.parse(maxScore.toStringAsFixed(1)),
      'status_verifikasi': statusVerifikasi,
      'created_at': formattedDate,
      'catatan_kaprodi': '',
    };

    try {
      final insertedId = await DatabaseHelper.instance.insertPengajuanSkripsi(
        newSubmission,
      );
      newSubmission['id'] = insertedId;
    } catch (_) {
      newSubmission['id'] = DateTime.now().millisecondsSinceEpoch;
    }

    final docId = 'SUB-${newSubmission['id']}';
    _engine.add(
      ThesisDocument(
        id: docId,
        title: title,
        abstractText: abstractText.isEmpty
            ? 'Pengajuan judul skripsi program studi $_selectedProdi dengan metode ${method.isEmpty ? "-" : method}.'
            : abstractText,
        author: activeNama,
        nim: activeNim,
        prodi: _selectedProdi,
        year: now.year,
        method: method.isEmpty ? '-' : method,
        caseStudy: caseStudy.isEmpty ? '-' : caseStudy,
        keywords: TextPreprocessor.contentWords(title),
        source: 'pengajuan',
        status: statusVerifikasi,
      ),
    );

    if (!mounted) return;

    setState(() {
      _riwayatPengajuan.insert(0, newSubmission);
      _isSubmitting = false;
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Pengajuan & Indexing Berhasil!',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Judul Anda telah tersimpan di SQLite dan masuk ke Inverted Index Search Engine UNIBA:',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Skor Hybrid AI: ${maxScore.toStringAsFixed(1)}%\n'
                    'Status: $statusVerifikasi\n'
                    'Total Dokumen Terindeks: ${_engine.documentCount} Skripsi',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xFF1E3A8A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _tabController.animateTo(2);
            },
            child: Text(
              'Buka Mode Kaprodi',
              style: GoogleFonts.poppins(
                color: const Color(0xFF4F46E5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _tabController.animateTo(0);
              _runSearch(title);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
            ),
            child: Text(
              'Cari di Search Engine',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSubmission(int index, Map<String, dynamic> item) async {
    final id = item['id'];
    if (id is int) {
      try {
        await DatabaseHelper.instance.deletePengajuanSkripsi(id);
      } catch (e) {
        debugPrint('Gagal hapus pengajuan di Firestore: $e');
      }
      _engine.remove('SUB-$id');
    }
    setState(() {
      _riwayatPengajuan.removeAt(index);
    });
    _calculateRealSimilarity();
  }

  Future<void> _updateKaprodiDecision(
    int index,
    String status,
    String catatan,
  ) async {
    final item = Map<String, dynamic>.from(_riwayatPengajuan[index]);
    item['status_verifikasi'] = status;
    item['catatan_kaprodi'] = catatan;

    final id = item['id'];
    if (id is int) {
      try {
        await DatabaseHelper.instance.updateStatusPengajuan(
          id,
          status,
          catatan: catatan,
        );
      } catch (e) {
        debugPrint('Gagal update status di Firestore: $e');
      }
    }

    final docId = 'SUB-${id ?? item['judul'].hashCode}';
    final existing = _engine.getById(docId);
    if (existing != null) {
      _engine.add(
        ThesisDocument(
          id: existing.id,
          title: existing.title,
          abstractText: existing.abstractText,
          author: existing.author,
          nim: existing.nim,
          prodi: existing.prodi,
          year: existing.year,
          method: existing.method,
          caseStudy: existing.caseStudy,
          keywords: existing.keywords,
          source: existing.source,
          status: status,
        ),
      );
    }

    if (!mounted) return;
    setState(() {
      _riwayatPengajuan[index] = item;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Keputusan Kaprodi disimpan: $status',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
      ),
    );
  }

  // ===================== UI BUILDER =====================

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF8FAFC), Color(0xFFEFF4FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          _buildTopEngineHeader(),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicator: BoxDecoration(
                color: const Color(0xFF1E3A8A),
                borderRadius: BorderRadius.circular(9),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF475569),
              labelStyle: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
              tabs: const [
                Tab(
                  icon: Icon(Icons.manage_search_rounded, size: 17),
                  text: 'Search Engine',
                ),
                Tab(
                  icon: Icon(Icons.fact_check_outlined, size: 17),
                  text: 'Ajukan & Cek',
                ),
                Tab(
                  icon: Icon(Icons.verified_user_outlined, size: 17),
                  text: 'Mode Kaprodi',
                ),
                Tab(
                  icon: Icon(Icons.analytics_outlined, size: 17),
                  text: 'Evaluasi IR',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSearchEngineTab(),
                _buildProposalAndSimilarityTab(),
                KaprodiTab(
                  submissions: _riwayatPengajuan,
                  engine: _engine,
                  onUpdateStatus: _updateKaprodiDecision,
                  onInspectSimilarity: (item) {
                    _titleController.text = (item['judul'] ?? '').toString();
                    _methodController.text = (item['metode'] ?? '').toString();
                    _caseStudyController.text =
                        (item['studi_kasus'] ?? '').toString();
                    _abstractController.text =
                        (item['abstrak'] ?? '').toString();
                    _calculateRealSimilarity();
                    _tabController.animateTo(1);
                  },
                ),
                IrEvaluationTab(
                  engine: _engine,
                  onTryQuery: (q) {
                    _tabController.animateTo(0);
                    _runSearch(q);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopEngineHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF3B5BDB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/binabangsa.png',
                  width: 38,
                  height: 38,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UNIBA Academic Thesis Search Engine',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'BM25F • Query Operator • Sinonim Semantik • Evaluasi IR',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildStatPill(
                Icons.library_books_outlined,
                '${_engine.documentCount} Skripsi',
              ),
              const SizedBox(width: 6),
              _buildStatPill(
                Icons.hub_outlined,
                '${_engine.vocabularySize} Kata Dasar',
              ),
              const SizedBox(width: 6),
              _buildStatPill(
                Icons.verified_outlined,
                '${_riwayatPengajuan.length} Pengajuan',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: const Color(0xFF38BDF8)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== TAB 1: SEARCH ENGINE SKRIPSI =====================

  Widget _buildSearchEngineTab() {
    final resp = _searchResponse;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchQueryChanged,
                  onSubmitted: (v) => _runSearch(v),
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    hintText:
                        'Cari judul, "frasa tepat", -kecuali, metode:cnn, tahun:2024...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: Colors.grey[500],
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF1E3A8A),
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _runSearch('', true, false);
                            },
                          ),
                        IconButton(
                          tooltip: 'Bantuan sintaks kueri lanjutan',
                          icon: Icon(
                            Icons.help_outline_rounded,
                            size: 19,
                            color: _showSyntaxHelp
                                ? const Color(0xFF4F46E5)
                                : Colors.grey[600],
                          ),
                          onPressed: () => setState(
                            () => _showSyntaxHelp = !_showSyntaxHelp,
                          ),
                        ),
                      ],
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),

                // Panel Bantuan Sintaks Kueri Lanjutan
                if (_showSyntaxHelp) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Operator Kueri Lanjutan (Klik contoh untuk langsung uji):',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E3A8A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _syntaxChip('"penyakit daun"', 'Frasa tepat'),
                            _syntaxChip('klasifikasi -svm', 'Kecualikan kata'),
                            _syntaxChip('metode:cnn padi', 'Filter metode'),
                            _syntaxChip(
                              'prodi:akuntansi umkm',
                              'Filter prodi',
                            ),
                            _syntaxChip(
                              'sentimen tahun:2024..2025',
                              'Rentang tahun',
                            ),
                            _syntaxChip('objek:serang spk', 'Filter lokasi'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                // Saran Autocomplete Real-Time
                if (_autocompleteSuggestions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _autocompleteSuggestions.map((sug) {
                      return ActionChip(
                        avatar: const Icon(
                          Icons.north_west_rounded,
                          size: 13,
                          color: Color(0xFF1E3A8A),
                        ),
                        label: Text(
                          sug,
                          style: GoogleFonts.poppins(fontSize: 11),
                        ),
                        backgroundColor: const Color(0xFFEEF2FF),
                        onPressed: () => _runSearch(sug),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 10),

                // Filter Bar: Semantik, Urutan, Prodi, Tahun, Sumber
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        selected: _semanticEnabled,
                        selectedColor: const Color(0xFFEEF2FF),
                        checkmarkColor: const Color(0xFF4F46E5),
                        label: Text(
                          'Sinonim Semantik AI',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _semanticEnabled
                                ? const Color(0xFF4F46E5)
                                : Colors.black87,
                          ),
                        ),
                        onSelected: (val) {
                          setState(() => _semanticEnabled = val);
                          _runSearch(null, false, false);
                        },
                      ),
                      const SizedBox(width: 6),
                      FilterChip(
                        selected: _sortByYear,
                        selectedColor: const Color(0xFFE0F2FE),
                        label: Text(
                          _sortByYear ? 'Tahun Terbaru' : 'Relevansi BM25',
                          style: GoogleFonts.poppins(fontSize: 11),
                        ),
                        onSelected: (val) {
                          setState(() => _sortByYear = val);
                          _runSearch(null, false, false);
                        },
                      ),
                      const SizedBox(width: 6),
                      _buildDropdownProdi(),
                      const SizedBox(width: 6),
                      _buildDropdownYear(),
                      const SizedBox(width: 6),
                      _buildDropdownSource(),
                    ],
                  ),
                ),

                // Riwayat Pencarian
                if (_searchHistory.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.history, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        'Riwayat:',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _searchHistory
                                .map(
                                  (h) => Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: InkWell(
                                      onTap: () => _runSearch(h),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Text(
                                          h,
                                          style: GoogleFonts.poppins(
                                            fontSize: 10.5,
                                            color: const Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 10),

          if (resp != null) ...[
            _buildSearchDiagnosticsCard(resp),
            const SizedBox(height: 10),
            if (resp.hits.isEmpty)
              _buildEmptySearchState()
            else ...[
              ...resp.hits.map((hit) => _buildSearchHitCard(hit)),
              if (resp.totalMatches > resp.hits.length)
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _pageSize += 15);
                      _runSearch(null, false, false);
                    },
                    icon: const Icon(Icons.expand_more),
                    label: Text(
                      'Muat Lebih Banyak (${resp.hits.length} dari ${resp.totalMatches})',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ] else ...[
            Text(
              'Semua Koleksi Repositori Skripsi (${_engine.documentCount})',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ..._engine.documents.take(20).map(
              (doc) => _buildSearchHitCard(
                SearchHit(
                  doc: doc,
                  score: 1.0,
                  relevance: 100,
                  coverage: 1.0,
                  matchedTerms: const {},
                  semanticTerms: const {},
                  snippet: doc.abstractText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _syntaxChip(String query, String desc) {
    return InkWell(
      onTap: () => _runSearch(query),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFC7D2FE)),
        ),
        child: Text(
          '$query ($desc)',
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            color: const Color(0xFF1E3A8A),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownProdi() {
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButton<String?>(
          value: _selectedFilterProdi,
          hint: Text('Semua Prodi', style: GoogleFonts.poppins(fontSize: 11)),
          style: GoogleFonts.poppins(fontSize: 11, color: Colors.black87),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Semua Prodi'),
            ),
            ..._prodiList.map(
              (p) => DropdownMenuItem<String?>(value: p, child: Text(p)),
            ),
          ],
          onChanged: (val) {
            setState(() => _selectedFilterProdi = val);
            _runSearch(null, true, false);
          },
        ),
      ),
    );
  }

  Widget _buildDropdownYear() {
    final years = _engine.years.reversed.toList();
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButton<int?>(
          value: _selectedYear,
          hint: Text('Semua Tahun', style: GoogleFonts.poppins(fontSize: 11)),
          style: GoogleFonts.poppins(fontSize: 11, color: Colors.black87),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Semua Tahun'),
            ),
            ...years.map(
              (y) => DropdownMenuItem<int?>(value: y, child: Text('$y')),
            ),
          ],
          onChanged: (val) {
            setState(() => _selectedYear = val);
            _runSearch(null, true, false);
          },
        ),
      ),
    );
  }

  Widget _buildDropdownSource() {
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButton<String?>(
          value: _selectedFilterSource,
          hint: Text('Semua Sumber', style: GoogleFonts.poppins(fontSize: 11)),
          style: GoogleFonts.poppins(fontSize: 11, color: Colors.black87),
          items: const [
            DropdownMenuItem<String?>(
              value: null,
              child: Text('Semua Sumber'),
            ),
            DropdownMenuItem<String?>(
              value: 'arsip',
              child: Text('Arsip Alumni'),
            ),
            DropdownMenuItem<String?>(
              value: 'pengajuan',
              child: Text('Pengajuan Baru'),
            ),
          ],
          onChanged: (val) {
            setState(() => _selectedFilterSource = val);
            _runSearch(null, true, false);
          },
        ),
      ),
    );
  }

  Widget _buildSearchDiagnosticsCard(SearchResponse resp) {
    final ms = (resp.elapsed.inMicroseconds / 1000.0).toStringAsFixed(2);
    final ops = resp.parsed?.describe() ?? const [];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                size: 16,
                color: Color(0xFF1E3A8A),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Ditemukan ${resp.totalMatches} dokumen dari ${resp.totalDocuments} skripsi ($ms ms)',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
              ),
            ],
          ),
          if (ops.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: ops
                  .map(
                    (o) => _buildTagChip(o, const Color(0xFF0F766E)),
                  )
                  .toList(),
            ),
          ],
          if (resp.prodiFacets.isNotEmpty) ...[
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: resp.prodiFacets.entries.map((e) {
                  final active = _selectedFilterProdi == e.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () {
                        setState(
                          () => _selectedFilterProdi = active ? null : e.key,
                        );
                        _runSearch(null, true, false);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF1E3A8A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Text(
                          '${e.key}: ${e.value}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? Colors.white
                                : const Color(0xFF1E3A8A),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          if (resp.correctedFrom != null) ...[
            const SizedBox(height: 4),
            Text(
              'Koreksi ejaan otomatis: "${resp.correctedFrom}" → "${resp.query}"',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.orange[800],
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else if (resp.didYouMean != null) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: () => _runSearch(resp.didYouMean!),
              child: Text(
                'Mungkin maksud Anda: "${resp.didYouMean}"?',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF4F46E5),
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
          if (resp.queryTerms.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Stem: ${resp.queryTerms.join(", ")}'
              '${resp.expandedTerms.isNotEmpty ? " • Sinonim AI: ${resp.expandedTerms.take(8).join(", ")}" : ""}',
              style: GoogleFonts.poppins(
                fontSize: 10.5,
                color: const Color(0xFF475569),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 44, color: Colors.grey),
          const SizedBox(height: 8),
          Text(
            'Tidak ada dokumen yang cocok dengan filter/kueri tersebut.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHitCard(SearchHit hit) {
    final doc = hit.doc;
    final isSubmission = doc.isSubmission;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openDocDetail(
        doc,
        highlights: {...hit.matchedTerms, ...hit.semanticTerms},
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSubmission
                ? const Color(0xFF4F46E5).withValues(alpha: 0.4)
                : const Color(0xFFE2E8F0),
          ),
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
                      color: isSubmission
                          ? const Color(0xFFEEF2FF)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isSubmission
                          ? 'PENGAJUAN • ${doc.status}'
                          : '${doc.id} • ${doc.prodi} • ${doc.year}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSubmission
                            ? const Color(0xFF4F46E5)
                            : const Color(0xFF1E3A8A),
                      ),
                    ),
                  ),
                ),
                if (hit.matchedTerms.isNotEmpty ||
                    hit.semanticTerms.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'BM25: ${hit.score.toStringAsFixed(2)} (${hit.relevance.toStringAsFixed(0)}%)',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF047857),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 7),
            _buildHighlightedText(
              doc.title,
              hit.matchedTerms,
              hit.semanticTerms,
              baseStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Oleh: ${doc.author} (${doc.nim}) • Metode: ${doc.method}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: const Color(0xFF64748B),
              ),
            ),
            if (hit.snippet.isNotEmpty) ...[
              const SizedBox(height: 6),
              _buildHighlightedText(
                hit.snippet,
                hit.matchedTerms,
                hit.semanticTerms,
                baseStyle: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: const Color(0xFF334155),
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      ...hit.matchedTerms
                          .take(3)
                          .map(
                            (t) => _buildTagChip(
                              'Cocok: $t',
                              const Color(0xFF047857),
                            ),
                          ),
                      ...hit.semanticTerms
                          .take(2)
                          .map(
                            (t) => _buildTagChip(
                              'Sinonim: $t',
                              const Color(0xFF4F46E5),
                            ),
                          ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openDocDetail(doc),
                  icon: const Icon(Icons.menu_book_outlined, size: 15),
                  label: Text(
                    'Detail & Serupa',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildHighlightedText(
    String text,
    Set<String> exactStems,
    Set<String> semanticStems, {
    required TextStyle baseStyle,
  }) {
    if (exactStems.isEmpty && semanticStems.isEmpty) {
      return Text(text, style: baseStyle);
    }
    final tokens = text.split(' ');
    final spans = <TextSpan>[];
    for (var i = 0; i < tokens.length; i++) {
      final word = tokens[i];
      final clean = TextPreprocessor.normalize(word);
      final stem = clean.isEmpty ? '' : TextPreprocessor.stem(clean);
      final isExact = stem.isNotEmpty && exactStems.contains(stem);
      final isSem = !isExact && stem.isNotEmpty && semanticStems.contains(stem);

      spans.add(
        TextSpan(
          text: i == tokens.length - 1 ? word : '$word ',
          style: isExact
              ? baseStyle.copyWith(
                  backgroundColor: const Color(0xFFFEF08A),
                  color: const Color(0xFF0F172A),
                  fontWeight: FontWeight.bold,
                )
              : (isSem
                    ? baseStyle.copyWith(
                        backgroundColor: const Color(0xFFE0E7FF),
                        color: const Color(0xFF1E3A8A),
                        fontWeight: FontWeight.w600,
                      )
                    : baseStyle),
        ),
      );
    }
    return RichText(text: TextSpan(children: spans));
  }

  // ===================== TAB 2: FORM PENGAJUAN & CEK KEMIRIPAN =====================

  Widget _buildProposalAndSimilarityTab() {
    final report = _similarityReport;
    final maxScore = report?.maxScore ?? 0.0;
    final verdict = report?.verdict ?? SimilarityVerdict.aman;
    final statusColor = verdict == SimilarityVerdict.tinggi
        ? const Color(0xFFEF4444)
        : (verdict == SimilarityVerdict.review
              ? const Color(0xFFF59E0B)
              : const Color(0xFF10B981));
    final statusLabel = verdict == SimilarityVerdict.tinggi
        ? 'Kemiripan Tinggi (> 50%) • Perlu Revisi'
        : (verdict == SimilarityVerdict.review
              ? 'Kemiripan Moderat (25% - 50%) • Perlu Review'
              : 'Originalitas Aman (< 25%) • Layak Diajukan');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildScenarioChip(
                  label: 'Contoh Aman',
                  color: const Color(0xFF10B981),
                  onTap: () => _loadPreset('safe'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildScenarioChip(
                  label: 'Contoh Moderat',
                  color: const Color(0xFFF59E0B),
                  onTap: () => _loadPreset('moderate'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildScenarioChip(
                  label: 'Contoh Plagiat',
                  color: const Color(0xFFEF4444),
                  onTap: () => _loadPreset('critical'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Card Form Pengajuan Judul Skripsi
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Form Pengajuan Judul Skripsi',
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        _titleController.clear();
                        _methodController.clear();
                        _caseStudyController.clear();
                        _abstractController.clear();
                        _calculateRealSimilarity();
                      },
                      icon: const Icon(Icons.clear_all, size: 17),
                      label: Text(
                        'Reset',
                        style: GoogleFonts.poppins(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
                DropdownButtonFormField<String>(
                  value: _selectedProdi,
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.black),
                  decoration: _inputDecoration(
                    'Program Studi',
                    Icons.school_outlined,
                  ),
                  items: _prodiList
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedProdi = val);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleController,
                  maxLines: 2,
                  onChanged: _onProposalInputChanged,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: _inputDecoration(
                    'Rencana Judul Skripsi Anda *',
                    Icons.title,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _methodController,
                        onChanged: _onProposalInputChanged,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: _inputDecoration(
                          'Metode / Algoritma *',
                          Icons.psychology_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _caseStudyController,
                        onChanged: _onProposalInputChanged,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: _inputDecoration(
                          'Objek / Studi Kasus',
                          Icons.location_on_outlined,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _abstractController,
                  maxLines: 2,
                  onChanged: _onProposalInputChanged,
                  style: GoogleFonts.poppins(fontSize: 12.5),
                  decoration: _inputDecoration(
                    'Ringkasan Masalah / Abstrak *',
                    Icons.description_outlined,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: OutlinedButton.icon(
                          onPressed: _calculateRealSimilarity,
                          icon: const Icon(Icons.radar, size: 17),
                          label: Text(
                            'Analisis Ulang',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submitProposal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3A8A),
                          ),
                          icon: const Icon(
                            Icons.send_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          label: Text(
                            _isSubmitting ? 'Menyimpan...' : 'Ajukan Judul',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Card Skor Kemiripan Hybrid + Penjelasan "Mengapa Mirip?"
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: statusColor.withValues(alpha: 0.12),
                      child: Icon(
                        verdict == SimilarityVerdict.tinggi
                            ? Icons.cancel
                            : (verdict == SimilarityVerdict.review
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle),
                        color: statusColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                          Text(
                            'Skor Kemiripan Hybrid Tertinggi: ${maxScore.toStringAsFixed(1)}%',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (maxScore / 100).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  report?.recommendation ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: Colors.black87,
                  ),
                ),
                if (report != null && report.riskyTerms.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Saran Perbaikan Judul — Kata penyumbang kemiripan terbesar: ${report.riskyTerms.join(", ")}. Coba ubah objek studi kasus atau kombinasikan dengan metode lain.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF991B1B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          if (report != null && report.results.isNotEmpty) ...[
            Text(
              '5 Skripsi Terdekat + Penjelasan "Mengapa Mirip?"',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...report.results.map(_buildSimilarityResultCard),
          ],

          const SizedBox(height: 14),

          // Riwayat Pengajuan Judul Mahasiswa
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Riwayat Pengajuan Judul Saya (${_riwayatPengajuan.length})',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...List.generate(_riwayatPengajuan.length, (idx) {
                  final item = _riwayatPengajuan[idx];
                  final skor =
                      (item['skor_kemiripan'] as num?)?.toDouble() ?? 0.0;
                  final catatan = (item['catatan_kaprodi'] ?? '').toString();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF7494EC).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item['status_verifikasi'].toString(),
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E3A8A),
                                ),
                              ),
                            ),
                            Text(
                              '${skor.toStringAsFixed(1)}%',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: skor >= 50
                                    ? Colors.red
                                    : (skor >= 25
                                          ? Colors.orange
                                          : Colors.green),
                              ),
                            ),
                            if (_riwayatPengajuan.length > 1)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => _deleteSubmission(idx, item),
                              ),
                          ],
                        ),
                        Text(
                          item['judul'].toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (catatan.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Catatan Kaprodi: $catatan',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF047857),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimilarityResultCard(SimilarityResult r) {
    final score = r.hybrid;
    final badgeColor = score >= 50
        ? const Color(0xFFEF4444)
        : (score >= 25 ? const Color(0xFFF59E0B) : const Color(0xFF10B981));

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openDocDetail(r.doc, highlights: r.sharedTerms),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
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
                Expanded(
                  child: Text(
                    '${r.doc.id} • ${r.doc.prodi} • ${r.doc.year}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E3A8A),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${score.toStringAsFixed(1)}% Mirip',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              r.doc.title,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Oleh: ${r.doc.author} • Metode: ${r.doc.method}',
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[700]),
            ),
            const Divider(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricCol(
                  'TF-IDF (45%)',
                  '${(r.lexical * 100).toStringAsFixed(0)}%',
                  const Color(0xFF1E3A8A),
                ),
                _buildMetricCol(
                  'Semantik (30%)',
                  '${(r.semantic * 100).toStringAsFixed(0)}%',
                  const Color(0xFF4F46E5),
                ),
                _buildMetricCol(
                  'Bigram (15%)',
                  '${(r.structural * 100).toStringAsFixed(0)}%',
                  Colors.teal,
                ),
                _buildMetricCol(
                  'Entitas (10%)',
                  '${(r.entity * 100).toStringAsFixed(0)}%',
                  Colors.deepPurple,
                ),
              ],
            ),
            // Panel "Mengapa Mirip?"
            if (r.sharedTerms.isNotEmpty ||
                r.sharedConcepts.isNotEmpty ||
                r.sharedBigrams.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 5,
                runSpacing: 4,
                children: [
                  ...r.sharedTerms
                      .take(5)
                      .map(
                        (t) =>
                            _buildTagChip('Kata: $t', const Color(0xFF047857)),
                      ),
                  ...r.sharedConcepts
                      .take(3)
                      .map(
                        (c) => _buildTagChip(
                          'Konsep: $c',
                          const Color(0xFF4F46E5),
                        ),
                      ),
                  ...r.sharedBigrams
                      .take(2)
                      .map(
                        (b) => _buildTagChip(
                          'Frasa: "$b"',
                          const Color(0xFFD97706),
                        ),
                      ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCol(String label, String val, Color color) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildScenarioChip({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      prefixIcon: Icon(icon, color: const Color(0xFF1E3A8A), size: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}
