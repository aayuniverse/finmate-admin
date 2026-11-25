import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'theme.dart';
import 'firebase_options.dart';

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
      home: const _CekKoneksiPage(),
    );
  }
}

class _CekKoneksiPage extends StatelessWidget {
  const _CekKoneksiPage();

  @override
  Widget build(BuildContext context) {
    final projectId = Firebase.app().options.projectId;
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
                'FinMate Admin',
                style: teks(size: 24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text('Terhubung ke Firebase', style: teks(size: 12)),
              const SizedBox(height: 4),
              Text(projectId, style: teks(size: 14, weight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
