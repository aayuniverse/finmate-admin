import 'package:flutter/material.dart';

import '../../services/user_stats_service.dart';
import '../../widgets/stat_card.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  final _stats = UserStatsService();
  late final Future<int> _total = _stats.totalUsers();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final lebarKartu = w >= 900
            ? (w - 32) / 3
            : w >= 560
            ? (w - 16) / 2
            : w;

        return SingleChildScrollView(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: lebarKartu,
                child: FutureBuilder<int>(
                  future: _total,
                  builder: (context, snap) {
                    String nilai = '...';
                    String? ket;
                    if (snap.hasError) {
                      nilai = '-';
                      ket = 'Gagal memuat: ${snap.error}';
                    } else if (snap.hasData) {
                      nilai = '${snap.data}';
                      ket = 'Akun terdaftar di aplikasi';
                    }
                    return StatCard(
                      label: 'Total Pengguna',
                      nilai: nilai,
                      ikon: Icons.people_outline,
                      keterangan: ket,
                    );
                  },
                ),
              ),
              SizedBox(
                width: lebarKartu,
                child: const StatCard(
                  label: 'Pengguna Online',
                  nilai: '-',
                  ikon: Icons.sensors,
                  keterangan: 'Menunggu fitur presence di aplikasi mobile',
                ),
              ),
              SizedBox(
                width: lebarKartu,
                child: const StatCard(
                  label: 'Pengguna Tidak Aktif',
                  nilai: '-',
                  ikon: Icons.person_off_outlined,
                  keterangan: 'Menunggu data aktivitas terakhir',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
