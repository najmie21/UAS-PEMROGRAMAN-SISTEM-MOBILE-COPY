import 'package:intl/intl.dart';

class AppFormatters {
  static String rupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  static String tanggal(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  static const List<String> expenseCategories = [
    'Belanja Dapur',
    'Listrik & Air',
    'Kebutuhan Anak',
    'Arisan & Sosial',
    'Transportasi',
    'Lainnya',
  ];

  static const List<String> incomeCategories = [
    'Uang Bulanan',
    'Usaha Sampingan',
    'Bonus / THR',
    'Lainnya',
  ];
}