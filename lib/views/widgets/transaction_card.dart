import 'package:flutter/material.dart';
import '../../models/transaction_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import 'custom_text.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel tx;
  final VoidCallback onTap;

  const TransactionCard({
    super.key,
    required this.tx,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == 'income';
    final catColor = AppFormatters.categoryColor(tx.category);
    final amountText =
        AppFormatters.rupiah(tx.amount).replaceAll(RegExp(r'\s+'), '');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6ECEA)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppFormatters.categoryIcon(tx.category),
                    color: catColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        tx.title,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      CustomText(
                        '${tx.category} • ${AppFormatters.tanggal(tx.date)}',
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                CustomText(
                  '${isIncome ? '+' : '-'}$amountText',
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: isIncome ? AppTheme.income : AppTheme.expense,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}