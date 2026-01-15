import 'package:flutter/material.dart';
import 'package:hrm/pages/ProjectTaskPage.dart';
import 'package:hrm/pages/TaskCalendarPage.dart';
import 'package:hrm/pages/trainingManagementPage.dart';
import 'package:hrm/pages/DepartmentsPage.dart';
import 'package:hrm/pages/AllTeamsPage.dart';
import "package:provider/provider.dart";
import 'settings_provider.dart';
import 'pages/loginPage.dart';
import 'pages/dashboardPage.dart';
import 'pages/employeeListPage.dart';
import 'pages/SkillsManagementPage.dart';
import 'pages/leaveRequestPage.dart';
import 'pages/teamManagementPage.dart';
import 'pages/documentsManagementPage.dart';
import 'pages/leaveApprovalPage.dart';
import 'pages/adminDashboardPage.dart';
import 'pages/SettingsPage.dart';
import 'pages/registerPage.dart';
import 'pages/RegistrationApprovalPage.dart';
import 'app_theme.dart'; // Import the new theme file

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SettingsProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, child) {
        return MaterialApp(
          title: 'HR Management System',
          theme: AppTheme.lightTheme, // Set light theme as default
          darkTheme: AppTheme.darkTheme, // Use the new dark theme
          themeMode: settings.themeMode,

          initialRoute: '/login',
          routes: {
            // Routes that DON'T require arguments
            '/login': (context) => const LoginPage(),
            '/register': (context) => const RegisterPage(),
            '/leave_approval': (context) => const LeaveApprovalPage(),
            '/registration_approval': (context) =>
            const RegistrationApprovalPage(),
            '/settings': (context) => const SettingsPage(),
            '/departments': (context) => const DepartmentsPage(isAdmin: true),
            '/all_teams': (context) => const AllTeamsPage(isAdmin: true),
          },
          onGenerateRoute: (settings) {
            // --- Handle routes that REQUIRE arguments ---
            final arguments = settings.arguments;

            if (settings.name == '/dashboard') {
              final args = arguments as Map<String, dynamic>;
              return MaterialPageRoute(builder: (context) => DashboardPage(user: args));
            } else if (settings.name == '/admin_dashboard') {
              final args = arguments as Map<String, dynamic>;
              return MaterialPageRoute(builder: (context) => AdminDashboardPage(user: args));
            } else if (settings.name == '/documentsManagementPage') {
              final args = arguments as Map<String, dynamic>;
              return MaterialPageRoute(builder: (context) => DocumentManagementPage(employeeId: args['employeeId']));
            } else if (settings.name == '/teams') {
              final args = arguments as Map<String, dynamic>;
              return MaterialPageRoute(builder: (context) => TeamManagementPage(employeeId: args['employeeId'], userRole: args['userRole']));
            } else if (settings.name == '/leave_request') {
              final employeeId = arguments as int;
              return MaterialPageRoute(builder: (context) => LeaveRequestPage(employeeId: employeeId));
            } else if (settings.name == '/SkillsManagementPage') {
              final args = arguments as Map<String, dynamic>;
              return MaterialPageRoute(builder: (context) => SkillsManagementPage(employeeId: args['employeeId']));
            } else if (settings.name == '/trainingManagementPage') {
              final args = arguments as Map<String, dynamic>;
              return MaterialPageRoute(builder: (context) => TrainingManagementPage(employeeId: args['employeeId']));
            } else if (settings.name == '/tasks') {
              final employeeId = arguments as int;
              return MaterialPageRoute(builder: (context) => TaskCalendarPage(userId: employeeId));
            } else if (settings.name == '/projects') {
              final args = arguments as Map<String, dynamic>;
              return MaterialPageRoute(builder: (context) => ProjectTaskPage(userId: args['userId'], userRole: args['userRole']));
            }

            return null;
          },

          home: const LoginPage(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
