import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/report_controller.dart';
import '../utils/formatters.dart';
import 'widgets/custom_text.dart';
import 'widgets/state_widgets.dart';

class ReportView extends GetView<ReportController> {
  const ReportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(
          'Laporan Bulanan',
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Ekspor CSV',
            onPressed: controller.exportCsv,
          ),
        ],
      ),
      body: Obx(() {
        final expenseEntries = controller.expenseByCategory.entries.toList();
        final incomeEntries = controller.incomeByCategory.entries.toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => controller.changeMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: CustomText(
                    controller.monthLabel,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => controller.changeMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildPieSection(
              title: 'Pengeluaran per Kategori',
              emptyMessage: 'Belum ada pengeluaran di bulan ini.',
              entries: expenseEntries,
            ),
            const SizedBox(height: 16),
            _buildPieSection(
              title: 'Pemasukan per Kategori',
              emptyMessage: 'Belum ada pemasukan di bulan ini.',
              entries: incomeEntries,
            ),
          ],
        );
      }),
    );
  }

  Widget _buildPieSection({
    required String title,
    required String emptyMessage,
    required List<MapEntry<String, double>> entries,
  }) {
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  CustomText(
                    title,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  if (total > 0)
                    CustomText(
                      AppFormatters.rupiah(total),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: EmptyStateWidget(message: emptyMessage),
              )
            else ...[
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 36,
                    sections: entries.map((entry) {
                      final percent = total > 0
                          ? (entry.value / total * 100).toStringAsFixed(0)
                          : '0';
                      return PieChartSectionData(
                        value: entry.value,
                        title: '$percent%',
                        color: AppFormatters.categoryColor(entry.key),
                        radius: 60,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...entries.map((entry) {
                final color = AppFormatters.categoryColor(entry.key);
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(
                      AppFormatters.categoryIcon(entry.key),
                      size: 18,
                      color: color,
                    ),
                  ),
                  title: CustomText(
                    entry.key,
                    fontSize: 13,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: CustomText(
                    AppFormatters.rupiah(entry.value),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}