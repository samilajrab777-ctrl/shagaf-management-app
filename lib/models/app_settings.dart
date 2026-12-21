class AppSettings {
  final int id;
  final String teamName;
  final String activityDescription;
  final String manager1Name;
  final String manager1Phone;
  final String manager2Name;
  final String manager2Phone;

  // Independent durable counter; it must not be derived from existing reports.
  final int nextReportNumber;

  const AppSettings({
    this.id = 1,
    required this.teamName,
    required this.activityDescription,
    required this.manager1Name,
    required this.manager1Phone,
    required this.manager2Name,
    required this.manager2Phone,
    this.nextReportNumber = 242,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'team_name': teamName,
        'activity_description': activityDescription,
        'manager_1_name': manager1Name,
        'manager_1_phone': manager1Phone,
        'manager_2_name': manager2Name,
        'manager_2_phone': manager2Phone,
        'next_report_number': nextReportNumber,
      };

  factory AppSettings.fromMap(Map<String, dynamic> map) => AppSettings(
        id: map['id'] as int,
        teamName: map['team_name'] as String,
        activityDescription: map['activity_description'] as String,
        manager1Name: map['manager_1_name'] as String,
        manager1Phone: map['manager_1_phone'] as String,
        manager2Name: map['manager_2_name'] as String,
        manager2Phone: map['manager_2_phone'] as String,
        nextReportNumber: map['next_report_number'] as int,
      );
}
