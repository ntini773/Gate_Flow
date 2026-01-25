import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'models/user_model.dart';
import 'screens/login_screen.dart';
import 'screens/guard_scanner_screen.dart';
import 'firebase_options.dart';
// import 'firebase_options.dart';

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
        StreamProvider<User?>(
          create: (_) => AuthService().user, 
          initialData: null
        ),
      ],
      child: MaterialApp(
        title: 'Out-Pass App',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<User?>(context);
    
    if (user == null) {
      return LoginScreen();
    }

    // Determine Role
    return FutureBuilder<UserModel?>(
      future: DatabaseService().getUser(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        
        if (snapshot.hasData) {
          final userModel = snapshot.data!;
          if (userModel.role == 'guard') {
            return GuardDashboard();
          } else {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Access Denied: This app is for Guards only."),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => AuthService().signOut(),
                      child: Text("Logout"),
                    ),
                  ],
                ),
              ),
            );
          }
        }
        
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("User data not found (Profile missing in Firestore)"),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => AuthService().signOut(),
                child: Text("Logout"),
              ),
            ],
          ),
        );
      },
    );
  }
}

class GuardDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Guard Dashboard"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'hostel'))),
              child: Text("Hostel Mode"),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'main_gate'))),
              child: Text("Main Gate Mode (Student)"),
            ),
            SizedBox(height: 20),
             Divider(),
            SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), // Highlight visitor action
              onPressed: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'main_gate', scanMode: 'visitor'))
              ),
              child: Text("Scan Visitor Pass"),
            ),
            SizedBox(height: 40),
            TextButton.icon(
              onPressed: () => AuthService().signOut(),
              icon: Icon(Icons.logout, color: Colors.red),
              label: Text("Logout", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}

