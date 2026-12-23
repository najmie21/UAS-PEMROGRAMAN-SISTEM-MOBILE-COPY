// ============================================================================
// KONSEP DASAR — APA ITU AUTH & CONTROLLER?
//   - Auth (Authentication) = sistem pengecekan identitas pengguna (daftar, masuk, cek sesi, keluar akun).
//   - Controller = "otak pengatur alur" di GetX yang menjadi jembatan antara tampilan (View) dan Service.
//   - Jadi View tidak langsung bicara ke Firebase; View cukup memanggil AuthController, lalu Controller
//     yang mengatur loading (.obs), memanggil AuthService, menampilkan pesan error, dan memindahkan halaman.
//
// RINGKASAN FILE: lib/controllers/auth_controller.dart
// Peran: Mengatur logika autentikasi (cek sesi auto-login, login, daftar, Google Sign-In, dan logout).
// Terhubung dengan:
//   - auth_binding.dart (mendaftarkan controller ini secara permanent: true)
//   - auth_service.dart & notification_service.dart (eksekusi Auth & matikan pengingat saat logout)
//   - splash_view.dart, register_view.dart, settings_view.dart (memanggil aksi & membaca currentUser)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Ini pengatur alur akun: cek apakah user masih login saat Splash (auto-login),
//    menangani tombol masuk/daftar/Google lengkap dengan loading .obs & snackbar error,
//    serta saat logout otomatis mematikan alarm pengingat dan kembali ke Login."
//
// KAMUS SIMBOL DI FILE INI:
//   - 'isLoading = false.obs' : data pantauan GetX; saat jadi true, tombol otomatis berubah jadi loading
//   - 'try / on ... catch / finally' : coba jalankan; kalau error tangkap pesannya; finally selalu jalan di akhir (matikan loading)
//   - 'Get.offAllNamed(...)' : pindah halaman dan hapus semua halaman sebelumnya (biar tidak bisa di-Back)
// ============================================================================

// Ambil firebase_auth untuk tipe data User dan error FirebaseAuthException.
import 'package:firebase_auth/firebase_auth.dart';
// Ambil GetX untuk GetxController, variabel .obs, navigasi Get.offAllNamed, dan Get.snackbar.
import 'package:get/get.dart';
// Ambil google_sign_in untuk menangkap GoogleSignInException (misal saat user batal pilih akun Google).
import 'package:google_sign_in/google_sign_in.dart';
// Ambil daftar nama alamat rute (AppRoutes.home & AppRoutes.login).
import '../routes/app_routes.dart';
// Ambil AuthService yang langsung berkomunikasi ke Firebase Auth & Google Sign-In.
import '../services/auth_service.dart';
// Ambil NotificationService untuk membatalkan alarm pengingat saat user keluar akun.
import '../services/notification_service.dart';

// Class AuthController menyimpan state isLoading dan alur perpindahan halaman setelah autentikasi.
class AuthController extends GetxController {
  // Sambungan ke AuthService yang mengurus detail teknis Firebase Auth & Google Sign-In.
  final AuthService _authService = AuthService();

  // Penanda sedang proses login/daftar atau tidak (.obs = tombol di layar otomatis ikut berubah jadi loading).
  var isLoading = false.obs;
  // Getter currentUser: meneruskan data akun Firebase yang lagi aktif (nama, email, foto, kode UID); null jika belum login.
  User? get currentUser => _authService.currentUser;

  // Fungsi checkSession: dipanggil sekali dari SplashView.initState() saat aplikasi baru dibuka (fitur auto-login).
  // Menunggu 2 detik agar logo Splash terlihat, lalu otomatis mengarahkan ke Home jika masih login atau ke Login jika belum.
  void checkSession() async {
    // Jeda 2 detik menggunakan Future.delayed sebelum pindah halaman.
    await Future.delayed(const Duration(seconds: 2));
    // Cek apakah Firebase masih menyimpan sesi login user sebelumnya.
    if (_authService.currentUser != null) {
      // Sudah login -> langsung masuk Beranda & hapus Splash dari riwayat navigasi (tombol Back tidak kembali ke Splash).
      Get.offAllNamed(AppRoutes.home);
    } else {
      // Belum login -> arahkan ke halaman Login & hapus Splash dari riwayat.
      Get.offAllNamed(AppRoutes.login);
    }
  }

