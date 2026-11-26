import 'package:cloud_firestore/cloud_firestore.dart';

class UserStatsService {
  final _users = FirebaseFirestore.instance.collection('users');

  /// Total pengguna terdaftar = jumlah dokumen di koleksi users.
  Future<int> totalUsers() async {
    final snap = await _users.count().get();
    return snap.count ?? 0;
  }

  /// Tanggal daftar (field create_at) semua pengguna sejak [mulai].
  /// Dokumen yang tidak punya create_at tidak ikut terhitung.
  Future<List<DateTime>> tanggalDaftarSejak(DateTime mulai) async {
    final snap = await _users
        .where('create_at', isGreaterThanOrEqualTo: Timestamp.fromDate(mulai))
        .get();

    final hasil = <DateTime>[];
    for (final doc in snap.docs) {
      final nilai = doc.data()['create_at'];
      if (nilai is Timestamp) hasil.add(nilai.toDate());
    }
    return hasil;
  }
}
