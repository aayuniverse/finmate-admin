import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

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

const _pilihanHari = [7, 14, 30, 90];

class GrowthPage extends StatefulWidget {
  const GrowthPage({super.key});

  @override
  State<GrowthPage> createState() => _GrowthPageState();
}

class _GrowthPageState extends State<GrowthPage> {
  final _stats = UserStatsService();
  int _hari = 30;
  late Future<List<DateTime>> _data = _muat();

  /// Tanggal awal periode (pukul 00:00), termasuk hari ini.
  DateTime get _mulai {
    final sekarang = DateTime.now();
    return DateTime(sekarang.year, sekarang.month, sekarang.day - (_hari - 1));
  }

  Future<List<DateTime>> _muat() => _stats.tanggalDaftarSejak(_mulai);

  void _ganti(int hari) {
    if (hari == _hari) return;
    setState(() {
      _hari = hari;
      _data = _muat();
    });
  }

  List<int> _hitungPerHari(List<DateTime> tanggal) {
    final mulai = _mulai;
    final hasil = List<int>.filled(_hari, 0);
    for (final t in tanggal) {
      final d = DateTime(t.year, t.month, t.day);
      final i = d.difference(mulai).inDays;
      if (i >= 0 && i < _hari) hasil[i]++;
    }
    return hasil;
  }

  String _periode() {
    final a = _mulai;
    final b = DateTime(a.year, a.month, a.day + _hari - 1);
    return '${a.day} ${_bulan[a.month - 1]} ${a.year} - '
        '${b.day} ${_bulan[b.month - 1]} ${b.year}';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final h in _pilihanHari)
                ChoiceChip(
                  label: Text(
                    '$h hari',
                    style: teks(
                      size: 12,
                      weight: FontWeight.w500,
                      color: h == _hari ? Colors.white : warnaUtama,
                    ),
                  ),
                  selected: h == _hari,
                  showCheckmark: false,
                  selectedColor: warnaUtama,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: warnaBorder.withValues(alpha: 0.4)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onSelected: (_) => _ganti(h),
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
            child: FutureBuilder<List<DateTime>>(
              future: _data,
              builder: (context, snap) {
                final Widget isi;
                if (snap.hasError) {
                  isi = Text(
                    'Gagal memuat: ${snap.error}',
                    style: teks(size: 12, color: Colors.red.shade700),
                  );
                } else if (!snap.hasData) {
                  isi = const SizedBox(
                    height: 320,
                    child: Center(
                      child: CircularProgressIndicator(color: warnaUtama),
                    ),
                  );
                } else {
                  final counts = _hitungPerHari(snap.data!);
                  final total = counts.fold<int>(0, (a, b) => a + b);
                  final rata = (total / _hari)
                      .toStringAsFixed(1)
                      .replaceAll('.', ',');
                  isi = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$total pengguna baru  |  rata-rata $rata per hari',
                        style: teks(size: 12, weight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(height: 320, child: _grafik(counts)),
                      if (total == 0) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada pendaftaran pada periode ini.',
                          style: teks(size: 11, color: warnaBorder),
                        ),
                      ],
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengguna baru per hari',
                      style: teks(size: 14, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Periode: ${_periode()}',
                      style: teks(size: 11, color: warnaBorder),
                    ),
                    const SizedBox(height: 16),
                    isi,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _grafik(List<int> counts) {
    final puncak = counts.fold<int>(0, (a, b) => a > b ? a : b);
    final maxY = (puncak < 4 ? 4 : puncak + 1).toDouble();
    final interval = maxY <= 8 ? 1.0 : (maxY / 4).ceilToDouble();
    final langkahLabel = _hari <= 7
        ? 1
        : _hari <= 14
        ? 2
        : _hari <= 30
        ? 5
        : 15;
    final lebarBatang = _hari <= 7
        ? 22.0
        : _hari <= 14
        ? 16.0
        : _hari <= 30
        ? 10.0
        : 4.0;
    final mulai = _mulai;

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (_) => FlLine(
            color: warnaBorder.withValues(alpha: 0.15),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: interval,
              getTitlesWidget: (v, meta) => Text(
                v.toInt().toString(),
                style: teks(size: 10, color: warnaBorder),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: langkahLabel.toDouble(),
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (i < 0 || i >= _hari) return const SizedBox.shrink();
                if ((_hari - 1 - i) % langkahLabel != 0) {
                  return const SizedBox.shrink();
                }
                final d = DateTime(mulai.year, mulai.month, mulai.day + i);
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${d.day}/${d.month}',
                    style: teks(size: 10, color: warnaBorder),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final d = DateTime(mulai.year, mulai.month, mulai.day + group.x);
              return BarTooltipItem(
                '${d.day} ${_bulan[d.month - 1]}\n${rod.toY.toInt()} pengguna',
                teks(size: 11, color: Colors.white),
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < counts.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: counts[i].toDouble(),
                  color: warnaUtama,
                  width: lebarBatang,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
