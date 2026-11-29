import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../core/constants.dart';

class StatusOnline {
  final String uid;
  final bool online;
  final DateTime? terakhirBerubah;

  const StatusOnline({
    required this.uid,
    required this.online,
    this.terakhirBerubah,
  });
}

class PresenceStatsService {
  final FirebaseDatabase _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: databaseUrl,
  );

  /// Seluruh status pengguna (status/{uid}), diperbarui real-time.
  Stream<List<StatusOnline>> watchStatus() {
    return _db.ref('status').onValue.map((event) {
      final hasil = <StatusOnline>[];
      final nilai = event.snapshot.value;
      if (nilai is Map) {
        nilai.forEach((key, value) {
          if (value is Map) {
            final ms = value['last_changed'];
            hasil.add(
              StatusOnline(
                uid: key.toString(),
                online: value['state'] == 'online',
                terakhirBerubah: ms is num
                    ? DateTime.fromMillisecondsSinceEpoch(ms.toInt())
                    : null,
              ),
            );
          }
        });
      }
      return hasil;
    });
  }
}
