import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  var isLoading = false.obs;
  User? get currentUser => _authService.currentUser;

  void checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    if (_authService.currentUser != null) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      await _authService.login(email, password);
      Get.offAllNamed(AppRoutes.home);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Gagal Masuk', e.message ?? 'Periksa email dan kata sandi Anda.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      isLoading.value = true;
      await _authService.register(name, email, password);
      Get.offAllNamed(AppRoutes.home);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Gagal Daftar', e.message ?? 'Terjadi kesalahan saat mendaftar.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    try {
      isLoading.value = true;
      final user = await _authService.loginWithGoogle();
      if (user != null) {
        Get.offAllNamed(AppRoutes.home);
      }
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        Get.snackbar('Gagal Masuk Google', e.description ?? 'Terjadi kesalahan Google Sign-In.');
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Gagal Masuk Google', e.message ?? 'Gagal autentikasi dengan Google.');
    } catch (e) {
      Get.snackbar('Gagal Masuk Google', 'Pastikan akun Google & SHA-1 Firebase sudah dikonfigurasi.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await NotificationService.cancelReminder();
    await _authService.logout();
    Get.offAllNamed(AppRoutes.login);
  }
}