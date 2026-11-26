import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'features/login/login_page.dart';
import 'firebase_options.dart';
import 'services/admin_auth_service.dart';
import 'theme.dart';
import 'widgets/form_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FinMateAdminApp());
}

class FinMateAdminApp extends StatelessWidget {
  const FinMateAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinMate Admin',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _GerbangAdmin(),
    );
  }
}

/// Menentukan halaman: admin -> beranda, selain itu -> login.
class _GerbangAdmin extends StatelessWidget {
  const _GerbangAdmin();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: AdminAuthService().isAdminStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: warnaUtama)),
          );
        }
        if (snapshot.data == true) return const _BerandaSementara();
        return const LoginPage();
      },
    );
  }
}

/// Halaman sementara, nanti diganti dengan dashboard sebenarnya.
class _BerandaSementara extends StatelessWidget {
  const _BerandaSementara();

  @override
  Widget build(BuildContext context) {
    final auth = AdminAuthService();
    return Scaffold(
      body: Center(
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: warnaBorder.withValues(alpha: 0.25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Login admin berhasil',
                style: teks(size: 20, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(auth.currentUser?.email ?? '-', style: teks(size: 12)),
              const SizedBox(height: 24),
              TombolUtama(teks: 'Logout', onPressed: auth.logout),
            ],
          ),
        ),
      ),
    );
  }
}
