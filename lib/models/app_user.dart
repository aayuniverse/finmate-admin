import 'package:cloud_firestore/cloud_firestore.dart';

/// Dokumen users/{uid}. Hanya field yang dipakai dashboard admin.
class AppUser {
  final String id;
  final String name;
  final String email;
  final DateTime? createdAt; // field create_at
  final DateTime? lastActiveAt; // field last_active_at

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.createdAt,
    this.lastActiveAt,
  });

  /// Aktivitas terakhir. Bila belum pernah tercatat, pakai tanggal daftar.
  DateTime? get aktivitasTerakhir => lastActiveAt ?? createdAt;

  bool get pernahTercatat => lastActiveAt != null;

  /// Berapa hari sejak aktivitas terakhir (null bila tanggal tidak diketahui).
  int? hariTidakAktif([DateTime? sekarang]) {
    final a = aktivitasTerakhir;
    if (a == null) return null;
    return (sekarang ?? DateTime.now()).difference(a).inDays;
  }

  /// true bila sudah tidak aktif [batasHari] hari atau lebih.
  bool tidakAktif(int batasHari, [DateTime? sekarang]) {
    final hari = hariTidakAktif(sekarang);
    return hari == null || hari >= batasHari;
  }

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppUser(
      id: doc.id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      createdAt: (d['create_at'] as Timestamp?)?.toDate(),
      lastActiveAt: (d['last_active_at'] as Timestamp?)?.toDate(),
    );
  }
}
