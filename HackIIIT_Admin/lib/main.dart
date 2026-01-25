import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';

import 'widgets/splash_screen.dart';
import 'widgets/error_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'firebase_options.dart';

import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppAuthProvider>(
          create: (_) => AppAuthProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Admin App',
        theme: AppTheme.lightTheme,
        home: AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);

    if (authProvider.status == AuthStatus.initial) {
      return SplashScreen();
    }

    if (authProvider.status == AuthStatus.unauthenticated) {
      return LoginScreen();
    }

    if (authProvider.status == AuthStatus.authenticated) {
      final user = authProvider.userModel;

      if (user == null) {
         return ErrorScreen(
          title: "Profile Error",
          message: "Authenticated but no profile found.",
          onRetry: () => authProvider.signOut(),
          retryText: "Logout",
        );
      }

      if (user.role == 'admin') {
        return AdminDashboard();
      } else {
        return ErrorScreen(
          title: "Access Denied",
          message: "Only Admins can access this portal.\nYour role is: ${user.role}",
          onRetry: () => authProvider.signOut(),
          retryText: "Logout",
        );
      }
    }
    
    // Handle checking/error states
    if (authProvider.status == AuthStatus.unknown) {
        return ErrorScreen(
          title: "User Not Found",
          message: authProvider.errorMessage ?? "Profile missing.",
          onRetry: () => authProvider.signOut(),
          retryText: "Logout",
        );
    }

    return ErrorScreen(
      message: authProvider.errorMessage ?? "An unexpected authentication state occurred.",
      onRetry: () => authProvider.signOut(),
      retryText: "Reset",
    );
  }
}

// Guard Dashboard removed as this is Admin Portal


