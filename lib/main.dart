import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'features/login/login_page.dart';
import 'features/shell/admin_shell.dart';
import 'firebase_options.dart';
import 'services/admin_auth_service.dart';
import 'theme.dart';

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

/// Menentukan halaman: admin -> dashboard, selain itu -> login.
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
        if (snapshot.data == true) return const AdminShell();
        return const LoginPage();
      },
    );
  }
}
