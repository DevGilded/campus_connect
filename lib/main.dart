import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/students/data/models/student_model.dart';
import 'features/students/domain/entities/student.dart';
import 'features/students/presentation/screens/student_detail_screen.dart';
import 'features/students/presentation/screens/student_form_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(StudentModelAdapter());
  await Hive.openBox<StudentModel>('students_cache');

  runApp(const ProviderScope(child: CampusConnectApp()));
}

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'CampusConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (ctx) => const SplashScreen(),
        '/login': (ctx) => const LoginScreen(),
        '/register': (ctx) => const RegisterScreen(),
        '/home': (ctx) => const HomeScreen(),
        '/profile': (ctx) => const ProfileScreen(),
        '/students/create': (ctx) => const StudentFormScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/students/detail') {
          final id = settings.arguments as int;
          return MaterialPageRoute(
            builder: (_) => StudentDetailScreen(studentId: id),
          );
        }
        if (settings.name == '/students/edit') {
          final student = settings.arguments as Student;
          return MaterialPageRoute(
            builder: (_) => StudentFormScreen(student: student),
          );
        }
        return null;
      },
    );
  }
}

