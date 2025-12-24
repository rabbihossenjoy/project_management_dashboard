import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:googleapis/sheets/v4.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../models/project_model.dart';
import '../models/user_model.dart';
import '../models/log_model.dart';
import '../models/developer_model.dart';

class GoogleSheetsService with ChangeNotifier {
  static final List<String> _scopes = [SheetsApi.spreadsheetsScope];
  late SheetsApi _sheetsApi;
  String? _spreadsheetId;
  bool _isInitialized = false;

  // Cache data
  List<Project> _projects = [];
  List<User> _users = [];
  List<ProjectLog> _logs = [];
  List<Developer> _developers = [];

  List<Project> get projects => _projects;
  List<User> get users => _users;
  List<ProjectLog> get logs => _logs;
  List<Developer> get developers => _developers;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    try {
      // Load credentials
      final credentialsString =
          await rootBundle.loadString(dotenv.get('GOOGLE_CREDENTIALS_PATH'));
      final credentialsJson =
          jsonDecode(credentialsString) as Map<String, dynamic>;

      final credentials = ServiceAccountCredentials.fromJson(credentialsJson);

      // Create authenticated client
      final client = await clientViaServiceAccount(credentials, _scopes);

      // Initialize Sheets API
      _sheetsApi = SheetsApi(client);

      // Get spreadsheet ID from env
      _spreadsheetId = dotenv.get('GOOGLE_SHEETS_ID');

      _isInitialized = true;
      notifyListeners();

      debugPrint('✅ Google Sheets Service Initialized');
    } catch (e) {
      debugPrint('❌ Error initializing Google Sheets: $e');
      rethrow;
    }
  }

  Future<List<List<String>>> _readSheet(String sheetName) async {
    if (!_isInitialized) await initialize();

    final response = await _sheetsApi.spreadsheets.values.get(
      _spreadsheetId!,
      '$sheetName!A:Z',
    );

    return response.values
            ?.map((row) => row.map((cell) => cell.toString()).toList())
            .toList() ??
        [];
  }

  Future<void> _writeToSheet(String sheetName, List<List<String>> data) async {
    if (!_isInitialized) await initialize();

    final valueRange = ValueRange(values: data);

    await _sheetsApi.spreadsheets.values.append(
      valueRange,
      _spreadsheetId!,
      '$sheetName!A:Z',
      valueInputOption: 'USER_ENTERED',
    );
  }

  // User operations
  Future<List<User>> fetchUsers() async {
    try {
      final data = await _readSheet('Users');
      if (data.length <= 1) return [];

      _users = data.sublist(1).map((row) => User.fromSheets(row)).toList();
      notifyListeners();
      return _users;
    } catch (e) {
      debugPrint('Error fetching users: $e');
      return [];
    }
  }

  Future<User?> authenticateUser(String username, String password) async {
    await fetchUsers();

    return _users.firstWhere(
      (user) => user.username == username,
      orElse: () => throw Exception('User not found'),
    );
  }

  // Project operations
  Future<List<Project>> fetchProjects({String? developer}) async {
    try {
      final data = await _readSheet('Projects');
      if (data.length <= 1) return [];

      var projects =
          data.sublist(1).map((row) => Project.fromSheets(row)).toList();

      if (developer != null) {
        projects = projects.where((p) => p.developer == developer).toList();
      }

      _projects = projects;
      notifyListeners();
      return _projects;
    } catch (e) {
      debugPrint('Error fetching projects: $e');
      return [];
    }
  }

  Future<void> updateProjectStatus(
      String projectId, String newStatus, int progress) async {
    try {
      final data = await _readSheet('Projects');

      for (int i = 1; i < data.length; i++) {
        if (data[i][0] == projectId) {
          data[i][3] = newStatus; // Status column
          data[i][6] = progress.toString(); // Progress column
          data[i][10] =
              DateTime.now().toIso8601String().split('T')[0]; // LastUpdate
          data[i][20] = DateTime.now().toIso8601String(); // UpdatedAt

          // Update the row
          final range = 'Projects!A${i + 1}:U${i + 1}';
          final valueRange = ValueRange(values: [data[i]]);

          await _sheetsApi.spreadsheets.values.update(
            valueRange,
            _spreadsheetId!,
            range,
            valueInputOption: 'USER_ENTERED',
          );

          break;
        }
      }

      // Refresh cache
      await fetchProjects();
    } catch (e) {
      debugPrint('Error updating project: $e');
      rethrow;
    }
  }

  // Log operations
  Future<List<ProjectLog>> fetchLogs(
      {String? projectId, String? developer}) async {
    try {
      final data = await _readSheet('Project_Logs');
      if (data.length <= 1) return [];

      var logs =
          data.sublist(1).map((row) => ProjectLog.fromSheets(row)).toList();

      if (projectId != null) {
        logs = logs.where((log) => log.projectId == projectId).toList();
      }

      if (developer != null) {
        logs = logs.where((log) => log.developer == developer).toList();
      }

      // Sort by date descending
      logs.sort((a, b) => b.logDate.compareTo(a.logDate));

      _logs = logs;
      notifyListeners();
      return _logs;
    } catch (e) {
      debugPrint('Error fetching logs: $e');
      return [];
    }
  }

  Future<void> addLog(ProjectLog log) async {
    try {
      final logData = [
        log.id,
        log.projectId,
        log.projectName,
        log.developer,
        log.logDate.toIso8601String().split('T')[0],
        log.logType,
        log.description,
        log.hoursSpent.toString(),
        log.statusChange,
        log.oldStatus,
        log.newStatus,
        log.version,
        log.createdAt.toIso8601String(),
      ];

      await _writeToSheet('Project_Logs', [logData]);

      // Refresh cache
      await fetchLogs();
    } catch (e) {
      debugPrint('Error adding log: $e');
      rethrow;
    }
  }

  // Developer operations
  Future<List<Developer>> fetchDevelopers() async {
    try {
      final data = await _readSheet('Developers');
      if (data.length <= 1) return [];

      _developers =
          data.sublist(1).map((row) => Developer.fromSheets(row)).toList();
      notifyListeners();
      return _developers;
    } catch (e) {
      debugPrint('Error fetching developers: $e');
      return [];
    }
  }

  Future<Developer?> getDeveloperByName(String name) async {
    await fetchDevelopers();
    return _developers.firstWhere(
      (dev) => dev.name == name,
      orElse: () => throw Exception('Developer not found'),
    );
  }

  // Dashboard stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    await fetchProjects();
    await fetchDevelopers();

    final totalProjects = _projects.length;
    final completedProjects = _projects.where((p) => p.isCompleted).length;
    final activeProjects = _projects.where((p) => !p.isCompleted).length;
    final overdueProjects = _projects.where((p) => p.isOverdue).length;

    final avgHealthScore = _projects.isNotEmpty
        ? _projects.map((p) => p.healthScore).reduce((a, b) => a + b) /
            _projects.length
        : 0;

    return {
      'totalProjects': totalProjects,
      'completedProjects': completedProjects,
      'activeProjects': activeProjects,
      'overdueProjects': overdueProjects,
      'avgHealthScore': avgHealthScore,
      'totalDevelopers': _developers.length,
      'totalLogs': _logs.length,
    };
  }
}
