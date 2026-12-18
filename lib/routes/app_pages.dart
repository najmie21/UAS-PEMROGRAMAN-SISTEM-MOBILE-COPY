import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../bindings/auth_binding.dart';
import '../controllers/auth_controller.dart';
import '../views/login_view.dart';
import '../views/register_view.dart';
import '../views/splash_view.dart';
import 'app_routes.dart';
import '../bindings/home_binding.dart';
import '../bindings/report_binding.dart';
import '../bindings/settings_binding.dart';
import '../views/home_view.dart';
import '../views/report_view.dart';
import '../views/settings_view.dart';
import '../views/transaction_form_view.dart';

class AppPages {
 static final pages = [
  GetPage(name: AppRoutes.splash, page: () => const SplashView(), binding: AuthBinding()),
  GetPage(name: AppRoutes.login, page: () => const LoginView()),
  GetPage(name: AppRoutes.register, page: () => RegisterView()),
  GetPage(name: AppRoutes.home, page: () => const HomeView(), binding: HomeBinding()),
  GetPage(name: AppRoutes.transactionForm, page: () => const TransactionFormView()),
  GetPage(name: AppRoutes.report, page: () => const ReportView(), binding: ReportBinding()),
  GetPage(name: AppRoutes.settings, page: () => const SettingsView(), binding: SettingsBinding()),
];
}