  // Fungsi login: dipanggil saat user masuk memakai email & kata sandi.
  // Menerima String email & password; jika berhasil langsung ke Home, jika gagal tampilkan snackbar error.
  Future<void> login(String email, String password) async {
    try {
      // Nyalakan loading supaya tombol terkunci & tidak bisa diklik 2 kali.
      isLoading.value = true;
      // Suruh AuthService memverifikasi email & password ke server Firebase (await = tunggu jawabannya).
      await _authService.login(email, password);
      // Kalau lolos tanpa error, hapus riwayat halaman lalu masuk ke Beranda.
      Get.offAllNamed(AppRoutes.home);
    } on FirebaseAuthException catch (e) {
      // Tangkap khusus error dari Firebase Auth (misal sandi salah / akun tidak ditemukan); '??' beri pesan cadangan jika e.message null.
      Get.snackbar('Gagal Masuk', e.message ?? 'Periksa email dan kata sandi Anda.');
    } finally {
      // Blok finally SELALU jalan (baik sukses maupun gagal) agar loading tidak nyangkut selamanya.
      isLoading.value = false;
    }
  }

  // Fungsi register: dipanggil dari RegisterView saat tombol Daftar ditekan dan seluruh validasi form lolos.
  // Menerima String name, email, password; membuat akun baru + menyimpan nama lengkap lalu langsung masuk ke Home.
  Future<void> register(String name, String email, String password) async {
    try {
      // Nyalakan loading.
      isLoading.value = true;
      // Suruh AuthService mendaftarkan akun di Firebase & mengisi displayName user.
      await _authService.register(name, email, password);
      // Jika berhasil, langsung buka Beranda & bersihkan halaman daftar dari tumpukan.
      Get.offAllNamed(AppRoutes.home);
    } on FirebaseAuthException catch (e) {
      // Tampilkan pesan error dari Firebase (misal email sudah terdaftar atau sandi terlalu lemah).
      Get.snackbar('Gagal Daftar', e.message ?? 'Terjadi kesalahan saat mendaftar.');
    } finally {
      // Matikan loading di akhir proses.
      isLoading.value = false;
    }
  }

  // Fungsi loginWithGoogle: dipanggil dari RegisterView saat user menekan tombol Daftar/Masuk dengan Google.
  // Membuka pemilih akun Google lalu memindahkan user ke Home jika login berhasil.
  Future<void> loginWithGoogle() async {
    try {
      // Nyalakan loading.
      isLoading.value = true;
      // Jalankan alur Google Sign-In di AuthService dan tampung hasil akunnya.
      final user = await _authService.loginWithGoogle();
      // Pastikan user benar-benar memilih akun (bukan null) sebelum pindah ke Beranda.
      if (user != null) {
        Get.offAllNamed(AppRoutes.home);
      }
    } on GoogleSignInException catch (e) {
      // Jika user hanya menekan Batal / menutup popup pemilih akun, jangan tampilkan snackbar error.
      if (e.code != GoogleSignInExceptionCode.canceled) {
        Get.snackbar('Gagal Masuk Google', e.description ?? 'Terjadi kesalahan Google Sign-In.');
      }
    } on FirebaseAuthException catch (e) {
      // Tangkap jika error muncul saat token Google ditukar ke Firebase Auth.
      Get.snackbar('Gagal Masuk Google', e.message ?? 'Gagal autentikasi dengan Google.');
    } catch (e) {
      // Tangkap error umum lainnya (umumnya terjadi kalau SHA-1 komputer belum terdaftar di Firebase Console).
      Get.snackbar('Gagal Masuk Google', 'Pastikan akun Google & SHA-1 Firebase sudah dikonfigurasi.');
    } finally {
      // Matikan loading.
      isLoading.value = false;
    }
  }

  // Fungsi logout: dipanggil dari SettingsView setelah user menekan "Keluar" di popup konfirmasi.
  // Mematikan alarm pengingat, keluar dari Google & Firebase, lalu mengembalikan user ke halaman Login.
  Future<void> logout() async {
    // 1. Batalkan jadwal alarm pengingat harian supaya HP tidak bunyi setelah user keluar akun.
    await NotificationService.cancelReminder();
    // 2. Hapus sesi Google (jika ada) & keluar dari Firebase Auth.
    await _authService.logout();
    // 3. Pindah ke halaman Login & otomatis hapus seluruh controller Home (transaksi, laporan, pengaturan) dari RAM.
    Get.offAllNamed(AppRoutes.login);
  }
}
