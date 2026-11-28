import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../services/user_stats_service.dart';
import '../../theme.dart';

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

const _pilihanHari = [1, 3, 7, 14, 30];

String _tgl(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

class _Baris {
  final AppUser user;
  final int? hari; // null = tanggal tidak diketahui
  const _Baris(this.user, this.hari);
}

class InactivePage extends StatefulWidget {
  const InactivePage({super.key});

  @override
  State<InactivePage> createState() => _InactivePageState();
}

class _InactivePageState extends State<InactivePage> {
  final _stats = UserStatsService();
  int _batas = batasTidakAktifDefault;
  late Future<List<AppUser>> _data = _stats.semuaPengguna();

  void _muatUlang() {
    setState(() => _data = _stats.semuaPengguna());
  }

  List<_Baris> _filter(List<AppUser> semua) {
    final sekarang = DateTime.now();
    final hasil = <_Baris>[];
    for (final u in semua) {
      final a = u.aktivitasTerakhir;
      final hari = a == null ? null : sekarang.difference(a).inDays;
      if (hari == null || hari >= _batas) hasil.add(_Baris(u, hari));
    }
    // Yang paling lama tidak aktif di atas.
    hasil.sort((x, y) => (y.hari ?? 1 << 30).compareTo(x.hari ?? 1 << 30));
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Tidak aktif selama',
                      style: teks(size: 12, weight: FontWeight.w500),
                    ),
                    for (final h in _pilihanHari)
                      ChoiceChip(
                        label: Text(
                          '$h hari',
                          style: teks(
                            size: 12,
                            weight: FontWeight.w500,
                            color: h == _batas ? Colors.white : warnaUtama,
                          ),
                        ),
                        selected: h == _batas,
                        showCheckmark: false,
                        selectedColor: warnaUtama,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: warnaBorder.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        onSelected: (_) => setState(() => _batas = h),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _muatUlang,
                icon: const Icon(Icons.refresh, color: warnaUtama),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: warnaBorder.withValues(alpha: 0.25)),
            ),
            child: FutureBuilder<List<AppUser>>(
              future: _data,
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

                final semua = snap.data!;
                final baris = _filter(semua);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${baris.length} dari ${semua.length} pengguna tidak aktif '
                      'selama $_batas hari atau lebih',
                      style: teks(size: 14, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pengguna yang belum punya data aktivitas dihitung '
                      'sejak tanggal daftar.',
                      style: teks(size: 11, color: warnaBorder),
                    ),
                    const SizedBox(height: 16),
                    if (baris.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Tidak ada pengguna yang tidak aktif '
                            'selama $_batas hari atau lebih.',
                            style: teks(size: 12),
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < baris.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: warnaBorder.withValues(alpha: 0.2),
                          ),
                        _BarisPengguna(baris: baris[i]),
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BarisPengguna extends StatelessWidget {
  final _Baris baris;
  const _BarisPengguna({required this.baris});

  @override
  Widget build(BuildContext context) {
    final u = baris.user;
    final inisial = u.name.isNotEmpty ? u.name[0].toUpperCase() : '?';
    final a = u.aktivitasTerakhir;

    final String keterangan;
    if (a == null) {
      keterangan = 'Tanggal tidak diketahui';
    } else if (u.pernahTercatat) {
      keterangan = 'Terakhir aktif ${_tgl(a)}';
    } else {
      keterangan = 'Sejak daftar ${_tgl(a)}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: warnaUtama.withValues(alpha: 0.08),
            child: Text(
              inisial,
              style: teks(size: 13, weight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  u.name.isEmpty ? '(tanpa nama)' : u.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks(size: 13, weight: FontWeight.w600),
                ),
                Text(
                  u.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks(size: 11, color: warnaBorder),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                baris.hari == null ? '-' : '${baris.hari} hari',
                style: teks(size: 13, weight: FontWeight.w600),
              ),
              Text(keterangan, style: teks(size: 10.5, color: warnaBorder)),
            ],
          ),
        ],
      ),
    );
  }
}
