// ============================================================================
// KONSEP DASAR — APA ITU SPLASH SCREEN & AUTO-LOGIN?
//   - Splash Screen adalah layar pembuka sementara (~2 detik) saat aplikasi baru diklik di HP.
//   - Tugasnya bukan cuma menampilkan logo Homely, melainkan juga mengecek sesi Firebase Auth:
//     kalau user sudah pernah login sebelumnya, langsung masuk Beranda (auto-login) tanpa login ulang.
//
// RINGKASAN FILE: lib/views/splash_view.dart
// Peran: Halaman pembuka pertama aplikasi (initialRoute) yang menampilkan logo sambil mengecek sesi login.
// Terhubung dengan:
//   - main.dart & app_pages.dart (dijalankan pertama kali bersama AuthBinding)
//   - auth_controller.dart (memanggil checkSession() untuk memutuskan pindah ke Home atau Login)
//   - custom_text.dart (tampilan huruf DM Sans)
// ============================================================================

// Ambil alat tampilan Flutter (StatefulWidget, Scaffold, Center, Column, Icon, CircularProgressIndicator).
import 'package:flutter/material.dart';
// Ambil GetX untuk mengambil AuthController lewat Get.find().
import 'package:get/get.dart';
// Ambil AuthController yang memiliki fungsi checkSession().
import '../controllers/auth_controller.dart';
// Ambil widget teks DM Sans.
import 'widgets/custom_text.dart';

// Class SplashView memakai StatefulWidget agar bisa memanggil checkSession() otomatis sekali di initState().
class SplashView extends StatefulWidget {
  // Constructor konstan; super.key adalah identitas widget di Flutter.
  const SplashView({super.key});

  // Menghubungkan widget ini ke class State tempat lifecycle initState() berada.
  @override
  State<SplashView> createState() => _SplashViewState();
}

// State _SplashViewState yang memicu pengecekan sesi begitu layar splash pertama kali selesai digambar.
class _SplashViewState extends State<SplashView> {
  // Lifecycle initState: otomatis jalan sekali saat halaman Splash baru dibuat.
  @override
  void initState() {
    // Wajib memanggil initState() milik class induk terlebih dahulu.
    super.initState();
    // addPostFrameCallback menunda eksekusi sampai frame tampilan pertama selesai digambar di layar.
    // Tujuannya mencegah error navigasi ("setState/navigate called during build") saat pindah ke Home/Login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ambil AuthController permanen (yang baru dibuat oleh AuthBinding) lalu cek apakah sudah ada sesi login.
      Get.find<AuthController>().checkSession();
    });
  }

  // Method build: menggambar layar penuh hijau toska berisi logo dompet, nama Homely, slogan, & lingkaran loading putih.
  @override
  Widget build(BuildContext context) {
    // Scaffold tanpa AppBar agar layar pembuka tampil penuh (fullscreen) dan bersih.
    return Scaffold(
      // Warna latar hijau toska khas Homely (kode warna hex 0xFF2E7D6F).
      backgroundColor: const Color(0xFF2E7D6F),
      // Center menempatkan seluruh isi logo & teks tepat di tengah layar (vertikal & horizontal).
      body: Center(
        // Column menyusun ikon, nama, slogan, dan indikator loading dari atas ke bawah.
        child: Column(
          // Ratakan seluruh elemen di tengah sumbu vertikal.
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            // Logo utama aplikasi berupa ikon dompet putih berukuran besar (80 piksel).
            Icon(
              Icons.account_balance_wallet,
              size: 80,
              color: Colors.white,
            ),
            // Jarak vertikal 16 piksel antara ikon dan nama aplikasi.
            SizedBox(height: 16),
            // Nama aplikasi "Homely" besar, tebal, warna putih.
            CustomText(
              'Homely',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            // Jarak vertikal 8 piksel ke slogan.
            SizedBox(height: 8),
            // Slogan singkat aplikasi dengan warna putih agak lembut (white70 = 70% opacity).
            CustomText(
              'Atur keuangan rumah tangga lebih mudah',
              color: Colors.white70,
            ),
            // Jarak vertikal 32 piksel sebelum indikator loading.
            SizedBox(height: 32),
            // Lingkaran loading berputar warna putih menandakan aplikasi sedang mengecek sesi akun.
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
