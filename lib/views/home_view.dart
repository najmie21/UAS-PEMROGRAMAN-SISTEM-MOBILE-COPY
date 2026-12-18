import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/transaction_controller.dart';
import '../routes/app_routes.dart';
import 'widgets/state_widgets.dart';
import 'widgets/summary_card.dart';
import 'widgets/transaction_card.dart';

class HomeView extends GetView<TransactionController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DompetBunda'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart),
            tooltip: 'Laporan & Grafik',
            onPressed: () => Get.toNamed(AppRoutes.report),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.transactions.isEmpty) {
          return const LoadingStateWidget(message: 'Mengambil catatan Bunda...');
        }
        if (controller.errorMessage.isNotEmpty && controller.transactions.isEmpty) {
          return ErrorStateWidget(
            message: controller.errorMessage.value,
            onRetry: controller.loadTransactions,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadTransactions,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SummaryCard(
                balance: controller.balance,
                income: controller.totalIncome,
                expense: controller.totalExpense,
              ),
              const SizedBox(height: 20),
              const Text(
                'Riwayat Transaksi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (controller.transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: EmptyStateWidget(
                    message: 'Belum ada catatan.\nTekan tombol + untuk mulai mencatat.',
                  ),
                )
              else
                ...controller.transactions.map(
                  (tx) => TransactionCard(
                    tx: tx,
                    onTap: () => Get.toNamed(AppRoutes.transactionForm, arguments: tx),
                    onDelete: () => Get.defaultDialog(
                      title: 'Hapus Catatan?',
                      middleText: 'Yakin ingin menghapus "${tx.title}"?',
                      textConfirm: 'Hapus',
                      textCancel: 'Batal',
                      onConfirm: () {
                        Get.back();
                        controller.deleteTransaction(tx.id);
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.transactionForm),
        icon: const Icon(Icons.add),
        label: const Text('Catat'),
      ),
    );
  }
}