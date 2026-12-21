class ReportItem {
  final int? id;
  final int reportId;
  final int rowNumber;
  final String workerName;
  final int daysCount;
  final int dailyWage;
  final int totalAmount;

  const ReportItem({
    this.id,
    required this.reportId,
    required this.rowNumber,
    required this.workerName,
    required this.daysCount,
    required this.dailyWage,
    required this.totalAmount,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'report_id': reportId,
        'row_number': rowNumber,
        'worker_name': workerName,
        'days_count': daysCount,
        'daily_wage': dailyWage,
        'total_amount': totalAmount,
      };

  factory ReportItem.fromMap(Map<String, dynamic> map) => ReportItem(
        id: map['id'] as int?,
        reportId: map['report_id'] as int,
        rowNumber: map['row_number'] as int,
        workerName: map['worker_name'] as String,
        daysCount: map['days_count'] as int,
        dailyWage: map['daily_wage'] as int,
        totalAmount: map['total_amount'] as int,
      );
}
