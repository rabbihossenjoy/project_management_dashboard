import 'package:flutter/material.dart';

// Colors
const Color primaryColor = Color(0xFF2196F3);
const Color secondaryColor = Color(0xFF4CAF50);
const Color accentColor = Color(0xFFFF9800);
const Color errorColor = Color(0xFFF44336);
const Color warningColor = Color(0xFFFFC107);
const Color successColor = Color(0xFF4CAF50);
const Color infoColor = Color(0xFF2196F3);
const Color greyColor = Color(0xFF9E9E9E);

// Spacing
const double defaultPadding = 16.0;
const double defaultMargin = 16.0;
const double defaultRadius = 12.0;

// App Constants
const String appName = 'Project Management Dashboard';
const String appVersion = '1.0.0';
const String companyName = 'Development Team';

// API Constants
const String googleSheetsScope = 'https://www.googleapis.com/auth/spreadsheets';
const int defaultTimeout = 30; // seconds

// Date Formats
const String dateFormat = 'yyyy-MM-dd';
const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
const String displayDateFormat = 'MMM dd, yyyy';
const String displayTimeFormat = 'HH:mm';

// Project Statuses
const List<String> projectStatuses = [
  'Not Started',
  'In Progress',
  'Review',
  'Testing',
  'Done',
  'On Hold',
  'Cancelled',
];

// Priority Levels
const List<String> priorityLevels = [
  'High',
  'Medium',
  'Low',
];

// Log Types
const List<String> logTypes = [
  'Status Update',
  'Development',
  'Bug Fix',
  'Feature',
  'Meeting',
  'Testing',
  'Deployment',
  'Documentation',
];

// Teams
const List<String> teams = [
  'Team Blue',
  'Team Green',
  'Team Orange',
  'Team Purple',
];

// Helper Functions
Color getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'done':
    case 'completed':
      return Colors.green;
    case 'in progress':
    case 'active':
    case 'development':
      return Colors.blue;
    case 'not started':
      return Colors.grey;
    case 'review':
      return Colors.orange;
    case 'testing':
      return Colors.purple;
    case 'on hold':
      return Colors.amber;
    case 'cancelled':
      return Colors.red;
    case 'not done':
      return Colors.red;
    default:
      return Colors.grey;
  }
}

Color getPriorityColor(String priority) {
  switch (priority.toLowerCase()) {
    case 'high':
      return Colors.red;
    case 'medium':
      return Colors.orange;
    case 'low':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

Color getHealthColor(int healthScore) {
  if (healthScore >= 80) return Colors.green;
  if (healthScore >= 60) return Colors.orange;
  if (healthScore >= 40) return Colors.yellow;
  return Colors.red;
}

String getHealthStatus(int healthScore) {
  if (healthScore >= 80) return 'Excellent';
  if (healthScore >= 60) return 'Good';
  if (healthScore >= 40) return 'Average';
  return 'Poor';
}

// Validation
bool isValidEmail(String email) {
  return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
}

bool isValidPassword(String password) {
  return password.length >= 6;
}

// Formatting
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);

  if (hours > 0) {
    return '${hours}h ${minutes}m';
  } else {
    return '${minutes}m';
  }
}

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}

// Navigation Routes
class AppRoutes {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String projects = '/projects';
  static const String projectDetail = '/project-detail';
  static const String developers = '/developers';
  static const String logs = '/logs';
  static const String settings = '/settings';
  static const String profile = '/profile';
}

// Storage Keys
class StorageKeys {
  static const String userId = 'user_id';
  static const String username = 'username';
  static const String name = 'name';
  static const String email = 'email';
  static const String role = 'role';
  static const String team = 'team';
  static const String lastLogin = 'last_login';
  static const String themeMode = 'theme_mode';
  static const String language = 'language';
}
