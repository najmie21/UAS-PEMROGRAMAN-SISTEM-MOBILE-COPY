import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import 'custom_text.dart';

class SummaryCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const SummaryCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomText(
              'Sisa Saldo Homely',
              color: Colors.white70,
            ),
            const SizedBox(height: 6),
            CustomText(
              AppFormatters.rupiah(balance),
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _miniInfo('Pemasukan', income, Icons.arrow_downward),
                _miniInfo('Pengeluaran', expense, Icons.arrow_upward),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniInfo(String label, double value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              label,
              color: Colors.white70,
              fontSize: 12,
            ),
            CustomText(
              AppFormatters.rupiah(value),
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ],
    );
  }
}