import 'package:firebase_auth/firebase_auth.dart';

class NetworkFailure {
  final String message;
  final String? code;

  const NetworkFailure(this.message, {this.code});

  factory NetworkFailure.fromException(Object error) {
    if (error is FirebaseException) {
      return NetworkFailure(_mapFirestoreMessage(error.code), code: error.code);
    }
    if (error is FirebaseAuthException) {
      return NetworkFailure(_mapAuthMessage(error.code), code: error.code);
    }
    return NetworkFailure(error.toString());
  }

  static String _mapFirestoreMessage(String code) {
    switch (code) {
      case 'permission-denied':
        return 'Kamu tidak punya akses untuk melakukan aksi ini.';
      case 'unavailable':
        return 'Koneksi bermasalah. Periksa internet kamu dan coba lagi.';
      case 'not-found':
        return 'Data yang kamu cari tidak ditemukan.';
      default:
        return 'Terjadi kesalahan. Silakan coba lagi.';
    }
  }

  static String _mapAuthMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Akun dengan email ini tidak ditemukan.';
      case 'wrong-password':
        return 'Password yang kamu masukkan salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar.';
      case 'weak-password':
        return 'Password terlalu lemah, gunakan minimal 6 karakter.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'network-request-failed':
        return 'Koneksi bermasalah. Periksa internet kamu dan coba lagi.';
      default:
        return 'Gagal melakukan autentikasi. Silakan coba lagi.';
    }
  }

  @override
  String toString() => message;
}
