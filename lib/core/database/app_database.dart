import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../../models/app_settings.dart';
import '../../models/report.dart';
import '../../models/report_item.dart';
import 'database_constants.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasesPath = await getDatabasesPath();
    final databasePath =
        path.join(databasesPath, DatabaseConstants.databaseName);

    _database = await openDatabase(
      databasePath,
      version: DatabaseConstants.databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    return _database!;
  }


  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE app_settings_new (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          team_name TEXT NOT NULL,
          activity_description TEXT NOT NULL,
          manager_1_name TEXT NOT NULL,
          manager_1_phone TEXT NOT NULL,
          manager_2_name TEXT NOT NULL,
          manager_2_phone TEXT NOT NULL,
          next_report_number INTEGER NOT NULL CHECK (next_report_number >= 1)
        )
      ''');

      await db.execute('''
        INSERT INTO app_settings_new (
          id, team_name, activity_description,
          manager_1_name, manager_1_phone,
          manager_2_name, manager_2_phone, next_report_number
        )
        SELECT
          id, team_name, activity_description,
          manager_1_name, manager_1_phone,
          manager_2_name, manager_2_phone, 1
        FROM ${DatabaseConstants.appSettingsTable}
      ''');

      await db.execute('DROP TABLE ${DatabaseConstants.appSettingsTable}');
      await db.execute(
        'ALTER TABLE app_settings_new RENAME TO ${DatabaseConstants.appSettingsTable}',
      );
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(DatabaseConstants.createReportsTable);
    await db.execute(DatabaseConstants.createReportItemsTable);
    await db.execute(DatabaseConstants.createAppSettingsTable);

    await db.insert(
      DatabaseConstants.appSettingsTable,
      const AppSettings(
        teamName: DatabaseConstants.defaultTeamName,
        activityDescription: DatabaseConstants.defaultActivityDescription,
        manager1Name: DatabaseConstants.defaultManager1Name,
        manager1Phone: DatabaseConstants.defaultManager1Phone,
        manager2Name: DatabaseConstants.defaultManager2Name,
        manager2Phone: DatabaseConstants.defaultManager2Phone,
        nextReportNumber: DatabaseConstants.firstReportNumber,
      ).toMap(),
    );
  }

  Future<AppSettings> getSettings() async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.appSettingsTable,
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw StateError('App settings have not been initialized.');
    }
    return AppSettings.fromMap(rows.first);
  }

  /// Updates header defaults without ever overwriting the report counter.
  Future<void> saveSettings(AppSettings settings) async {
    final db = await database;
    await db.update(
      DatabaseConstants.appSettingsTable,
      {
        'team_name': settings.teamName,
        'activity_description': settings.activityDescription,
        'manager_1_name': settings.manager1Name,
        'manager_1_phone': settings.manager1Phone,
        'manager_2_name': settings.manager2Name,
        'manager_2_phone': settings.manager2Phone,
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  /// Creates a report and all its worker rows atomically.
  /// The report number is allocated from the durable settings counter.
  Future<Report> createReport({
    required Report report,
    required List<ReportItem> items,
  }) async {
    final db = await database;

    return db.transaction((txn) async {
      final settingsRows = await txn.query(
        DatabaseConstants.appSettingsTable,
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (settingsRows.isEmpty) {
        throw StateError('App settings have not been initialized.');
      }

      final settings = AppSettings.fromMap(settingsRows.first);
      final allocatedNumber = settings.nextReportNumber;

      await txn.update(
        DatabaseConstants.appSettingsTable,
        {'next_report_number': allocatedNumber + 1},
        where: 'id = ?',
        whereArgs: [1],
      );

      final reportMap = report.toMap()
        ..remove('id')
        ..['report_number'] = allocatedNumber;

      final reportId = await txn.insert(
        DatabaseConstants.reportsTable,
        reportMap,
      );

      for (var index = 0; index < items.length; index++) {
        final itemMap = items[index].toMap()
          ..remove('id')
          ..['report_id'] = reportId
          ..['row_number'] = index + 1;

        await txn.insert(DatabaseConstants.reportItemsTable, itemMap);
      }

      return Report.fromMap({
        ...reportMap,
        'id': reportId,
      });
    });
  }

  Future<void> updateReport({
    required Report report,
    required List<ReportItem> items,
  }) async {
    if (report.id == null) {
      throw ArgumentError('Cannot update a report without an id.');
    }

    final db = await database;
    await db.transaction((txn) async {
      final reportMap = report.toMap()..remove('id');
      await txn.update(
        DatabaseConstants.reportsTable,
        reportMap,
        where: 'id = ?',
        whereArgs: [report.id],
      );

      await txn.delete(
        DatabaseConstants.reportItemsTable,
        where: 'report_id = ?',
        whereArgs: [report.id],
      );

      for (var index = 0; index < items.length; index++) {
        final itemMap = items[index].toMap()
          ..remove('id')
          ..['report_id'] = report.id
          ..['row_number'] = index + 1;

        await txn.insert(DatabaseConstants.reportItemsTable, itemMap);
      }
    });
  }

  Future<Report?> getReportById(int id) async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.reportsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  Future<Report?> getReportByNumber(int reportNumber) async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.reportsTable,
      where: 'report_number = ?',
      whereArgs: [reportNumber],
      limit: 1,
    );
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  Future<List<Report>> getReports({String? status}) async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.reportsTable,
      where: status == null ? null : 'status = ?',
      whereArgs: status == null ? null : [status],
      orderBy: 'report_date DESC, report_number DESC',
    );
    return rows.map(Report.fromMap).toList();
  }

  Future<List<ReportItem>> getReportItems(int reportId) async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.reportItemsTable,
      where: 'report_id = ?',
      whereArgs: [reportId],
      orderBy: 'row_number ASC',
    );
    return rows.map(ReportItem.fromMap).toList();
  }

  Future<void> deleteReport(int id) async {
    final db = await database;
    await db.delete(
      DatabaseConstants.reportsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countReports({String? status}) async {
    final db = await database;
    final result = await db.rawQuery(
      status == null
          ? 'SELECT COUNT(*) AS count FROM ${DatabaseConstants.reportsTable}'
          : 'SELECT COUNT(*) AS count FROM ${DatabaseConstants.reportsTable} WHERE status = ?',
      status == null ? null : [status],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
