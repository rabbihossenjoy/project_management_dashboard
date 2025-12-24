import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'package:project_management_dashboard/screens/login_screen.dart';
import 'package:project_management_dashboard/services/auth_service.dart';
import 'package:project_management_dashboard/services/google_sheets_service.dart';
import 'package:project_management_dashboard/utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => GoogleSheetsService()),
      ],
      child: MaterialApp(
        title: dotenv.get('APP_NAME', fallback: 'Project Management Dashboard'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const LoginScreen(),
      ),
    );
  }
}
