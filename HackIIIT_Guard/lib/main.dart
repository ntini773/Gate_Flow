import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/guard_scanner_screen.dart';
import 'screens/guard_dashboard_screen.dart'; // Added
import 'widgets/splash_screen.dart';
import 'widgets/error_screen.dart';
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
        title: 'Guard App',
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

      if (user.role == 'guard') {
        return GuardDashboardScreen();
      } else {
        return ErrorScreen(
          title: "Access Denied",
          message: "This app is for Guards only.",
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

class GuardDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text("Guard Dashboard"),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.sunsetGradient)),
        elevation: 4,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.backgroundLight, Colors.white]
            ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDashboardButton(
                  context, 
                  "Hostel Mode", 
                  Icons.apartment, 
                  AppTheme.primaryDark,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'hostel')))
                ),
                SizedBox(height: 20),
  
                _buildDashboardButton(
                  context, 
                  "Main Gate Mode (Student)", 
                  Icons.school, 
                  AppTheme.primaryLight,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'main_gate')))
                ),
                SizedBox(height: 20),
                 Divider(thickness: 1, color: Colors.grey[300]),
                SizedBox(height: 10),
                _buildDashboardButton(
                  context, 
                  "Scan Visitor Pass", 
                  Icons.person_pin_circle, 
                  AppTheme.accentSecondary,
                  () => Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'main_gate', scanMode: 'visitor'))
                  )
                ),
              SizedBox(height: 40),
              
              OutlinedButton.icon(
                onPressed: () => authProvider.signOut(),
                icon: Icon(Icons.logout, color: Colors.red),
                label: Text("Logout", style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  side: BorderSide(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
  
  Widget _buildDashboardButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onPressed) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        shadowColor: color.withOpacity(0.4),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 28),
      label: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
    );
  }
}


