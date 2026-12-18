import 'package:flutter/material.dart';
import '../../models/transaction_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel tx;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TransactionCard({
    super.key,
    required this.tx,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == 'income';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: (isIncome ? AppTheme.income : AppTheme.expense).withOpacity(0.12),
          child: Icon(
            isIncome ? Icons.arrow_downward : Icons.shopping_basket,
            color: isIncome ? AppTheme.income : AppTheme.expense,
          ),
        ),
        title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${tx.category} • ${AppFormatters.tanggal(tx.date)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${isIncome ? '+' : '-'} ${AppFormatters.rupiah(tx.amount)}',
              style: TextStyle(
                color: isIncome ? AppTheme.income : AppTheme.expense,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}