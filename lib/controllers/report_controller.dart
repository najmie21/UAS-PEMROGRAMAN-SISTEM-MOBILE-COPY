import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/csv_service.dart';
import 'transaction_controller.dart';

class ReportController extends GetxController {
  final TransactionController _txC = Get.find<TransactionController>();
  var selectedMonth = DateTime(DateTime.now().year, DateTime.now().month).obs;

  List<TransactionModel> get monthlyTransactions => _txC.transactions.where((t) {
        return t.date.year == selectedMonth.value.year &&
            t.date.month == selectedMonth.value.month;
      }).toList();

  Map<String, double> get expenseByCategory {
    final map = <String, double>{};
    for (final tx in monthlyTransactions.where((t) => t.type == 'expense')) {
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    return map;
  }

  Map<String, double> get incomeByCategory {
    final map = <String, double>{};
    for (final tx in monthlyTransactions.where((t) => t.type == 'income')) {
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    return map;
  }

  String get monthLabel =>
      DateFormat('MMMM yyyy', 'id_ID').format(selectedMonth.value);

  void changeMonth(int offset) {
    selectedMonth.value =
        DateTime(selectedMonth.value.year, selectedMonth.value.month + offset);
  }

  Future<void> exportCsv() async {
    if (monthlyTransactions.isEmpty) {
      Get.snackbar(
        'Data Kosong',
        'Tidak ada transaksi di bulan $monthLabel untuk diekspor.',
      );
      return;
    }
    await CsvService.exportAndShare(
      monthlyTransactions,
      monthLabel.replaceAll(' ', '_'),
    );
  }
}