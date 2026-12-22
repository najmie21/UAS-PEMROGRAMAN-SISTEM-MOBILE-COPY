import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/transaction_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import 'widgets/custom_text.dart';
import 'widgets/state_widgets.dart';
import 'widgets/transaction_card.dart';

class TransactionHistoryView extends StatefulWidget {
  const TransactionHistoryView({super.key});

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  final _txC = Get.find<TransactionController>();
  String _type = 'all';
  bool _byMonth = false;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  final _boxDeco = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: const Color(0xFFE6ECEA)),
  );

  String _rp(double v) => AppFormatters.rupiah(v).replaceAll(RegExp(r'\s+'), '');

  void _changeMonth(int delta) => setState(() {
    final now = DateTime.now();
    _month = _byMonth
        ? DateTime(_month.year, _month.month + delta)
        : DateTime(now.year, now.month);
    _byMonth = true;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText('Riwayat Transaksi', fontSize: 20, fontWeight: FontWeight.w600),
      ),
      body: Obx(() {
        if (_txC.isLoading.value && _txC.transactions.isEmpty) {
          return const LoadingStateWidget(message: 'Memuat riwayat...');
        }
        if (_txC.errorMessage.isNotEmpty && _txC.transactions.isEmpty) {
          return ErrorStateWidget(message: _txC.errorMessage.value, onRetry: _txC.loadTransactions);
        }

        final list = _txC.transactions.where((tx) {
          if (_type != 'all' && tx.type != _type) return false;
          if (_byMonth && (tx.date.year != _month.year || tx.date.month != _month.month)) return false;
          return true;
        }).toList();

        final income = list.where((t) => t.type == 'income').fold(0.0, (s, t) => s + t.amount);
        final expense = list.where((t) => t.type == 'expense').fold(0.0, (s, t) => s + t.amount);
        final monthLabel = _byMonth ? DateFormat('MMMM yyyy', 'id_ID').format(_month) : 'Semua Bulan';

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: _boxDeco,
                    child: Row(
                      children: [
                        IconButton(onPressed: () => _changeMonth(-1), icon: const Icon(Icons.chevron_left)),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _byMonth = !_byMonth),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: CustomText(monthLabel, fontWeight: FontWeight.w600, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ),
                        if (_byMonth)
                          IconButton(onPressed: () => setState(() => _byMonth = false), icon: const Icon(Icons.close, size: 18, color: Colors.grey)),
                        IconButton(onPressed: () => _changeMonth(1), icon: const Icon(Icons.chevron_right)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _chip('all', 'Semua', AppTheme.primary),
                        const SizedBox(width: 8),
                        _chip('expense', 'Pengeluaran', AppTheme.expense),
                        const SizedBox(width: 8),
                        _chip('income', 'Pemasukan', AppTheme.income),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (list.isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: _boxDeco,
                child: _type == 'all'
                    ? Row(
                        children: [
                          _stat('Pemasukan', '+${_rp(income)}', AppTheme.income),
                          Container(width: 1, height: 28, margin: const EdgeInsets.symmetric(horizontal: 12), color: const Color(0xFFE6ECEA)),
                          _stat('Pengeluaran', '-${_rp(expense)}', AppTheme.expense),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText('${list.length} transaksi', fontSize: 12.5, color: Colors.grey.shade700),
                          CustomText(
                            _type == 'income' ? '+${_rp(income)}' : '-${_rp(expense)}',
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: _type == 'income' ? AppTheme.income : AppTheme.expense,
                          ),
                        ],
                      ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _txC.loadTransactions,
                child: list.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 76, 16, 16),
                        children: [
                          EmptyStateWidget(
                            message: _txC.transactions.isEmpty
                                ? 'Belum ada catatan transaksi.\nMulai catat dari tab Beranda.'
                                : 'Tidak ada transaksi untuk filter ini.',
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: list.length,
                        itemBuilder: (_, i) => TransactionCard(
                          tx: list[i],
                          onTap: () => Get.toNamed(AppRoutes.transactionForm, arguments: list[i]),
                        ),
                      ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _chip(String val, String label, Color color) {
    final active = _type == val;
    return ChoiceChip(
      label: CustomText(label, fontSize: 12.5, fontWeight: FontWeight.w600, color: active ? Colors.white : Colors.grey.shade700),
      selected: active,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      selectedColor: color,
      backgroundColor: Colors.white,
      side: BorderSide(color: active ? color : const Color(0xFFD6DFDC)),
      shape: const StadiumBorder(),
      onSelected: (_) => setState(() => _type = val),
    );
  }

  Widget _stat(String label, String value, Color color) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(label, fontSize: 11, color: Colors.grey.shade600),
        CustomText(value, fontSize: 13.5, fontWeight: FontWeight.bold, color: color, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}