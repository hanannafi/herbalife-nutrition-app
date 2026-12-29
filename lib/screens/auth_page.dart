
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

class AuthPage extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const AuthPage({
    super.key,
    required this.onLoginSuccess,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool isRegister = false;
  bool isLoading = false;
  bool obscurePassword = true;

  static const Color green = Color(0xFF23864B);
  static const Color darkGreen = Color(0xFF145C35);
  static const Color lightGreen = Color(0xFFEAF5ED);
  static const Color background = Color(0xFFF7F9F7);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // LOGIN DAN REGISTER
  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      bool success;

      if (isRegister) {
        success = await _authService.register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        success = await _authService.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      if (!mounted) return;

      setState(() => isLoading = false);

      if (success) {
        if (isRegister) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pendaftaran berhasil. Silakan login.'),
              backgroundColor: green,
            ),
          );

          setState(() {
            isRegister = false;
            _passwordController.clear();
          });
        } else {
          widget.onLoginSuccess();
        }
      } else {
        showMessage('Autentikasi gagal. Silakan coba lagi.', Colors.red);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage(e.message, Colors.red);
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('Terjadi kesalahan: $e', Colors.red);
    }
  }

  // LOGIN GOOGLE
  Future<void> loginGoogle() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      final success = await _authService.loginWithGoogle();

      if (!mounted) return;

      if (!success) {
        setState(() => isLoading = false);
        showMessage('Login Google gagal dimulai.', Colors.red);
        return;
      }

      showMessage(
        'Silakan lanjutkan login menggunakan akun Google.',
        green,
      );

      setState(() => isLoading = false);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage(e.message, Colors.red);
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('Login Google gagal: $e', Colors.red);
    }
  }

  void showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void toggleAuthMode() {
    if (isLoading) return;

    setState(() {
      isRegister = !isRegister;
      obscurePassword = true;
      _formKey.currentState?.reset();
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // HEADER HIJAU
                  Container(
                    width: double.infinity,
                    height: 245,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF36A65F),
                          Color(0xFF23864B),
                          Color(0xFF145C35),
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(45),
                        bottomRight: Radius.circular(45),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -35,
                          top: -55,
                          child: _decorationCircle(180),
                        ),
                        Positioned(
                          left: -45,
                          bottom: -75,
                          child: _decorationCircle(155),
                        ),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.eco_rounded,
                                  color: Colors.white,
                                  size: 43,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'HERBALIFE',
                                style: TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 3,
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'N U T R I T I O N',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white,
                                  letterSpacing: 3,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Nourish Your Life, Every Day',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // FORM LOGIN
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 450),
                        child: Container(
                          padding: const EdgeInsets.all(23),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: darkGreen.withValues(alpha: 0.07),
                                blurRadius: 25,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  isRegister
                                      ? 'Buat Akun Baru'
                                      : 'Selamat Datang!',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF25352A),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isRegister
                                      ? 'Daftar untuk mulai menikmati produk kami.'
                                      : 'Masuk dan lanjutkan perjalanan hidup sehatmu.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 28),

                                if (isRegister) ...[
                                  _fieldLabel('Nama Lengkap'),
                                  const SizedBox(height: 9),
                                  TextFormField(
                                    controller: _nameController,
                                    textCapitalization:
                                    TextCapitalization.words,
                                    decoration: inputDecoration(
                                      'Masukkan nama lengkap',
                                      Icons.person_outline_rounded,
                                    ),
                                    validator: (value) {
                                      if (isRegister &&
                                          (value == null ||
                                              value.trim().isEmpty)) {
                                        return 'Nama wajib diisi';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                ],

                                _fieldLabel('Email'),
                                const SizedBox(height: 9),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: inputDecoration(
                                    'Masukkan email',
                                    Icons.email_outlined,
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                            .hasMatch(value.trim())) {
                                      return 'Masukkan email yang valid';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 20),

                                _fieldLabel('Password'),
                                const SizedBox(height: 9),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: obscurePassword,
                                  decoration: inputDecoration(
                                    'Minimal 6 karakter',
                                    Icons.lock_outline_rounded,
                                  ).copyWith(
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          obscurePassword = !obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.length < 6) {
                                      return 'Password minimal 6 karakter';
                                    }
                                    return null;
                                  },
                                ),

                                const SizedBox(height: 27),

                                // TOMBOL LOGIN
                                SizedBox(
                                  height: 55,
                                  child: FilledButton(
                                    onPressed:
                                    isLoading ? null : submitForm,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: green,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(15),
                                      ),
                                    ),
                                    child: isLoading
                                        ? const SizedBox(
                                      height: 23,
                                      width: 23,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                        : Text(
                                      isRegister
                                          ? 'DAFTAR SEKARANG'
                                          : 'LOGIN SEKARANG',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),

                                if (!isRegister) ...[
                                  const SizedBox(height: 23),

                                  const Row(
                                    children: [
                                      Expanded(child: Divider()),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                        child: Text(
                                          'ATAU',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(child: Divider()),
                                    ],
                                  ),

                                  const SizedBox(height: 20),

                                  SizedBox(
                                    height: 53,
                                    child: OutlinedButton(
                                      onPressed:
                                      isLoading ? null : loginGoogle,
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: Colors.black87,
                                        side: const BorderSide(
                                          color: Color(0xFFE2E8E3),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(15),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'G',
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF4285F4),
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'Lanjutkan dengan Google',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 24),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        isRegister
                                            ? 'Sudah punya akun?'
                                            : 'Belum punya akun?',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: toggleAuthMode,
                                      child: Text(
                                        isRegister ? 'Login' : 'Daftar',
                                        style: const TextStyle(
                                          color: green,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text(
                      'HERBALIFE NUTRITION © 2026',
                      style: TextStyle(
                        color: Colors.black38,
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _decorationCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF34443A),
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.black38,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: green,
        size: 21,
      ),
      filled: true,
      fillColor: const Color(0xFFF7F9F7),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5EBE6),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: green,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }
}
