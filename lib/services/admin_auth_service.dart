import 'package:firebase_auth/firebase_auth.dart';

/// Error dengan pesan yang siap ditampilkan ke pengguna.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class AdminAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// true hanya jika sedang login DAN akunnya punya claim admin.
  Stream<bool> get isAdminStream =>
      _auth.authStateChanges().asyncMap(_cekAdmin);

  Future<bool> _cekAdmin(User? user) async {
    if (user == null) return false;
    final token = await user.getIdTokenResult(true); // ambil claim terbaru
    return token.claims?['admin'] == true;
  }

  Future<void> login({required String email, required String password}) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const AppException('Email dan password harus diisi');
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final admin = await _cekAdmin(cred.user);
      if (!admin) {
        await _auth.signOut();
        throw const AppException('Akun ini tidak memiliki akses admin.');
      }
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  Future<void> logout() => _auth.signOut();

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Terjadi kesalahan (${e.code}).';
    }
  }
}
