class Report {
  final int? id;
  final int reportNumber;
  final String status;
  final DateTime reportDate;
  final String requestedFrom;
  final String notes;
  final int teacherFee;
  final int workersTotal;
  final int grandTotal;

  // Snapshot of the header values at the time this report is created.
  final String teamName;
  final String activityDescription;
  final String manager1Name;
  final String manager1Phone;
  final String manager2Name;
  final String manager2Phone;

  final DateTime createdAt;
  final DateTime updatedAt;

  const Report({
    this.id,
    required this.reportNumber,
    required this.status,
    required this.reportDate,
    required this.requestedFrom,
    this.notes = '',
    required this.teacherFee,
    required this.workersTotal,
    required this.grandTotal,
    required this.teamName,
    required this.activityDescription,
    required this.manager1Name,
    required this.manager1Phone,
    required this.manager2Name,
    required this.manager2Phone,
    required this.createdAt,
    required this.updatedAt,
  });

  String get formattedReportNumber =>
      reportNumber.toString().padLeft(4, '0');

  Map<String, dynamic> toMap() => {
        'id': id,
        'report_number': reportNumber,
        'status': status,
        'report_date': reportDate.toIso8601String(),
        'requested_from': requestedFrom,
        'notes': notes,
        'teacher_fee': teacherFee,
        'workers_total': workersTotal,
        'grand_total': grandTotal,
        'team_name': teamName,
        'activity_description': activityDescription,
        'manager_1_name': manager1Name,
        'manager_1_phone': manager1Phone,
        'manager_2_name': manager2Name,
        'manager_2_phone': manager2Phone,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory Report.fromMap(Map<String, dynamic> map) => Report(
        id: map['id'] as int?,
        reportNumber: map['report_number'] as int,
        status: map['status'] as String,
        reportDate: DateTime.parse(map['report_date'] as String),
        requestedFrom: map['requested_from'] as String,
        notes: map['notes'] as String? ?? '',
        teacherFee: map['teacher_fee'] as int,
        workersTotal: map['workers_total'] as int,
        grandTotal: map['grand_total'] as int,
        teamName: map['team_name'] as String,
        activityDescription: map['activity_description'] as String,
        manager1Name: map['manager_1_name'] as String,
        manager1Phone: map['manager_1_phone'] as String,
        manager2Name: map['manager_2_name'] as String,
        manager2Phone: map['manager_2_phone'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );
}
