class Developer {
  final String id;
  final String name;
  final String email;
  final String team;
  final String status;
  final int totalProjects;
  final int completedProjects;
  final int activeProjects;
  final double avgHealthScore;
  final DateTime lastActivity;
  final DateTime joinedDate;

  Developer({
    required this.id,
    required this.name,
    required this.email,
    required this.team,
    required this.status,
    this.totalProjects = 0,
    this.completedProjects = 0,
    this.activeProjects = 0,
    this.avgHealthScore = 0,
    required this.lastActivity,
    required this.joinedDate,
  });

  factory Developer.fromSheets(List<dynamic> row) {
    return Developer(
      id: row[0].toString(),
      name: row[1].toString(),
      email: row[2].toString(),
      team: row[3].toString(),
      status: row[4].toString(),
      totalProjects: int.tryParse(row[5].toString()) ?? 0,
      completedProjects: int.tryParse(row[6].toString()) ?? 0,
      activeProjects: int.tryParse(row[7].toString()) ?? 0,
      avgHealthScore: double.tryParse(row[8].toString()) ?? 0,
      lastActivity: DateTime.tryParse(row[9].toString()) ?? DateTime.now(),
      joinedDate: DateTime.tryParse(row[10].toString()) ?? DateTime.now(),
    );
  }

  double get completionRate {
    if (totalProjects == 0) return 0;
    return (completedProjects / totalProjects) * 100;
  }

  String get performanceLevel {
    if (avgHealthScore >= 80) return 'Excellent';
    if (avgHealthScore >= 60) return 'Good';
    if (avgHealthScore >= 40) return 'Average';
    return 'Needs Improvement';
  }
}
