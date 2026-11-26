import 'package:flutter/material.dart';

import '../../services/admin_auth_service.dart';
import '../../theme.dart';
import '../../widgets/form_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AdminAuthService();

  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _auth.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
      // Berhasil: perpindahan halaman ditangani oleh main.dart.
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaLatar,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 36,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: warnaBorder.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/logos/main-logo.png',
                        width: 72,
                        height: 72,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'FinMate',
                      textAlign: TextAlign.center,
                      style: teks(size: 24, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Masuk untuk melanjutkan',
                      textAlign: TextAlign.center,
                      style: teks(size: 12),
                    ),
                    const SizedBox(height: 28),
                    KolomInput(
                      label: 'Email',
                      hint: 'Email admin',
                      ikon: Icons.email,
                      controller: _emailController,
                      tipe: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    KolomInput(
                      label: 'Password',
                      hint: 'Password',
                      ikon: Icons.lock,
                      password: true,
                      controller: _passwordController,
                      onSubmitted: (_) => _login(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: teks(size: 11.5, color: Colors.red.shade700),
                      ),
                    ],
                    const SizedBox(height: 22),
                    TombolUtama(
                      teks: _loading ? 'Memproses...' : 'Masuk',
                      onPressed: _loading ? null : _login,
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
