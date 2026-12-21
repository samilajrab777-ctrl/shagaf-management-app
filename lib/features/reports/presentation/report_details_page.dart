import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/report.dart';
import '../../../models/report_item.dart';
import 'edit_report_page.dart';
import '../services/report_pdf_service.dart';

class ReportDetailsPage extends StatefulWidget {
  const ReportDetailsPage({super.key, required this.reportId});

  final int reportId;

  @override
  State<ReportDetailsPage> createState() => _ReportDetailsPageState();
}

class _ReportDetailsPageState extends State<ReportDetailsPage> {
  late Future<Report?> _reportFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _reportFuture = AppDatabase.instance.getReportById(widget.reportId);
  }

  String _date(DateTime value) {
    final date = value.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _edit() async {
    final report = await AppDatabase.instance.getReportById(widget.reportId);
    if (report == null || !mounted) return;
    final items = await AppDatabase.instance.getReportItems(widget.reportId);
    if (!mounted) return;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditReportPage(report: report, items: items),
      ),
    );
    if (changed == true && mounted) setState(_reload);
  }

  Future<void> _exportPdf() async {
    try {
      final report = await AppDatabase.instance.getReportById(widget.reportId);
      if (report == null || !mounted) return;
      final items = await AppDatabase.instance.getReportItems(widget.reportId);
      final bytes = await ReportPdfService.build(report, items);
      if (!mounted) return;
      await Printing.layoutPdf(
        name: 'Shagaf_Report_${report.formattedReportNumber}.pdf',
        onLayout: (_) async => bytes,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر إنشاء ملف PDF. تحقق من توفر الخط العربي ثم حاول مجدداً.')),
      );
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الكشف'),
        content: Text(
          'هل أنت متأكد من حذف هذا الكشف وجميع بيانات العمال المرتبطة به؟ لا يمكن التراجع عن هذه العملية.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await AppDatabase.instance.deleteReport(widget.reportId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف الكشف')),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر حذف الكشف. حاول مرة أخرى.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل الكشف'),
          actions: [
            IconButton(
              tooltip: 'تصدير PDF',
              onPressed: _exportPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') _edit();
                if (value == 'delete') _delete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.edit_outlined),
                    title: Text('تعديل الكشف'),
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.delete_outline, color: AppColors.error),
                    title: Text('حذف الكشف'),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: FutureBuilder<Report?>(
          future: _reportFuture,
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
              future: AppDatabase.instance.getReportItems(widget.reportId),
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
                            _infoLine('الحالة',
                                report.status == 'draft' ? 'مسودة' : 'معتمد'),
                            _infoLine('الكشف مقدم إلى', report.requestedFrom),
                            if (report.notes.trim().isNotEmpty)
                              _infoLine('ملاحظات', report.notes),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('بيانات العمال',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                            rows: items.map((item) => DataRow(cells: [
                              DataCell(Text(item.workerName)),
                              DataCell(Text(item.daysCount.toString())),
                              DataCell(Text(item.dailyWage.toString())),
                              DataCell(Text(item.totalAmount.toString(),
                                  style: const TextStyle(fontWeight: FontWeight.bold))),
                            ])).toList(),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    const Text('ملخص الأجور',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                            _amountLine('الإجمالي النهائي', report.grandTotal, bold: true),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('بيانات ترويسة الكشف',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
          SizedBox(width: 112,
              child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value,
              style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _amountLine(String label, int amount, {bool bold = false}) {
    return Row(
      children: [
        Expanded(child: Text(label,
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal))),
        Text('$amount ر.ي',
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
      ],
    );
  }
}
