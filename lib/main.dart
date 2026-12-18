import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'services/notification_service.dart';
import 'utils/app_theme.dart'; // opsional, jika ingin pakai tema DompetBunda

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting('id_ID', null); // Format tanggal Indonesia
  await NotificationService.init(); // <-- Pindahkan ke sini
  runApp(const DompetBundaApp());
}

class DompetBundaApp extends StatelessWidget {
  const DompetBundaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'DompetBunda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // opsional
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}