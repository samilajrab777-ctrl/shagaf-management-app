import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../models/report.dart';
import '../../../models/report_item.dart';

class EditReportPage extends StatefulWidget {
  const EditReportPage({
    super.key,
    required this.report,
    required this.items,
  });

  final Report report;
  final List<ReportItem> items;

  @override
  State<EditReportPage> createState() => _EditReportPageState();
}

class _EditWorkerFields {
  _EditWorkerFields({String name = '', int days = 0, int wage = 0}) {
    nameController.text = name;
    daysController.text = days.toString();
    wageController.text = wage.toString();
  }

  final nameController = TextEditingController();
  final daysController = TextEditingController();
  final wageController = TextEditingController();

  void dispose() {
    nameController.dispose();
    daysController.dispose();
    wageController.dispose();
  }
}

class _EditReportPageState extends State<EditReportPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _requestedFrom;
  late final TextEditingController _notes;
  late final TextEditingController _teacherFee;
  late final List<_EditWorkerFields> _workers;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _requestedFrom = TextEditingController(text: widget.report.requestedFrom);
    _notes = TextEditingController(text: widget.report.notes);
    _teacherFee = TextEditingController(text: widget.report.teacherFee.toString());
    _workers = widget.items
        .map((item) => _EditWorkerFields(
              name: item.workerName,
              days: item.daysCount,
              wage: item.dailyWage,
            ))
        .toList();
    if (_workers.isEmpty) _workers.add(_EditWorkerFields());
  }

  @override
  void dispose() {
    _requestedFrom.dispose();
    _notes.dispose();
    _teacherFee.dispose();
    for (final worker in _workers) {
      worker.dispose();
    }
    super.dispose();
  }

  int _number(String value) => int.tryParse(value.trim()) ?? 0;

  int get _workersTotal => _workers.fold<int>(
        0,
        (sum, worker) =>
            sum +
            _number(worker.daysController.text) *
                _number(worker.wageController.text),
      );

  int get _grandTotal => _workersTotal + _number(_teacherFee.text);

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;

  String? _integer(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    return parsed == null || parsed < 0 ? 'أدخل عدداً صحيحاً غير سالب' : null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final updated = Report(
        id: widget.report.id,
        reportNumber: widget.report.reportNumber,
        status: widget.report.status,
        reportDate: widget.report.reportDate,
        requestedFrom: _requestedFrom.text.trim(),
        notes: _notes.text.trim(),
        teacherFee: _number(_teacherFee.text),
        workersTotal: _workersTotal,
        grandTotal: _grandTotal,
        teamName: widget.report.teamName,
        activityDescription: widget.report.activityDescription,
        manager1Name: widget.report.manager1Name,
        manager1Phone: widget.report.manager1Phone,
        manager2Name: widget.report.manager2Name,
        manager2Phone: widget.report.manager2Phone,
        createdAt: widget.report.createdAt,
        updatedAt: now,
      );
      final items = <ReportItem>[];
      for (var index = 0; index < _workers.length; index++) {
        final worker = _workers[index];
        final days = _number(worker.daysController.text);
        final wage = _number(worker.wageController.text);
        items.add(ReportItem(
          reportId: widget.report.id!,
          rowNumber: index + 1,
          workerName: worker.nameController.text.trim(),
          daysCount: days,
          dailyWage: wage,
          totalAmount: days * wage,
        ));
      }
      await AppDatabase.instance.updateReport(report: updated, items: items);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث الكشف بنجاح')),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحديث الكشف. حاول مرة أخرى.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _numberField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      validator: _integer,
      onChanged: (_) => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text('تعديل الكشف ${widget.report.formattedReportNumber}')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _requestedFrom,
                decoration: const InputDecoration(
                  labelText: 'الكشف مقدم إلى',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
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
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text('العمال',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _workers.add(_EditWorkerFields())),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة عامل'),
                  ),
                ],
              ),
              for (var index = 0; index < _workers.length; index++)
                _workerCard(index),
              const SizedBox(height: 12),
              _numberField(_teacherFee, 'أجرة المعلم (ريال يمني)'),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _totalLine('مجموع أجور العمال', _workersTotal),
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
                icon: const Icon(Icons.save_outlined),
                label: Text(_saving ? 'جارٍ الحفظ...' : 'حفظ التعديلات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _workerCard(int index) {
    final worker = _workers[index];
    final total = _number(worker.daysController.text) *
        _number(worker.wageController.text);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text('العامل ${index + 1}')),
                if (_workers.length > 1)
                  IconButton(
                    onPressed: () => setState(() {
                      final removed = _workers.removeAt(index);
                      removed.dispose();
                    }),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
              ],
            ),
            TextFormField(
              controller: worker.nameController,
              decoration: const InputDecoration(
                labelText: 'اسم العامل',
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _numberField(worker.daysController, 'عدد الأيام')),
                const SizedBox(width: 8),
                Expanded(child: _numberField(worker.wageController, 'الأجرة اليومية')),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('إجمالي العامل: $total ر.ي'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalLine(String label, int amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          ),
          Text('$amount ر.ي',
              style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }
}
