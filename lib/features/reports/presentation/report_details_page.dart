import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/report.dart';
import '../../../models/report_item.dart';

class ReportDetailsPage extends StatelessWidget {
  const ReportDetailsPage({super.key, required this.reportId});

  final int reportId;

  String _date(DateTime value) {
    final date = value.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _money(int value) => '$value ر.ي';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الكشف')),
        body: FutureBuilder<Report?>(
          future: AppDatabase.instance.getReportById(reportId),
          builder: (context, reportSnapshot) {
            if (reportSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (reportSnapshot.hasError) {
              return const Center(child: Text('حدث خطأ أثناء تحميل الكشف'));
            }
            final report = reportSnapshot.data;
            if (report == null) {
              return const Center(child: Text('هذا الكشف غير موجود أو تم حذفه'));
            }
            return FutureBuilder<List<ReportItem>>(
              future: AppDatabase.instance.getReportItems(reportId),
              builder: (context, itemsSnapshot) {
                if (itemsSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (itemsSnapshot.hasError) {
                  return const Center(child: Text('تعذر تحميل بيانات العمال'));
                }
                final items = itemsSnapshot.data ?? [];
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'كشف رقم ${report.formattedReportNumber}',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _infoLine('تاريخ الكشف', _date(report.reportDate)),
                            _infoLine(
                              'الحالة',
                              report.status == 'draft' ? 'مسودة' : 'معتمد',
                            ),
                            _infoLine('الكشف مقدم إلى', report.requestedFrom),
                            if (report.notes.trim().isNotEmpty)
                              _infoLine('ملاحظات', report.notes),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'بيانات العمال',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (items.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('لا توجد بيانات عمال في هذا الكشف'),
                        ),
                      )
                    else
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('العامل')),
                              DataColumn(label: Text('الأيام'), numeric: true),
                              DataColumn(label: Text('الأجرة اليومية'), numeric: true),
                              DataColumn(label: Text('الإجمالي'), numeric: true),
                            ],
                            rows: items
                                .map(
                                  (item) => DataRow(
                                    cells: [
                                      DataCell(Text(item.workerName)),
                                      DataCell(Text(item.daysCount.toString())),
                                      DataCell(Text(item.dailyWage.toString())),
                                      DataCell(
                                        Text(
                                          item.totalAmount.toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    const Text(
                      'ملخص الأجور',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      color: AppColors.secondary,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _amountLine('مجموع أجور العمال', report.workersTotal),
                            const SizedBox(height: 10),
                            _amountLine('أجرة المعلم', report.teacherFee),
                            const Divider(height: 22),
                            _amountLine(
                              'الإجمالي النهائي',
                              report.grandTotal,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'بيانات ترويسة الكشف',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          _infoLine('الفرقة', report.teamName),
                          _infoLine('النشاط', report.activityDescription),
                          _infoLine('المسؤول الأول', report.manager1Name),
                          _infoLine('هاتف المسؤول الأول', report.manager1Phone),
                          _infoLine('المسؤول الثاني', report.manager2Name),
                          _infoLine('هاتف المسؤول الثاني', report.manager2Phone),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _infoLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _amountLine(String label, int amount, {bool bold = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal),
          ),
        ),
        Text(
          _money(amount),
          style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w600),
        ),
      ],
    );
  }
}
