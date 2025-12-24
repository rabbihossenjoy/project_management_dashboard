import 'dart:math';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

// Date/Time Helpers
String formatDate(DateTime date, {String pattern = 'MMM dd, yyyy'}) {
  return DateFormat(pattern).format(date);
}

String formatTime(DateTime time, {String pattern = 'HH:mm'}) {
  return DateFormat(pattern).format(time);
}

String formatDateTime(DateTime dateTime) {
  return DateFormat('MMM dd, yyyy - HH:mm').format(dateTime);
}

String timeAgo(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);
  
  if (difference.inDays > 365) {
    final years = (difference.inDays / 365).floor();
    return '$years year${years > 1 ? 's' : ''} ago';
  } else if (difference.inDays > 30) {
    final months = (difference.inDays / 30).floor();
    return '$months month${months > 1 ? 's' : ''} ago';
  } else if (difference.inDays > 0) {
    return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
  } else if (difference.inHours > 0) {
    return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
  } else if (difference.inMinutes > 0) {
    return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
  } else {
    return 'Just now';
  }
}

String formatDurationFromMinutes(int minutes) {
  if (minutes < 60) {
    return '$minutes min';
  } else {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes > 0) {
      return '$hours hr $remainingMinutes min';
    } else {
      return '$hours hr';
    }
  }
}

// String Helpers
String capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}

String truncateWithEllipsis(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength)}...';
}

String initialsFromName(String name) {
  final parts = name.split(' ');
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  } else if (parts.isNotEmpty) {
    return parts[0][0].toUpperCase();
  }
  return '?';
}

// ID Generation
String generateProjectId() {
  final random = Random();
  return 'P${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}${random.nextInt(90) + 10}';
}

String generateLogId() {
  final random = Random();
  return 'L${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}${random.nextInt(90) + 10}';
}

String generateDeveloperId() {
  final random = Random();
  return 'D${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}${random.nextInt(90) + 10}';
}

// Number Formatting
String formatNumber(int number) {
  if (number >= 1000000) {
    return '${(number / 1000000).toStringAsFixed(1)}M';
  } else if (number >= 1000) {
    return '${(number / 1000).toStringAsFixed(1)}K';
  } else {
    return number.toString();
  }
}

String formatPercentage(double value) {
  return '${value.toStringAsFixed(1)}%';
}

// Color Helpers
Color darken(Color color, [double amount = .1]) {
  assert(amount >= 0 && amount <= 1);
  
  final hsl = HSLColor.fromColor(color);
  final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
  
  return hslDark.toColor();
}

Color lighten(Color color, [double amount = .1]) {
  assert(amount >= 0 && amount <= 1);
  
  final hsl = HSLColor.fromColor(color);
  final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
  
  return hslLight.toColor();
}

Color getContrastColor(Color color) {
  // Calculate the perceptive luminance (aka luma)
  final luma = ((0.299 * color.red) + (0.587 * color.green) + (0.114 * color.blue)) / 255;
  
  // Return black for bright colors, white for dark colors
  return luma > 0.5 ? Colors.black : Colors.white;
}

// Validation
bool isNumeric(String s) {
  if (s.isEmpty) return false;
  return double.tryParse(s) != null;
}

bool isValidUrl(String url) {
  try {
    Uri.parse(url);
    return true;
  } catch (_) {
    return false;
  }
}

// UI Helpers
void showSnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red : Colors.green,
      duration: const Duration(seconds: 2),
    ),
  );
}

Future<void> showLoadingDialog(BuildContext context, {String message = 'Loading...'}) async {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Text(message),
          ],
        ),
      );
    },
  );
}

Future<bool> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String content,
  String confirmText = 'Yes',
  String cancelText = 'No',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelText),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  
  return result ?? false;
}

// File Helpers
String getFileExtension(String fileName) {
  final index = fileName.lastIndexOf('.');
  if (index != -1 && index < fileName.length - 1) {
    return fileName.substring(index + 1).toLowerCase();
  }
  return '';
}

bool isImageFile(String fileName) {
  final ext = getFileExtension(fileName);
  return ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(ext);
}

bool isDocumentFile(String fileName) {
  final ext = getFileExtension(fileName);
  return ['pdf', 'doc', 'docx', 'txt', 'rtf'].contains(ext);
}

// Project Helpers
String getProjectStatusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'done':
    case 'completed':
      return '✓';
    case 'in progress':
      return '↻';
    case 'not started':
      return '○';
    case 'review':
      return '👁️';
    case 'testing':
      return '🔧';
    case 'on hold':
      return '⏸️';
    case 'cancelled':
      return '✗';
    default:
      return '?';
  }
}

Color getTeamColor(String team) {
  switch (team) {
    case 'Team Blue':
      return Colors.blue;
    case 'Team Green':
      return Colors.green;
    case 'Team Orange':
      return Colors.orange;
    case 'Team Purple':
      return Colors.purple;
    default:
      return Colors.grey;
  }
}