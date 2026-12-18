import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction_model.dart';
import '../utils/formatters.dart';

class CsvService {
  static Future<void> exportAndShare(List<TransactionModel> list, String monthLabel) async {
    final rows = <List<dynamic>>[
      ['Tanggal', 'Judul', 'Tipe', 'Kategori', 'Nominal', 'Catatan'],
      ...list.map((t) => [
            AppFormatters.tanggal(t.date),
            t.title,
            t.type == 'income' ? 'Pemasukan' : 'Pengeluaran',
            t.category,
            t.amount.toInt(),
            t.note,
          ]),
    ];

    final csvData = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Laporan_DompetBunda_$monthLabel.csv');
    await file.writeAsString(csvData);

    await SharePlus.instance.share(
    ShareParams(
    files: [XFile(file.path)],
    text: 'Laporan Keuangan DompetBunda ($monthLabel)',
  ),
);
  }
}