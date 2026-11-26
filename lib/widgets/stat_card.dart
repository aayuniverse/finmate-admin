import 'package:flutter/material.dart';

import '../theme.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String nilai;
  final IconData ikon;
  final String? keterangan;

  const StatCard({
    super.key,
    required this.label,
    required this.nilai,
    required this.ikon,
    this.keterangan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warnaBorder.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: warnaUtama.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(ikon, size: 22, color: warnaUtama),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: teks(size: 12, weight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text(nilai, style: teks(size: 28, weight: FontWeight.w700)),
                if (keterangan != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    keterangan!,
                    style: teks(size: 10.5, color: warnaBorder),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
