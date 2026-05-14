import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/database_service.dart';
import 'pages/role_selection_page.dart';
import 'pages/teacher_dashboard.dart';
import 'pages/student_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await DatabaseService.init();
  
  // Initialize sample data
  await DatabaseService.initializeSampleData();
  
  // Check if user is already logged in
  final currentUser = await DatabaseService.getCurrentUser();
  
  String initialRoute = '/role-selection';
  if (currentUser != null) {
    if (currentUser.role == 'teacher') {
      initialRoute = '/teacher-dashboard';
    } else if (currentUser.role == 'student') {
      initialRoute = '/student-dashboard';
    }
  }
  
  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini LMS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialRoute: initialRoute,
      routes: {
        '/role-selection': (context) => const RoleSelectionPage(),
        '/teacher-dashboard': (context) => const TeacherDashboard(),
        '/student-dashboard': (context) => const StudentDashboard(),
      },
    );
  }
}
