import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../utils/app_theme.dart';
import 'widgets/custom_text.dart';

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
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.account_balance_wallet,
                    size: 40,
                    color: AppTheme.primary,
                  ),
                  SizedBox(width: 10),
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
      subtitleBuilder: (context, action) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: CustomText(
            action == AuthAction.signIn
                ? 'Selamat datang di Homely!'
                : 'Buat akun Homely untuk mulai mencatat.',
            fontSize: 13,
          ),
        );
      },
      footerBuilder: (context, action) {
        return const Padding(
          padding: EdgeInsets.only(top: 8),
          child: CustomText(
            'Catat keuangan lebih mudah bersama Homely.',
            fontSize: 11,
            color: Colors.grey,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}