class User {
  final String id;
  final String username;
  final String name;
  final String email;
  final String role;
  final String team;
  final bool isActive;
  final DateTime? lastLogin;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.email,
    required this.role,
    required this.team,
    this.isActive = true,
    this.lastLogin,
    required this.createdAt,
  });

  factory User.fromSheets(List<dynamic> row) {
    return User(
      id: row[0].toString(),
      username: row[1].toString(),
      name: row[3].toString(),
      email: row[4].toString(),
      role: row[5].toString(),
      team: row[6].toString(),
      isActive: row[7].toString().toLowerCase() == 'true',
      lastLogin: row[8].toString().isNotEmpty
          ? DateTime.tryParse(row[8].toString())
          : null,
      createdAt: DateTime.tryParse(row[9].toString()) ?? DateTime.now(),
    );
  }

  bool get isAdmin => role == 'Admin';
  bool get isDeveloper => role == 'Developer';
}
