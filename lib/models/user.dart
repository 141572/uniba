class User {
  final int? id;
  final String nim;
  final String password;
  final String nama;
  final String email;
  final String? telepon;
  final String? prodi;
  final String? semester;
  final String? alamat;
  final String? fotoProfil;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    this.id,
    required this.nim,
    required this.password,
    required this.nama,
    required this.email,
    this.telepon,
    this.prodi,
    this.semester,
    this.alamat,
    this.fotoProfil,
    this.createdAt,
    this.updatedAt,
  });

  // Konversi dari Map (database) ke Object
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      nim: map['nim'] as String,
      password: map['password'] as String,
      nama: map['nama'] as String,
      email: map['email'] as String,
      telepon: map['telepon'] as String?,
      prodi: map['prodi'] as String?,
      semester: map['semester'] as String?,
      alamat: map['alamat'] as String?,
      fotoProfil: map['foto_profil'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  // Konversi dari Object ke Map (untuk database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nim': nim,
      'password': password,
      'nama': nama,
      'email': email,
      'telepon': telepon,
      'prodi': prodi,
      'semester': semester,
      'alamat': alamat,
      'foto_profil': fotoProfil,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Copy with (untuk update data)
  User copyWith({
    int? id,
    String? nim,
    String? password,
    String? nama,
    String? email,
    String? telepon,
    String? prodi,
    String? semester,
    String? alamat,
    String? fotoProfil,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      nim: nim ?? this.nim,
      password: password ?? this.password,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      telepon: telepon ?? this.telepon,
      prodi: prodi ?? this.prodi,
      semester: semester ?? this.semester,
      alamat: alamat ?? this.alamat,
      fotoProfil: fotoProfil ?? this.fotoProfil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
