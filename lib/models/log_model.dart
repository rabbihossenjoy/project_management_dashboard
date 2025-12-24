class ProjectLog {
  final String id;
  final String projectId;
  final String projectName;
  final String developer;
  final DateTime logDate;
  final String logType;
  final String description;
  final double hoursSpent;
  final String statusChange;
  final String oldStatus;
  final String newStatus;
  final String version;
  final DateTime createdAt;

  ProjectLog({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.developer,
    required this.logDate,
    required this.logType,
    required this.description,
    this.hoursSpent = 0,
    this.statusChange = '',
    this.oldStatus = '',
    this.newStatus = '',
    this.version = '',
    required this.createdAt,
  });

  factory ProjectLog.fromSheets(List<dynamic> row) {
    return ProjectLog(
      id: row[0].toString(),
      projectId: row[1].toString(),
      projectName: row[2].toString(),
      developer: row[3].toString(),
      logDate: DateTime.tryParse(row[4].toString()) ?? DateTime.now(),
      logType: row[5].toString(),
      description: row[6].toString(),
      hoursSpent: double.tryParse(row[7].toString()) ?? 0,
      statusChange: row[8].toString(),
      oldStatus: row[9].toString(),
      newStatus: row[10].toString(),
      version: row[11].toString(),
      createdAt: DateTime.tryParse(row[12].toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'LogID': id,
      'ProjectID': projectId,
      'ProjectName': projectName,
      'Developer': developer,
      'LogDate': logDate.toIso8601String().split('T')[0],
      'LogType': logType,
      'Description': description,
      'HoursSpent': hoursSpent,
      'StatusChange': statusChange,
      'OldStatus': oldStatus,
      'NewStatus': newStatus,
      'Version': version,
      'CreatedAt': createdAt.toIso8601String(),
    };
  }
}
