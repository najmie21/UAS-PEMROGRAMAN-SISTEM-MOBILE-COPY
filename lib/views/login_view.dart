// ============================================================================
// KONSEP DASAR — APA ITU FIREBASE UI AUTH (SignInScreen)?
//   - Daripada membuat form login, lupa password, daftar akun, dan tombol Google berlogo resmi
//     dari nol, kita memakai SignInScreen siap pakai dari package resmi firebase_ui_auth.
//   - Begitu user berhasil masuk atau daftar, Firebase UI memicu AuthStateChangeAction lalu
//     kita arahkan ke HomeView memakai Get.offAllNamed(AppRoutes.home).
//
// RINGKASAN FILE: lib/views/login_view.dart
// Peran: Halaman masuk & daftar akun siap pakai (Email/Password + tombol Google resmi).
// Terhubung dengan:
//   - app_pages.dart & app_routes.dart (mengarahkan ke AppRoutes.home setelah login/daftar berhasil)
//   - google-services.json (memakai Web Client ID / client_type: 3 untuk GoogleProvider)
//   - app_theme.dart & custom_text.dart (tampilan header & teks Homely)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Halaman login memakai SignInScreen resmi dari firebase_ui_auth supaya sudah
//    langsung punya login Email/Sandi, daftar akun, lupa sandi, dan tombol Google
//    berlogo resmi. Begitu login/daftar berhasil, otomatis pindah ke Home."
// ============================================================================

// Ambil SignInScreen, EmailAuthProvider, AuthStateChangeAction, SignedIn, UserCreated dari Firebase UI Auth.
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
// Ambil GoogleProvider untuk menampilkan tombol resmi "Sign in with Google" lengkap dengan logo Google.
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
// Ambil alat tampilan Flutter (StatelessWidget, FittedBox, Row, Icon, Padding).
import 'package:flutter/material.dart';
// Ambil GetX untuk navigasi Get.offAllNamed(AppRoutes.home).
import 'package:get/get.dart';
// Ambil daftar konstanta nama alamat rute.
import '../routes/app_routes.dart';
// Ambil warna utama Homely.
import '../utils/app_theme.dart';
// Ambil widget teks DM Sans.
import 'widgets/custom_text.dart';

// Class LoginView menampilkan layar autentikasi Email/Sandi, Lupa Sandi, Daftar Akun, & Login Google sekaligus.
class LoginView extends StatelessWidget {
  // Constructor konstan; super.key adalah identitas widget bagi Flutter.
  const LoginView({super.key});

  // Web Client ID (client_type: 3) yang disalin dari android/app/google-services.json.
  // Wajib diisi agar tombol Google Sign-In di Android diizinkan Google mengeluarkan idToken ke Firebase.
  static const String _webClientId =
      '825469892788-ge8kmrdmmobsoc6mueq6qt3fe8mb9m9o.apps.googleusercontent.com';

  // Method build: mengembalikan SignInScreen bawaan Firebase UI dengan header, subtitle, dan footer khas Homely.
  @override
  Widget build(BuildContext context) {
    // SignInScreen otomatis membuat UI form lengkap (Login, Daftar, Lupa Sandi, validasi, & indikator loading).
    return SignInScreen(
      // Daftar metode login yang diaktifkan pada halaman ini.
      providers: [
        // Mengaktifkan form masuk & daftar memakai Email dan Password biasa.
        EmailAuthProvider(),
        // Mengaktifkan tombol resmi "Sign in with Google" lengkap dengan logo warna Google.
        GoogleProvider(
          // clientId dipakai untuk platform Web/iOS.
          clientId: _webClientId,
          // serverClientId wajib di Android agar Firebase Auth bisa memverifikasi token login Google.
          serverClientId: _webClientId,
        ),
      ],
      // Daftar "pendengar" perubahan status autentikasi setelah user menekan tombol Masuk/Daftar/Google.
      actions: [
        // Terpicu otomatis begitu user berhasil login (via Email maupun Google).
        AuthStateChangeAction<SignedIn>((context, state) {
          // Get.offAllNamed menghapus semua riwayat layar sebelumnya (Login/Splash) lalu membuka Home,
          // sehingga saat user tekan tombol Back di HP tidak kembali ke halaman Login.
          Get.offAllNamed(AppRoutes.home);
        }),
        // Terpicu otomatis begitu user baru selesai membuat akun baru di tab Daftar SignInScreen.
        AuthStateChangeAction<UserCreated>((context, state) {
          // Sama: bersihkan tumpukan layar & langsung masuk ke Beranda (Home).
          Get.offAllNamed(AppRoutes.home);
        }),
      ],
      // headerBuilder menggambar logo & nama aplikasi di bagian atas form login (di atas kolom email).
      headerBuilder: (context, constraints, shrinkOffset) {
        // Center meletakkan logo tepat di tengah mendatar.
        return Center(
          // FittedBox otomatis mengecilkan logo+teks jika ruang layar sedang sempit (misal saat keyboard muncul).
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              // Beri ruang pinggir kiri/kanan 16 & atas/bawah 8 piksel.
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              // Row menyusun ikon dompet di kiri dan tulisan "Homely" di kanan secara sejajar.
              child: Row(
                // MainAxisSize.min membuat Row hanya selebar isi logo+teks (tidak memaksa memenuhi lebar layar).
                mainAxisSize: MainAxisSize.min,
                children: const [
                  // Ikon dompet sebagai identitas visual aplikasi keuangan Homely.
                  Icon(
                    Icons.account_balance_wallet,
                    size: 40,
                    color: AppTheme.primary,
                  ),
                  // Jarak horizontal 10 piksel antara ikon dan tulisan.
                  SizedBox(width: 10),
                  // Nama aplikasi Homely besar dan tebal dengan warna hijau tema.
                  CustomText(
                    'Homely',
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
      // subtitleBuilder menggambar kalimat sambutan tepat di bawah tulisan "Sign in" / "Register".
      subtitleBuilder: (context, action) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          // Teks otomatis berubah sesuai posisi tab user saat itu (AuthAction.signIn vs register).
          child: CustomText(
            action == AuthAction.signIn
                ? 'Selamat datang di Homely!'
                : 'Buat akun Homely untuk mulai mencatat.',
            fontSize: 13,
          ),
        );
      },
      // footerBuilder menggambar teks catatan kecil di bagian paling bawah layar login.
      footerBuilder: (context, action) {
        return const Padding(
          padding: EdgeInsets.only(top: 8),
          child: CustomText(
            'Catat keuangan lebih mudah bersama Homely.',
            fontSize: 11,
            color: Colors.grey,
            textAlign: TextAlign.center,
            // Batasi maksimal 2 baris dan potong dengan "..." jika terlalu panjang di layar sangat kecil.
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
