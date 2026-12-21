import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/app_settings.dart';
import '../../../models/report.dart';
import '../../reports/presentation/create_report_page.dart';
import '../../reports/presentation/report_details_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final GlobalKey<_ReportsPageState> _reportsKey = GlobalKey<_ReportsPageState>();

  static const _titles = ['الرئيسية', 'الكشوفات', 'الإعدادات'];

  void _selectPage(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _openCreateReport() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CreateReportPage()),
    );
    if (created == true) {
      _reportsKey.currentState?.reload();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardPage(onOpenReports: () => _selectPage(1)),
      _ReportsPage(key: _reportsKey),
      const _SettingsPage(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_titles[_selectedIndex]),
          actions: [
            if (_selectedIndex == 0)
              IconButton(
                tooltip: 'الإعدادات',
                onPressed: () => _selectPage(2),
                icon: const Icon(Icons.settings_outlined),
              ),
          ],
        ),
        body: IndexedStack(index: _selectedIndex, children: pages),
        floatingActionButton: _selectedIndex == 1
            ? FloatingActionButton.extended(
                onPressed: _openCreateReport,
                icon: const Icon(Icons.add),
                label: const Text('كشف جديد'),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectPage,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'الكشوفات',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({required this.onOpenReports});

  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: AppDatabase.instance.countReports(),
      builder: (context, snapshot) {
        final count = snapshot.data;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مرحباً بك في',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'فرقة الشغف',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'إدارة الكشوفات والأجور بكل سهولة',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'ملخص العمل',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.description_outlined,
                      color: AppColors.primary),
                ),
                title: const Text('عدد الكشوفات المحفوظة'),
                subtitle: Text(
                  snapshot.hasError
                      ? 'تعذر تحميل البيانات'
                      : count == null
                          ? 'جارٍ تحميل البيانات...'
                          : '$count كشف',
                ),
                trailing: const Icon(Icons.chevron_left),
                onTap: onOpenReports,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'الوصول السريع',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long,
                    color: AppColors.primary),
                title: const Text('عرض الكشوفات'),
                subtitle: const Text('استعراض الكشوفات المحفوظة محلياً'),
                trailing: const Icon(Icons.chevron_left),
                onTap: onOpenReports,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ReportsPage extends StatefulWidget {
  const _ReportsPage({super.key});

  @override
  State<_ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<_ReportsPage> {
  late Future<List<Report>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _reportsFuture = AppDatabase.instance.getReports();
  }

  void reload() {
    setState(_loadReports);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Report>>(
      future: _reportsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('حدث خطأ أثناء تحميل الكشوفات'));
        }
        final reports = snapshot.data ?? [];
        if (reports.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.folder_open_outlined,
                      size: 58, color: Colors.grey),
                  SizedBox(height: 14),
                  Text(
                    'لا توجد كشوفات محفوظة حالياً',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'ستظهر الكشوفات هنا بعد إنشاء أول كشف.',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => setState(_loadReports),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final report = reports[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.secondary,
                    child: Icon(Icons.receipt_long,
                        color: AppColors.primary),
                  ),
                  title: Text('كشف رقم ${report.formattedReportNumber}'),
                  subtitle: Text(
                    report.status == 'draft' ? 'مسودة' : 'معتمد',
                  ),
                  trailing: Text(
                    '${report.grandTotal} ر.ي',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ReportDetailsPage(reportId: report.id!),
                      ),
                    );
                    if (mounted) reload();
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppSettings>(
      future: AppDatabase.instance.getSettings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('تعذر تحميل الإعدادات'));
        }
        final settings = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'بيانات الفرقة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  _SettingTile(title: 'اسم الفرقة', value: settings.teamName),
                  _SettingTile(
                    title: 'وصف النشاط',
                    value: settings.activityDescription,
                  ),
                  _SettingTile(
                    title: 'المسؤول الأول',
                    value: settings.manager1Name,
                  ),
                  _SettingTile(
                    title: 'هاتف المسؤول الأول',
                    value: settings.manager1Phone,
                  ),
                  _SettingTile(
                    title: 'المسؤول الثاني',
                    value: settings.manager2Name,
                  ),
                  _SettingTile(
                    title: 'هاتف المسؤول الثاني',
                    value: settings.manager2Phone,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: ListTile(
                leading: Icon(Icons.lock_outline, color: AppColors.primary),
                title: Text('حفظ محلي'),
                subtitle: Text('تُحفظ بيانات التطبيق على هذا الجهاز.'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(title, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 15)),
    );
  }
}
