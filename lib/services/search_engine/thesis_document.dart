/// Model dokumen skripsi yang diindeks oleh mesin pencari.
class ThesisDocument {
  final String id;
  final String title;
  final String abstractText;
  final String author;
  final String nim;
  final String prodi;
  final int year;
  final String method;
  final String caseStudy;
  final List<String> keywords;

  /// 'arsip' = skripsi alumni yang sudah lulus, 'pengajuan' = judul yang baru diajukan.
  final String source;
  final String status;

  const ThesisDocument({
    required this.id,
    required this.title,
    required this.abstractText,
    required this.author,
    required this.nim,
    required this.prodi,
    required this.year,
    required this.method,
    required this.caseStudy,
    this.keywords = const [],
    this.source = 'arsip',
    this.status = 'Lulus',
  });

  bool get isSubmission => source == 'pengajuan';
}
