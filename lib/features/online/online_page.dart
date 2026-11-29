import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/presence_stats_service.dart';
import '../../services/user_stats_service.dart';
import '../../theme.dart';

const _warnaOnline = Color(0xFF2E9E5B);

const _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _waktu(DateTime t) {
  final jam =
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  final now = DateTime.now();
  final hariIni =
      t.year == now.year && t.month == now.month && t.day == now.day;
  return hariIni ? jam : '${t.day} ${_bulan[t.month - 1]} $jam';
}

class OnlinePage extends StatefulWidget {
  const OnlinePage({super.key});

  @override
  State<OnlinePage> createState() => _OnlinePageState();
}

class _OnlinePageState extends State<OnlinePage> {
  final _presence = PresenceStatsService();
  final _stats = UserStatsService();
  late final Stream<List<StatusOnline>> _status = _presence.watchStatus();
  late Future<Map<String, AppUser>> _pengguna = _muatPengguna();

  Future<Map<String, AppUser>> _muatPengguna() async {
    final semua = await _stats.semuaPengguna();
    return {for (final u in semua) u.id: u};
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: warnaBorder.withValues(alpha: 0.25)),
        ),
        child: StreamBuilder<List<StatusOnline>>(
          stream: _status,
          builder: (context, snap) {
            if (snap.hasError) {
              return Text(
                'Gagal memuat: ${snap.error}',
                style: teks(size: 12, color: Colors.red.shade700),
              );
            }
            if (!snap.hasData) {
              return const SizedBox(
                height: 200,
                child: Center(
                  child: CircularProgressIndicator(color: warnaUtama),
                ),
              );
            }

            final online = snap.data!.where((s) => s.online).toList()
              ..sort(
                (a, b) => (b.terakhirBerubah ?? DateTime(1970)).compareTo(
                  a.terakhirBerubah ?? DateTime(1970),
                ),
              );

            return FutureBuilder<Map<String, AppUser>>(
              future: _pengguna,
              builder: (context, us) {
                final peta = us.data ?? const <String, AppUser>{};

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: _warnaOnline,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${online.length} pengguna online sekarang',
                            style: teks(size: 14, weight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Muat ulang nama pengguna',
                          onPressed: () =>
                              setState(() => _pengguna = _muatPengguna()),
                          icon: const Icon(Icons.refresh, color: warnaUtama),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Diperbarui otomatis (real-time).',
                      style: teks(size: 11, color: warnaBorder),
                    ),
                    const SizedBox(height: 16),
                    if (online.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Tidak ada pengguna online saat ini.',
                            style: teks(size: 12),
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < online.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: warnaBorder.withValues(alpha: 0.2),
                          ),
                        _BarisOnline(
                          status: online[i],
                          user: peta[online[i].uid],
                        ),
                      ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _BarisOnline extends StatelessWidget {
  final StatusOnline status;
  final AppUser? user;
  const _BarisOnline({required this.status, required this.user});

  @override
  Widget build(BuildContext context) {
    final nama = (user?.name.isNotEmpty ?? false)
        ? user!.name
        : 'Pengguna tidak dikenal';
    final email = user?.email ?? status.uid;
    final t = status.terakhirBerubah;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: warnaUtama.withValues(alpha: 0.08),
            child: Text(
              nama[0].toUpperCase(),
              style: teks(size: 13, weight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks(size: 13, weight: FontWeight.w600),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks(size: 11, color: warnaBorder),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            t == null ? 'Online' : 'Online sejak ${_waktu(t)}',
            style: teks(size: 11, color: _warnaOnline, weight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
