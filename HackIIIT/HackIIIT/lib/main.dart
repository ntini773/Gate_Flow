import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'models/user_model.dart';
import 'screens/login_screen.dart';
import 'screens/student_qr_screen.dart';
import 'screens/guard_scanner_screen.dart';
import 'screens/student_home_screen.dart';
import 'firebase_options.dart';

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
          if (userModel.role == 'student') {
            return StudentHomeScreen(); 
          } else {
            // Simplify: Guard selects location? Or separate logins?
            // For now, let's hardcode a selection or default to Hostel for demo
            return GuardDashboard();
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
  const GuardDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Guard Dashboard"),
        actions: [
          IconButton(
            onPressed: () => AuthService().signOut(), 
            icon: const Icon(Icons.logout)
          )
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Select Checkpoint',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              _buildCheckpointCard(
                context,
                'Hostel Checkpoint',
                'Verify student, laptop & manage returns',
                Icons.home,
                Colors.blue,
                () => Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (_) => GuardScannerScreen(location: 'hostel')
                  )
                ),
              ),
              const SizedBox(height: 20),
              _buildCheckpointCard(
                context,
                'Exit Gate Checkpoint',
                'Log exits & manage visitor entry/exit',
                Icons.exit_to_app,
                Colors.green,
                () => Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (_) => GuardScannerScreen(location: 'exit_gate')
                  )
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckpointCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
