import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../services/presence_stats_service.dart';
import '../../services/user_stats_service.dart';
import '../../widgets/stat_card.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  final _stats = UserStatsService();
  final _presence = PresenceStatsService();
  late final Future<List<AppUser>> _data = _stats.semuaPengguna();
  late final Stream<List<StatusOnline>> _status = _presence.watchStatus();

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
          child: FutureBuilder<List<AppUser>>(
            future: _data,
            builder: (context, snap) {
              String total = '...';
              String? ketTotal;
              String tidakAktif = '...';
              String? ketTidakAktif =
                  'Tidak aktif $batasTidakAktifDefault hari atau lebih';

              if (snap.hasError) {
                total = '-';
                tidakAktif = '-';
                ketTotal = 'Gagal memuat: ${snap.error}';
                ketTidakAktif = null;
              } else if (snap.hasData) {
                final semua = snap.data!;
                final jumlahTidakAktif = semua
                    .where((u) => u.tidakAktif(batasTidakAktifDefault))
                    .length;
                total = '${semua.length}';
                ketTotal = 'Akun terdaftar di aplikasi';
                tidakAktif = '$jumlahTidakAktif';
              }

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: lebarKartu,
                    child: StatCard(
                      label: 'Total Pengguna',
                      nilai: total,
                      ikon: Icons.people_outline,
                      keterangan: ketTotal,
                    ),
                  ),
                  SizedBox(
                    width: lebarKartu,
                    child: StreamBuilder<List<StatusOnline>>(
                      stream: _status,
                      builder: (context, st) {
                        String online = '...';
                        String? ketOnline = 'Diperbarui real-time';
                        if (st.hasError) {
                          online = '-';
                          ketOnline = 'Gagal memuat: ${st.error}';
                        } else if (st.hasData) {
                          online = '${st.data!.where((s) => s.online).length}';
                        }
                        return StatCard(
                          label: 'Pengguna Online',
                          nilai: online,
                          ikon: Icons.sensors,
                          keterangan: ketOnline,
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: lebarKartu,
                    child: StatCard(
                      label: 'Pengguna Tidak Aktif',
                      nilai: tidakAktif,
                      ikon: Icons.person_off_outlined,
                      keterangan: ketTidakAktif,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
