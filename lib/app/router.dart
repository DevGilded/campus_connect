import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/students/presentation/providers/student_provider.dart';
import '../features/students/presentation/screens/student_detail_screen.dart';
import '../features/students/presentation/screens/student_form_screen.dart';
import '../features/students/presentation/screens/student_list_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(
    authProvider.select((state) => state.isAuthenticated),
  );

  return GoRouter(
    initialLocation: isAuthenticated ? '/students' : '/login',
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      if (!isAuthenticated && !loggingIn) return '/login';
      if (isAuthenticated && loggingIn) return '/students';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/students',
        builder: (_, __) => const StudentListScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (_, __) => const StudentFormScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (ctx, state) {
              final id = int.parse(state.pathParameters['id']!);
              return StudentDetailScreen(studentId: id);
            },
            routes: [
              GoRoute(
                path: 'edit',
                builder: (ctx, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  final student = ProviderScope.containerOf(ctx)
                      .read(studentListProvider)
                      .students
                      .firstWhere((s) => s.id == id);
                  return StudentFormScreen(student: student);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
