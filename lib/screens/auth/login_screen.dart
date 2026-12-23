import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniba/screens/dashboard/home_screen.dart';
import 'package:uniba/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers untuk Login
  final TextEditingController _nimController = TextEditingController(
    text: '14012300005',
  );
  final TextEditingController _passwordController = TextEditingController(
    text: 'password123',
  );

  // Controllers untuk Registrasi Mahasiswa Baru
  final TextEditingController _regNamaController = TextEditingController();
  final TextEditingController _regNimController = TextEditingController();
  final TextEditingController _regEmailController = TextEditingController();
  final TextEditingController _regTeleponController = TextEditingController();
  final TextEditingController _regAlamatController = TextEditingController();
  final TextEditingController _regPasswordController = TextEditingController();
  final TextEditingController _regConfirmPasswordController =
      TextEditingController();

  String _selectedProdi = 'Teknik Informatika';
  String _selectedSemester = 'Semester 1';

  final List<String> _prodiOptions = const [
    'Teknik Informatika',
    'Sistem Informasi',
    'Ilmu Komputer',
    'Teknik Industri',
    'Manajemen',
    'Akuntansi',
    'Pendidikan Bahasa Inggris',
    'Ilmu Hukum',
  ];

  final List<String> _semesterOptions = const [
    'Semester 1',
    'Semester 2',
    'Semester 3',
    'Semester 4',
    'Semester 5',
    'Semester 6',
    'Semester 7',
    'Semester 8',
  ];

  final AuthService _authService = AuthService();
  bool _obscurePassword = true;
  bool _obscureRegPassword = true;
  bool _isLoading = false;
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _nimController.dispose();
    _passwordController.dispose();
    _regNamaController.dispose();
    _regNimController.dispose();
    _regEmailController.dispose();
    _regTeleponController.dispose();
    _regAlamatController.dispose();
    _regPasswordController.dispose();
    _regConfirmPasswordController.dispose();
    super.dispose();
  }

  void _navigateToDashboard() {
    try {
      context.go('/dashboard');
    } catch (_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    }
  }

  Future<void> _login() async {
    if (_nimController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showSnackBar('Masukkan NIM dan password', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _authService.login(
        nim: _nimController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (result.success) {
        _showSnackBar(result.message, isError: false);
        _navigateToDashboard();
      } else {
        _showSnackBar(result.message, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Terjadi kesalahan saat login: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _registerStudent({required bool autoLoginAfterRegister}) async {
    final nama = _regNamaController.text.trim();
    final nim = _regNimController.text.trim();
    final email = _regEmailController.text.trim();
    final telepon = _regTeleponController.text.trim();
    final alamat = _regAlamatController.text.trim();
    final password = _regPasswordController.text;
    final confirmPassword = _regConfirmPasswordController.text;

    if (nama.isEmpty || nim.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackBar(
        'Nama Lengkap, NIM, Email, dan Password wajib diisi!',
        isError: true,
      );
      return;
    }

    if (password.length < 6) {
      _showSnackBar(
        'Password minimal terdiri dari 6 karakter',
        isError: true,
      );
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar(
        'Konfirmasi password tidak cocok dengan password',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _authService.register(
        nim: nim,
        password: password,
        nama: nama,
        email: email,
        telepon: telepon.isEmpty ? '+62 812-0000-0000' : telepon,
        prodi: _selectedProdi,
        semester: _selectedSemester,
        alamat: alamat.isEmpty ? 'Kota Serang, Banten' : alamat,
        autoLogin: autoLoginAfterRegister,
      );

      if (!mounted) return;

      if (result.success) {
        // Isi otomatis form login dengan akun yang baru didaftarkan
        _nimController.text = nim;
        _passwordController.text = password;

        _showSnackBar(result.message, isError: false);

        if (autoLoginAfterRegister) {
          _navigateToDashboard();
        } else {
          setState(() {
            _isRegisterMode = false;
          });
        }
      } else {
        _showSnackBar(result.message, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal melakukan registrasi: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _fillSampleNewStudent() {
    final randomSuffix = (100 + DateTime.now().second * 13).toString().padLeft(
      3,
      '0',
    );
    setState(() {
      _regNamaController.text = 'Rizky Pratama Putra';
      _regNimController.text = '14012600$randomSuffix';
      _regEmailController.text = 'rizky.$randomSuffix@uniba.ac.id';
      _regTeleponController.text = '+62 813-8899-77$randomSuffix';
      _selectedProdi = 'Teknik Informatika';
      _selectedSemester = 'Semester 1';
      _regAlamatController.text = 'Jl. Raya Jakarta Km. 4 Pakupatan, Serang';
      _regPasswordController.text = 'uniba123';
      _regConfirmPasswordController.text = 'uniba123';
    });
    _showSnackBar(
      'Contoh data mahasiswa baru berhasil diisi (Pass: uniba123)',
      isError: false,
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      body: Stack(
        children: [
          // Background Watermark Logo Universitas Bina Bangsa (assets/binabangsa.png)
          Positioned.fill(
            child: Center(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.08,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/binabangsa.png',
                      width: isDesktop ? 520 : 340,
                      height: isDesktop ? 520 : 340,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: -60,
            right: -60,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.05,
                child: ClipOval(
                  child: Image.asset(
                    'assets/binabangsa.png',
                    width: 240,
                    height: 240,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.05,
                child: ClipOval(
                  child: Image.asset(
                    'assets/binabangsa.png',
                    width: 240,
                    height: 240,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),

          // Main Split Card Layout
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: isDesktop ? 900 : size.width * 0.92,
                constraints: BoxConstraints(
                  maxWidth: 900,
                  minHeight: isDesktop ? 550 : 0,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.96),
                  borderRadius: BorderRadius.circular(isDesktop ? 30 : 20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: _isRegisterMode
                  ? _buildRegistrationForm()
                  : _buildLoginForm(),
            ),
          ),
          Container(
            width: 340,
            decoration: const BoxDecoration(
              color: Color(0xFF7494EC),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: _buildWelcomeSection(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF7494EC),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: _buildWelcomeSection(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: _isRegisterMode ? _buildRegistrationForm() : _buildLoginForm(),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Masuk',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Silakan masuk dengan NIM dan password Anda',
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 28),
        _buildInputField(
          Icons.person_outline,
          'NIM',
          controller: _nimController,
        ),
        const SizedBox(height: 18),
        _buildInputField(
          Icons.lock_outline,
          'Password',
          controller: _passwordController,
          isPassword: true,
        ),
        const SizedBox(height: 12),
        Text(
          'Akun Default: NIM 14012300005 | Pass: password123',
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            color: const Color(0xFF7494EC),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _login,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7494EC),
              disabledBackgroundColor: Colors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 2,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Masuk',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                _isRegisterMode = true;
              });
            },
            icon: const Icon(
              Icons.person_add_alt_1_rounded,
              size: 18,
              color: Color(0xFF7494EC),
            ),
            label: Text(
              'Belum punya akun? Registrasi Mahasiswa Baru',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF7494EC),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registrasi Mahasiswa Baru',
                    style: GoogleFonts.poppins(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lengkapi biodata akademik untuk membuat akun SIAKAD & Skripsi UNIBA',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: _fillSampleNewStudent,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF7494EC).withOpacity(0.1),
                foregroundColor: const Color(0xFF7494EC),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
              label: Text(
                'Isi Contoh',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildInputField(
          Icons.badge_outlined,
          'Nama Lengkap Mahasiswa *',
          controller: _regNamaController,
        ),
        const SizedBox(height: 12),
        _buildInputField(
          Icons.numbers_rounded,
          'NIM (Nomor Induk Mahasiswa) *',
          controller: _regNimController,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        _buildInputField(
          Icons.email_outlined,
          'Email Kampus / Pribadi *',
          controller: _regEmailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        _buildInputField(
          Icons.phone_android_outlined,
          'Nomor Telepon / WhatsApp',
          controller: _regTeleponController,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 12),
        // Dropdown Program Studi & Semester
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildDropdownField(
                icon: Icons.school_outlined,
                value: _selectedProdi,
                items: _prodiOptions,
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedProdi = val);
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: _buildDropdownField(
                icon: Icons.calendar_today_outlined,
                value: _selectedSemester,
                items: _semesterOptions,
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedSemester = val);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildInputField(
          Icons.location_on_outlined,
          'Alamat Lengkap Domisili',
          controller: _regAlamatController,
        ),
        const SizedBox(height: 12),
        _buildInputField(
          Icons.lock_outline,
          'Password Baru (Min. 6 Karakter) *',
          controller: _regPasswordController,
          isPassword: true,
          useRegObscure: true,
        ),
        const SizedBox(height: 12),
        _buildInputField(
          Icons.verified_user_outlined,
          'Konfirmasi Password *',
          controller: _regConfirmPasswordController,
          isPassword: true,
          useRegObscure: true,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isLoading
                ? null
                : () => _registerStudent(autoLoginAfterRegister: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7494EC),
              disabledBackgroundColor: Colors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 2,
            ),
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(
                    Icons.how_to_reg_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
            label: Text(
              _isLoading ? 'Memproses...' : 'Daftar & Langsung Masuk',
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: _isLoading
                ? null
                : () => _registerStudent(autoLoginAfterRegister: false),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF7494EC),
              side: const BorderSide(color: Color(0xFF7494EC), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Simpan Akun & Kembali ke Login',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.center,
          child: ClipOval(
            child: Image.asset(
              "assets/binabangsa.png",
              width: 96,
              height: 96,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.school, size: 96, color: Colors.white);
              },
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _isRegisterMode
              ? 'Pendaftaran Akun Mahasiswa Baru'
              : 'Hallo, Selamat Datang Di UNIBA!',
          style: GoogleFonts.poppins(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _isRegisterMode
              ? 'Daftarkan NIM & data akademik Anda untuk mengakses Portal Perkuliahan serta Sistem Pengajuan Skripsi AI.'
              : 'Sistem Informasi Akademik & Pengajuan Judul Skripsi AI',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: Colors.white.withOpacity(0.92),
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _isRegisterMode = !_isRegisterMode;
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withOpacity(0.65), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: Icon(
              _isRegisterMode
                  ? Icons.login_rounded
                  : Icons.person_add_alt_1_rounded,
              color: Colors.white,
              size: 20,
            ),
            label: Text(
              _isRegisterMode
                  ? 'Sudah Punya Akun? Masuk'
                  : 'Registrasi Mahasiswa Baru',
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFEF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF7494EC),
          ),
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Row(
                children: [
                  Icon(icon, color: const Color(0xFF7494EC), size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildInputField(
    IconData icon,
    String hint, {
    TextEditingController? controller,
    bool isPassword = false,
    bool useRegObscure = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final obscure = useRegObscure ? _obscureRegPassword : _obscurePassword;

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword ? obscure : false,
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        color: Colors.black,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          fontSize: 13.5,
          color: const Color(0xFF888888),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: const Color(0xFFEFEFEF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF7494EC), width: 2),
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF7494EC), size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    if (useRegObscure) {
                      _obscureRegPassword = !_obscureRegPassword;
                    } else {
                      _obscurePassword = !_obscurePassword;
                    }
                  });
                },
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
