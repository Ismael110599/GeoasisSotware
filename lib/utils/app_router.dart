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
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AppRouter {
  final AuthService authService;
  final StorageService _storageService = StorageService();
  late final GoRouter router;

  AppRouter(this.authService) {
    router = GoRouter(
      navigatorKey: GlobalKey<NavigatorState>(),
      initialLocation: AppConstants.loginRoute,
      refreshListenable: authService,
      redirect: (BuildContext context, GoRouterState state) async {
        final bool loggedIn = authService.isAuthenticated;
        final String location = state.matchedLocation;

        final isPublicRoute =
            location == AppConstants.loginRoute || location == AppConstants.registerRoute;

        if (!loggedIn && !isPublicRoute) {
          return AppConstants.loginRoute;
        }

        if (loggedIn && isPublicRoute) {
          final userRole = await _storageService.getUserRole();
          switch (userRole) {
            case AppConstants.adminRole:
            case AppConstants.docenteRole:
              return AppConstants.dashboardRoute;
            case AppConstants.estudianteRole:
              return AppConstants.studentDashboardRoute;
            default:
              return AppConstants.loginRoute;
          }
        }

        return null;
      },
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
                'Página no encontrada: ${state.error}',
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
  }
}