import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/report.dart';
import '../../../models/report_item.dart';

class CreateReportPage extends StatefulWidget {
  const CreateReportPage({super.key});

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _WorkerFields {
  final name = TextEditingController();
  final days = TextEditingController();
  final wage = TextEditingController();

  void dispose() {
    name.dispose();
    days.dispose();
    wage.dispose();
  }
}

class _CreateReportPageState extends State<CreateReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _requestedFrom = TextEditingController();
  final _teacherFee = TextEditingController(text: '0');
  final _notes = TextEditingController();
  final List<_WorkerFields> _workers =
      List.generate(10, (_) => _WorkerFields());
  bool _saving = false;

  @override
  void dispose() {
    _requestedFrom.dispose();
    _teacherFee.dispose();
    _notes.dispose();
    for (final worker in _workers) {
      worker.dispose();
    }
    super.dispose();
  }

  int _number(String value) => int.tryParse(value.trim()) ?? 0;

  int get _workersTotal => _workers.fold<int>(0, (sum, worker) {
        return sum + _number(worker.days.text) * _number(worker.wage.text);
      });

  int get _grandTotal => _workersTotal + _number(_teacherFee.text);

  String? _requiredText(String? value) {
    if (value == null || value.trim().isEmpty) return 'هذا الحقل مطلوب';
    return null;
  }

  String? _nonNegativeInteger(String? value) {
    if (value == null || value.trim().isEmpty) return 'أدخل قيمة';
    final number = int.tryParse(value.trim());
    if (number == null || number < 0) return 'أدخل عدداً صحيحاً غير سالب';
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final settings = await AppDatabase.instance.getSettings();
      final now = DateTime.now();
      final items = <ReportItem>[];
      for (var index = 0; index < _workers.length; index++) {
        final worker = _workers[index];
        final days = _number(worker.days.text);
        final wage = _number(worker.wage.text);
        items.add(
          ReportItem(
            reportId: 0,
            rowNumber: index + 1,
            workerName: worker.name.text.trim(),
            daysCount: days,
            dailyWage: wage,
            totalAmount: days * wage,
          ),
        );
      }

      final report = Report(
        reportNumber: 0,
        status: 'draft',
        reportDate: now,
        requestedFrom: _requestedFrom.text.trim(),
        notes: _notes.text.trim(),
        teacherFee: _number(_teacherFee.text),
        workersTotal: _workersTotal,
        grandTotal: _grandTotal,
        teamName: settings.teamName,
        activityDescription: settings.activityDescription,
        manager1Name: settings.manager1Name,
        manager1Phone: settings.manager1Phone,
        manager2Name: settings.manager2Name,
        manager2Phone: settings.manager2Phone,
        createdAt: now,
        updatedAt: now,
      );

      final saved = await AppDatabase.instance.createReport(
        report: report,
        items: items,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ الكشف رقم ${saved.formattedReportNumber} كمسودة'),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر حفظ الكشف. حاول مرة أخرى.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      validator: validator ?? _nonNegativeInteger,
      onChanged: (_) => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إنشاء كشف جديد')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('بيانات الكشف',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _requestedFrom,
                decoration: const InputDecoration(
                  labelText: 'الكشف مقدم إلى',
                  hintText: 'اسم الجهة أو الشخص',
                  border: OutlineInputBorder(),
                ),
                validator: _requiredText,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Expanded(
                    child: Text('بيانات العمال',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _workers.add(_WorkerFields())),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة عامل'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (var index = 0; index < _workers.length; index++)
                _workerCard(index),
              const SizedBox(height: 18),
              const Text('الإجماليات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _numberField(controller: _teacherFee, label: 'أجرة المعلم (ريال يمني)'),
              const SizedBox(height: 12),
              Card(
                color: AppColors.secondary,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _totalLine('مجموع أجور العمال', _workersTotal),
                      const SizedBox(height: 8),
                      _totalLine('أجرة المعلم', _number(_teacherFee.text)),
                      const Divider(),
                      _totalLine('الإجمالي النهائي', _grandTotal, bold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save_outlined),
                label: Text(_saving ? 'جارٍ الحفظ...' : 'حفظ الكشف كمسودة'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _workerCard(int index) {
    final worker = _workers[index];
    final total = _number(worker.days.text) * _number(worker.wage.text);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('العامل ${index + 1}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                if (_workers.length > 1)
                  IconButton(
                    tooltip: 'حذف العامل',
                    onPressed: () {
                      setState(() {
                        final removed = _workers.removeAt(index);
                        removed.dispose();
                      });
                    },
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: worker.name,
              decoration: const InputDecoration(
                labelText: 'اسم العامل',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: _requiredText,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _numberField(controller: worker.days, label: 'عدد الأيام')),
                const SizedBox(width: 10),
                Expanded(child: _numberField(controller: worker.wage, label: 'الأجرة اليومية')),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('إجمالي العامل: $total ر.ي',
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalLine(String label, int amount, {bool bold = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ),
        Text('$amount ر.ي',
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
      ],
    );
  }
}
