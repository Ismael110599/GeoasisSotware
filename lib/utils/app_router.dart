import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/app_constants.dart';
import '../models/evento_model.dart';
import '../screens/available_events_screen.dart';
import '../screens/create_event_screen.dart';
import '../screens/create_professor_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/location_picker_screen.dart';
import '../screens/login_screen.dart';
import '../screens/map_view/map_view_screen.dart';
import '../screens/professor_management_screen.dart';
import '../screens/register_screen.dart';
import '../screens/student_dashboard_screen.dart';
import '../services/storage_service.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppConstants.loginRoute,
    routes: [
      GoRoute(
        path: AppConstants.loginRoute,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.registerRoute,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppConstants.dashboardRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return DashboardScreen(
            userName: extra?['userName'] ?? 'Usuario',
          );
        },
      ),
      GoRoute(
        path: AppConstants.studentDashboardRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return StudentDashboardScreen(
            userName: extra?['userName'] ?? 'Usuario',
          );
        },
      ),
      GoRoute(
        path: AppConstants.mapViewRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return MapViewScreen(
            isAdminMode: extra?['isAdminMode'] ?? false,
            userName: extra?['userName'] ?? 'Usuario',
            eventoId: extra?['eventoId'],
            isStudentMode: extra?['isStudentMode'] ?? false,
          );
        },
      ),
      GoRoute(
        path: AppConstants.createProfessorRoute,
        builder: (context, state) => const CreateProfessorScreen(),
      ),
      GoRoute(
        path: AppConstants.professorManagementRoute,
        builder: (context, state) => const ProfessorManagementScreen(),
      ),
      GoRoute(
        path: AppConstants.availableEventsRoute,
        builder: (context, state) => const AvailableEventsScreen(),
      ),
      GoRoute(
        path: AppConstants.createEventRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CreateEventScreen(
            editEvent: extra?['editEvent'] as Evento?,
          );
        },
      ),
      GoRoute(
        path: AppConstants.locationPickerRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return LocationPickerScreen(
            initialLatitude: extra?['initialLatitude'] ?? -0.1805,
            initialLongitude: extra?['initialLongitude'] ?? -78.4680,
            initialRange: extra?['initialRange'] ?? 100.0,
            initialLocationName:
                extra?['initialLocationName'] ?? 'UIDE Campus Principal',
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Página no encontrada: \${state.error}',
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppConstants.loginRoute),
              child: const Text('Ir al Login'),
            ),
          ],
        ),
      ),
    ),
  );

  static Future<void> navigateByRole(BuildContext context, String userRole, String userName) async {
    final storageService = StorageService();
    final token = await storageService.getToken();

    if (token == null) {
      context.go(AppConstants.loginRoute);
      return;
    }

    switch (userRole) {
      case AppConstants.adminRole:
      case AppConstants.docenteRole:
        context.go(AppConstants.dashboardRoute, extra: {'userName': userName});
        break;
      case AppConstants.estudianteRole:
        context.go(AppConstants.studentDashboardRoute, extra: {'userName': userName});
        break;
      default:
        context.go(AppConstants.loginRoute);
    }
  }

  static Future<void> logout(BuildContext context) async {
    final storageService = StorageService();
    await storageService.clearAll();
    context.go(AppConstants.loginRoute);
  }
}