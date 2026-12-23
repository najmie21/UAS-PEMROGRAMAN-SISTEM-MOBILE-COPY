// ============================================================================
// KONSEP DASAR — APA ITU SERVICE & AUTH?
//   - Service itu "tukang lapangan" yang langsung bicara ke sistem luar (server, database, atau fitur HP).
//   - Auth (Authentication) adalah sistem pengecekan identitas akun: daftar, login email, login Google,
//     dan logout. AuthService dipisah agar AuthController tidak perlu tahu detail teknis token/OAuth.
//
// RINGKASAN FILE: lib/services/auth_service.dart
// Peran: Menghubungkan aplikasi langsung ke Firebase Authentication dan Google Sign-In (v7).
// Terhubung dengan:
//   - auth_controller.dart (memanggil login, register, loginWithGoogle, logout)
//   - google-services.json (memakai Web Client ID / serverClientId dari client_type: 3)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "File ini mengurus komunikasi langsung ke Firebase Auth & Google Sign-In:
//    login email, daftar akun + simpan nama, masuk pakai akun Google, dan logout."
//
// KAMUS SIMBOL DI FILE INI:
//   - 'User?' : tanda tanya (?) artinya boleh kosong/null (kalau user belum login)
//   - 'cred.user?.' : tanda '?.' artinya jalankan kalau user tidak null saja biar nggak crash
//   - 'async' + 'await' : proses butuh waktu tunggu ke internet, tunggu sampai beres dulu
// ============================================================================

// Ambil FirebaseAuth untuk login/daftar/logout dan mengambil data akun (User) yang sedang aktif.
import 'package:firebase_auth/firebase_auth.dart';
// Ambil kIsWeb untuk membedakan apakah aplikasi sedang dibuka di browser Web atau HP (Android/iOS).
import 'package:flutter/foundation.dart' show kIsWeb;
// Ambil google_sign_in v7 untuk proses masuk memakai akun Google di HP Android.
import 'package:google_sign_in/google_sign_in.dart';

// Class AuthService membungkus seluruh urusan teknis autentikasi agar AuthController tetap bersih.
class AuthService {
  // Sambungan utama ke layanan Firebase Authentication.
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Penanda static supaya GoogleSignIn.instance.initialize() hanya dipanggil 1 kali saja selama aplikasi hidup.
  static bool _isGoogleInitialized = false;

  // Getter currentUser: mengembalikan akun Firebase yang sedang aktif saat ini (null jika belum login).
  User? get currentUser => _auth.currentUser;

  // Fungsi _ensureGoogleInitialized: wajib dipanggil sebelum memakai GoogleSignIn di Android/iOS (aturan package v7).
  Future<void> _ensureGoogleInitialized() async {
    // Hanya jalankan inisialisasi kalau memang belum pernah dijalankan.
    if (!_isGoogleInitialized) {
      // serverClientId adalah Web Client ID (client_type: 3) dari google-services.json.
      // Wajib diisi agar Google mau mengembalikan idToken yang bisa diverifikasi Firebase Auth.
      await GoogleSignIn.instance.initialize(
        serverClientId:
            '825469892788-ge8kmrdmmobsoc6mueq6qt3fe8mb9m9o.apps.googleusercontent.com',
      );
      // Tandai sudah siap agar pemanggilan berikutnya tidak mengulang inisialisasi.
      _isGoogleInitialized = true;
    }
  }

  // Fungsi login: masuk memakai email & password biasa lewat Firebase Auth.
  // .trim() membuang spasi tak sengaja di awal/akhir email; mengembalikan User? jika berhasil.
  Future<User?> login(String email, String password) async {
    // Kirim email & password ke server Firebase lalu tunggu hasilnya (UserCredential).
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    // Kembalikan objek akun user yang berhasil masuk.
    return cred.user;
  }

  // Fungsi register: mendaftarkan akun baru di Firebase sekaligus menyimpan nama lengkapnya ke profil.
  Future<User?> register(String name, String email, String password) async {
    // 1. Buat akun baru di Firebase Auth (email & password).
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    // 2. Simpan nama lengkap user ke field 'displayName' profil Firebase ('?.' = cegah error jika user null).
    await cred.user?.updateDisplayName(name.trim());
    // 3. Muat ulang profil dari server supaya displayName barunya langsung terbaca di halaman Profil tanpa restart app.
    await cred.user?.reload();
    // Kembalikan data akun terbaru setelah di-reload.
    return _auth.currentUser;
  }

  // Fungsi loginWithGoogle: menangani login memakai akun Google (berbeda alur antara Web dan HP Android/iOS).
  Future<User?> loginWithGoogle() async {
    // Jika dijalankan di browser Web, cukup pakai jendela popup OAuth bawaan Firebase Auth.
    if (kIsWeb) {
      final cred = await _auth.signInWithPopup(GoogleAuthProvider());
      return cred.user;
    }

    // 1. Di HP Android/iOS: pastikan SDK GoogleSignIn sudah diinisialisasi.
    await _ensureGoogleInitialized();
    // 2. Buka popup pemilih akun Google di HP dan tunggu user memilih akunnya.
    final GoogleSignInAccount googleUser =
        await GoogleSignIn.instance.authenticate();

    // 3a. Ambil idToken (tiket bukti identitas akun Google).
    final String? idToken = googleUser.authentication.idToken;
    // 3b. Minta izin akses dasar ('email' dan 'profile') untuk mendapatkan accessToken.
    final GoogleSignInClientAuthorization? authz = await googleUser
        .authorizationClient
        .authorizationForScopes(['email', 'profile']);

    // 4. Ubah token Google (idToken + accessToken) menjadi OAuthCredential yang dipahami oleh Firebase Auth.
    final OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: authz?.accessToken,
    );

    // 5. Login ke Firebase Auth memakai credential Google tersebut supaya user mendapat UID Firebase & sesi permanen.
    final cred = await _auth.signInWithCredential(credential);
    // Kembalikan data akun Firebase hasil login Google.
    return cred.user;
  }

  // Fungsi logout: keluar dari sesi Google (jika ada) sekaligus keluar dari sesi Firebase Auth.
  Future<void> logout() async {
    // Dibungkus try-catch agar tidak error kalau user sebelumnya login pakai email biasa (bukan Google).
    try {
      // Pada platform HP, bersihkan juga cache pilihan akun Google agar saat login ulang bisa pilih akun lain.
      if (!kIsWeb) {
        await _ensureGoogleInitialized();
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    // Hapus sesi login Firebase Auth agar aplikasi mengembalikan user ke layar Login.
    await _auth.signOut();
  }
}
