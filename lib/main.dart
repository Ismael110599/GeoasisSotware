import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'services/auth_service.dart';
import 'utils/app_router.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services and attempt auto-login
  final authService = AuthService();
  await authService.tryAutoLogin();

  final appRouter = AppRouter(authService);

  runApp(GeoAssistApp(authService: authService, appRouter: appRouter));
}

class GeoAssistApp extends StatelessWidget {
  final AuthService authService;
  final AppRouter appRouter;

  const GeoAssistApp(
      {super.key, required this.authService, required this.appRouter});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: authService,
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,

        // Material Design 3 Theme
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,

        // Navigation Configuration with GoRouter
        routerConfig: appRouter.router,

        // App-wide configurations
        builder: (context, child) {
          return MediaQuery(
            // Prevent font scaling from system settings to maintain UI consistency
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
