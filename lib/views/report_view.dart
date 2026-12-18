import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/report_controller.dart';
import '../utils/formatters.dart';
import 'widgets/state_widgets.dart';

class ReportView extends GetView<ReportController> {
  const ReportView({super.key});

  static const _colors = [
    Colors.teal, Colors.orange, Colors.pink, Colors.blue, Colors.purple, Colors.amber
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Bulanan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Ekspor CSV',
            onPressed: controller.exportCsv,
          ),
        ],
      ),
      body: Obx(() {
        final data = controller.expenseByCategory;
        final entries = data.entries.toList();

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(onPressed: () => controller.changeMonth(-1), icon: const Icon(Icons.chevron_left)),
                Text(controller.monthLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => controller.changeMonth(1), icon: const Icon(Icons.chevron_right)),
              ],
            ),
            if (entries.isEmpty)
              const Expanded(child: EmptyStateWidget(message: 'Belum ada pengeluaran di bulan ini.'))
            else ...[
              SizedBox(
                height: 220,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: List.generate(entries.length, (i) {
                      return PieChartSectionData(
                        value: entries[i].value,
                        title: entries[i].key.split(' ').first,
                        color: _colors[i % _colors.length],
                        radius: 65,
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      );
                    }),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  itemBuilder: (_, i) => ListTile(
                    leading: CircleAvatar(backgroundColor: _colors[i % _colors.length], radius: 8),
                    title: Text(entries[i].key),
                    trailing: Text(
                      AppFormatters.rupiah(entries[i].value),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}