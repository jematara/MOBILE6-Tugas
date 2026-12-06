import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tugas9/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final pwController = TextEditingController();
  final confirmPwController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  bool hidePw = true;
  bool hideConfirmPw = true;

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email tidak boleh kosong';
    final regex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,}$');
    if (!regex.hasMatch(email)) return 'Format email tidak valid';
    return null;
  }

  String? validatePassword(String? value) {
    final pw = value?.trim() ?? '';
    if (pw.isEmpty) return 'Password tidak boleh kosong';
    if (pw.length < 6) return 'Password minimal 6 karakter';
    if (!isLogin) {
      if (!RegExp(r'[A-Za-z]').hasMatch(pw)) {
        return 'Password harus mengandung huruf';
      }
      if (!RegExp(r'[0-9]').hasMatch(pw)) {
        return 'Password harus mengandung angka';
      }
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    final confirm = value?.trim() ?? '';
    if (confirm.isEmpty) return 'Konfirmasi password tidak boleh kosong';
    if (confirm != pwController.text.trim()) {
      return 'Konfirmasi password tidak sama dengan password';
    }
    return null;
  }

  String firebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan';
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan';
      case 'wrong-password':
        return 'Password yang dimasukkan salah';
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Email atau password salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar, silakan gunakan email lain atau login';
      case 'weak-password':
        return 'Password terlalu lemah, gunakan minimal 6 karakter';
      case 'operation-not-allowed':
        return 'Metode login email/password belum diaktifkan di Firebase';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda';
      default:
        return 'Terjadi kesalahan. Silakan coba lagi';
    }
  }

  void showMessage(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    final email = emailController.text.trim();
    final password = pwController.text.trim();

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        isRegistering.value = true;

        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        await FirebaseAuth.instance.signOut();

        if (!mounted) return;
        setState(() {
          isLogin = true;
          emailController.text = email;
          pwController.clear();
          confirmPwController.clear();
        });
        _formKey.currentState?.reset();
        emailController.text = email;

        showMessage('Registrasi berhasil! Silakan login.', isError: false);
      }
    } on FirebaseAuthException catch (e) {
      showMessage(firebaseErrorMessage(e));
    } catch (_) {
      showMessage('Terjadi kesalahan. Silakan coba lagi');
    } finally {
      isRegistering.value = false;
      if (mounted) setState(() => isLoading = false);
    }
  }

  void toggleMode() {
    setState(() {
      isLogin = !isLogin;
      hidePw = true;
      hideConfirmPw = true;
    });
    pwController.clear();
    confirmPwController.clear();
    _formKey.currentState?.reset();
  }

  @override
  void dispose() {
    emailController.dispose();
    pwController.dispose();
    confirmPwController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 350),
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock, size: 70),
                    const SizedBox(height: 15),
                    Text(
                      isLogin ? 'Login Firebase' : 'Register Firebase',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      enabled: !isLoading,
                      validator: validateEmail,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: pwController,
                      obscureText: hidePw,
                      enabled: !isLoading,
                      textInputAction:
                          isLogin ? TextInputAction.done : TextInputAction.next,
                      validator: validatePassword,
                      onFieldSubmitted: (_) {
                        if (isLogin && !isLoading) submit();
                      },
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePw ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () => setState(() => hidePw = !hidePw),
                        ),
                      ),
                    ),
                    if (!isLogin) ...[
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: confirmPwController,
                        obscureText: hideConfirmPw,
                        enabled: !isLoading,
                        textInputAction: TextInputAction.done,
                        validator: validateConfirmPassword,
                        onFieldSubmitted: (_) {
                          if (!isLoading) submit();
                        },
                        decoration: InputDecoration(
                          labelText: 'Konfirmasi Password',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              hideConfirmPw
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () => setState(
                                () => hideConfirmPw = !hideConfirmPw),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: isLoading ? null : submit,
                        child: isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                isLogin ? 'Login' : 'Register',
                                style: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: isLoading ? null : toggleMode,
                      child: Text(
                        isLogin
                            ? 'Belum punya akun? Register'
                            : 'Sudah punya akun? Login',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}