import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/student_home_screen.dart';
import 'widgets/splash_screen.dart';
import 'widgets/error_screen.dart';
import 'firebase_options.dart';

import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
        title: 'Out-Pass App',
        theme: AppTheme.lightTheme,
        home: AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Listen to AuthProvider state
    final authProvider = Provider.of<AppAuthProvider>(context);

    if (authProvider.status == AuthStatus.initial) {
      return SplashScreen();
    }

    if (authProvider.status == AuthStatus.unauthenticated) {
      return LoginScreen();
    }

    if (authProvider.status == AuthStatus.authenticated) {
      final user = authProvider.userModel;
      
      // Safety check just in case
      if (user == null) {
         return ErrorScreen(
          title: "Profile Error",
          message: "Authenticated but no profile found.",
          onRetry: () => authProvider.signOut(), // Or a retry mechanism
          retryText: "Logout",
        );
      }

      if (user.role == 'student') {
        return StudentHomeScreen();
      } else {
        return ErrorScreen(
          title: "Access Denied",
          message: "This app is for Students only.",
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

    // Default error catch-all
    return ErrorScreen(
      message: authProvider.errorMessage ?? "An unexpected authentication state occurred.",
      onRetry: () => authProvider.signOut(),
      retryText: "Reset",
    );
  }
}
