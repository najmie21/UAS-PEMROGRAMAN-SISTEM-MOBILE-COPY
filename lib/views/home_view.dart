import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/transaction_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_theme.dart';
import 'report_view.dart';
import 'settings_view.dart';
import 'widgets/custom_text.dart';
import 'widgets/income_expense_bar_chart.dart';
import 'widgets/state_widgets.dart';
import 'widgets/summary_card.dart';
import 'widgets/transaction_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildBerandaTab(),
          const ReportView(),
          const SettingsView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppTheme.primary,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline),
            activeIcon: Icon(Icons.pie_chart),
            label: 'Laporan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildBerandaTab() {
    final controller = Get.find<TransactionController>();

    return Scaffold(
      appBar: AppBar(
        title: const CustomText(
          'Homely',
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.transactions.isEmpty) {
          return const LoadingStateWidget(message: 'Mengambil catatan Homely...');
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
              const SizedBox(height: 16),
              IncomeExpenseBarChart(
                income: controller.totalIncome,
                expense: controller.totalExpense,
              ),
              const SizedBox(height: 20),
              const CustomText(
                'Riwayat Transaksi',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 10),
              if (controller.transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: EmptyStateWidget(
                    message:
                        'Belum ada catatan.\nTekan tombol + untuk mulai mencatat.',
                  ),
                )
              else
                ...controller.transactions.map(
                  (tx) => TransactionCard(
                    tx: tx,
                    onTap: () =>
                        Get.toNamed(AppRoutes.transactionForm, arguments: tx),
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
              const SizedBox(height: 72),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.transactionForm),
        icon: const Icon(Icons.add),
        label: const CustomText(
          'Catat',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}