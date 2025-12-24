class Project {
  final String id;
  final String name;
  final String developer;
  final String status;
  final String priority;
  final int healthScore;
  final int progress;
  final DateTime lastUpdate;
  final DateTime startDate;
  final DateTime? dueDate;
  final String githubLink;
  final String ccLink;
  final String apkFile;
  final String notes;
  final String dependencies;
  final String branchStatus;
  final String currentVersion;
  final String targetVersion;
  final DateTime createdAt;
  final DateTime updatedAt;

  Project({
    required this.id,
    required this.name,
    required this.developer,
    required this.status,
    this.priority = 'Medium',
    this.healthScore = 0,
    this.progress = 0,
    required this.lastUpdate,
    required this.startDate,
    this.dueDate,
    this.githubLink = '',
    this.ccLink = '',
    this.apkFile = '',
    this.notes = '',
    this.dependencies = '',
    this.branchStatus = '',
    this.currentVersion = '',
    this.targetVersion = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Project.fromSheets(List<dynamic> row) {
    return Project(
      id: row[0].toString(),
      name: row[1].toString(),
      developer: row[2].toString(),
      status: row[3].toString(),
      priority: row[4].toString(),
      healthScore: int.tryParse(row[5].toString()) ?? 0,
      progress: int.tryParse(row[6].toString()) ?? 0,
      lastUpdate: DateTime.tryParse(row[10].toString()) ?? DateTime.now(),
      startDate: DateTime.tryParse(row[9].toString()) ?? DateTime.now(),
      dueDate: row[11].toString().isNotEmpty
          ? DateTime.tryParse(row[11].toString())
          : null,
      githubLink: row[13].toString(),
      ccLink: row[14].toString(),
      apkFile: row[15].toString(),
      notes: row[16].toString(),
      dependencies: row[17].toString(),
      branchStatus: row[18].toString(),
      currentVersion: row.length > 7 ? row[7].toString() : '',
      targetVersion: row.length > 8 ? row[8].toString() : '',
      createdAt: DateTime.tryParse(row[19].toString()) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(row[20].toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ProjectID': id,
      'ProjectName': name,
      'Developer': developer,
      'Status': status,
      'Priority': priority,
      'HealthScore': healthScore,
      'Progress': progress,
      'CurrentVersion': currentVersion,
      'TargetVersion': targetVersion,
      'StartDate': startDate.toIso8601String().split('T')[0],
      'LastUpdate': lastUpdate.toIso8601String().split('T')[0],
      'DueDate': dueDate?.toIso8601String().split('T')[0] ?? '',
      'GitHubLink': githubLink,
      'CCLink': ccLink,
      'APKFile': apkFile,
      'Notes': notes,
      'Dependencies': dependencies,
      'BranchStatus': branchStatus,
      'CreatedAt': createdAt.toIso8601String(),
      'UpdatedAt': DateTime.now().toIso8601String(),
    };
  }

  bool get isOverdue => dueDate != null && DateTime.now().isAfter(dueDate!);
  bool get isCompleted => status == 'Done';
  int get daysSinceUpdate => DateTime.now().difference(lastUpdate).inDays;
}
