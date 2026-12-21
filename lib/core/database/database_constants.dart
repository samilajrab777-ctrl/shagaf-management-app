class DatabaseConstants {
  DatabaseConstants._();

  static const String databaseName = 'shagaf_management.db';
  static const int databaseVersion = 1;

  static const String reportsTable = 'reports';
  static const String reportItemsTable = 'report_items';
  static const String appSettingsTable = 'app_settings';

  static const String defaultTeamName = 'فرقة الشغف';
  static const String defaultActivityDescription =
      'لتقليعة البصل وسقية وأعمال الزراعة الأخرى';
  static const String defaultManager1Name = 'سليمان سالمين بازهير';
  static const String defaultManager1Phone = '775588633';
  static const String defaultManager2Name = 'محمد علي مقشم';
  static const String defaultManager2Phone = '773588762';
  static const int firstReportNumber = 242;

  static const String createReportsTable = '''
    CREATE TABLE $reportsTable (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      report_number INTEGER NOT NULL UNIQUE,
      status TEXT NOT NULL CHECK (status IN ('draft', 'issued')),
      report_date TEXT NOT NULL,
      requested_from TEXT NOT NULL,
      notes TEXT NOT NULL DEFAULT '',
      teacher_fee INTEGER NOT NULL DEFAULT 0 CHECK (teacher_fee >= 0),
      workers_total INTEGER NOT NULL DEFAULT 0 CHECK (workers_total >= 0),
      grand_total INTEGER NOT NULL DEFAULT 0 CHECK (grand_total >= 0),
      team_name TEXT NOT NULL,
      activity_description TEXT NOT NULL,
      manager_1_name TEXT NOT NULL,
      manager_1_phone TEXT NOT NULL,
      manager_2_name TEXT NOT NULL,
      manager_2_phone TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''';

  static const String createReportItemsTable = '''
    CREATE TABLE $reportItemsTable (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      report_id INTEGER NOT NULL,
      row_number INTEGER NOT NULL,
      worker_name TEXT NOT NULL,
      days_count INTEGER NOT NULL CHECK (days_count >= 0),
      daily_wage INTEGER NOT NULL CHECK (daily_wage >= 0),
      total_amount INTEGER NOT NULL CHECK (total_amount >= 0),
      FOREIGN KEY (report_id) REFERENCES $reportsTable (id)
        ON DELETE CASCADE,
      UNIQUE (report_id, row_number)
    )
  ''';

  static const String createAppSettingsTable = '''
    CREATE TABLE $appSettingsTable (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      team_name TEXT NOT NULL,
      activity_description TEXT NOT NULL,
      manager_1_name TEXT NOT NULL,
      manager_1_phone TEXT NOT NULL,
      manager_2_name TEXT NOT NULL,
      manager_2_phone TEXT NOT NULL,
      next_report_number INTEGER NOT NULL CHECK (next_report_number >= $firstReportNumber)
    )
  ''';
}
