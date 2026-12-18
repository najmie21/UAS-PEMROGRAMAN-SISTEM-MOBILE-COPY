import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../utils/app_theme.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  static const String _webClientId =
      '825469892788-ge8kmrdmmobsoc6mueq6qt3fe8mb9m9o.apps.googleusercontent.com';

  @override
  Widget build(BuildContext context) {
    return SignInScreen(
      providers: [
        EmailAuthProvider(),
        GoogleProvider(
          clientId: _webClientId,
          serverClientId: _webClientId,
        ),
      ],
      actions: [
        AuthStateChangeAction<SignedIn>((context, state) {
          Get.offAllNamed(AppRoutes.home);
        }),
        AuthStateChangeAction<UserCreated>((context, state) {
          Get.offAllNamed(AppRoutes.home);
        }),
      ],
      headerBuilder: (context, constraints, shrinkOffset) {
        return Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(
                Icons.account_balance_wallet,
                size: 64,
                color: AppTheme.primary,
              ),
              SizedBox(height: 8),
              Text(
                'Homely',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
        );
      },
      subtitleBuilder: (context, action) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: action == AuthAction.signIn
              ? const Text('Selamat datang di Homely, silakan masuk!')
              : const Text('Buat akun Homely untuk mulai mencatat keuangan.'),
        );
      },
      footerBuilder: (context, action) {
        return const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Text(
            'Catat keuangan rumah tangga lebih mudah bersama Homely.',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}