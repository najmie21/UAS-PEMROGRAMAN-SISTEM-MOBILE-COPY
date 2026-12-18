import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppFormatters {
  static String rupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  static String rupiahRingkas(double amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}rb';
    }
    return amount.toInt().toString();
  }

  static String tanggal(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  static const List<String> expenseCategories = [
    'Belanja Dapur',
    'Listrik & Air',
    'Kebutuhan Anak',
    'Arisan dan Sosial',
    'Transportasi',
    'Lainnya',
  ];

  static const List<String> incomeCategories = [
    'Uang Bulanan',
    'Usaha Sampingan',
    'Bonus / THR',
    'Lainnya',
  ];

  static IconData categoryIcon(String category) {
    switch (category) {
      // Pengeluaran
      case 'Belanja Dapur':
        return Icons.shopping_basket;
      case 'Listrik & Air':
        return Icons.bolt;
      case 'Kebutuhan Anak':
        return Icons.child_care;
      case 'Arisan dan Sosial':
      case 'Arisan & Sosial':
        return Icons.groups;
      case 'Transportasi':
        return Icons.directions_car;
      // Pemasukan
      case 'Uang Bulanan':
        return Icons.account_balance_wallet;
      case 'Usaha Sampingan':
        return Icons.storefront;
      case 'Bonus / THR':
        return Icons.card_giftcard;
      // Umum
      case 'Lainnya':
      default:
        return Icons.category;
    }
  }

  static Color categoryColor(String category) {
    switch (category) {
      case 'Belanja Dapur':
        return Colors.orange;
      case 'Listrik & Air':
        return Colors.blue;
      case 'Kebutuhan Anak':
        return Colors.pink;
      case 'Arisan dan Sosial':
      case 'Arisan & Sosial':
        return Colors.purple;
      case 'Transportasi':
        return Colors.indigo;
      case 'Uang Bulanan':
        return Colors.teal;
      case 'Usaha Sampingan':
        return Colors.green;
      case 'Bonus / THR':
        return Colors.amber;
      case 'Lainnya':
      default:
        return Colors.blueGrey;
    }
  }
}