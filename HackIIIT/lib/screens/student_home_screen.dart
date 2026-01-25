import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import 'pass_request_screen.dart';
import 'profile_screen.dart';
import 'student_qr_screen.dart';
import 'visitor_dashboard_screen.dart';
import 'pass_history_screen.dart';

class StudentHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Current User
    // final user = Provider.of<User?>(context); // Removed old provider access
    // If you need the user, access it via AuthProvider:
    // final authProvider = Provider.of<AuthProvider>(context);
    // final user = authProvider.firebaseUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("Student Dashboard"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildOptionCard(
              context,
              "Apply for Out-Pass",
              Icons.add_location_alt,
              Colors.blue,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PassRequestScreen()),
              ),
            ),
            SizedBox(height: 16),
            _buildOptionCard(
              context,
              "View Active Pass (QR)",
              Icons.qr_code_2,
              Colors.green,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => StudentQrScreen()),
              ),
            ),
            SizedBox(height: 16),
            _buildOptionCard(
              context,
              "My Profile",
              Icons.person,
              Colors.orange,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen()),
              ),
            ),
            SizedBox(height: 16),
            _buildOptionCard(
              context,
              "Visitor Passes",
              Icons.people_alt,
              Colors.purple,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VisitorDashboardScreen()),
              ),
            ),
            SizedBox(height: 16),
            _buildOptionCard(
              context,
              "Ticket History",
              Icons.history,
              Colors.teal,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PassHistoryScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: color),
              SizedBox(width: 20),
              Text(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
