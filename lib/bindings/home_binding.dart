import 'package:get/get.dart';
import '../controllers/report_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/transaction_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TransactionController>(() => TransactionController());
    Get.lazyPut<ReportController>(() => ReportController());
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}