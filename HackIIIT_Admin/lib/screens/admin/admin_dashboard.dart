import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import 'user_management_screen.dart';
import 'ticket_analytics_screen.dart';
import 'add_user_screen.dart';
import 'active_tickets_screen.dart';

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text("Admin Dashboard"),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.primaryGradient)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // 1. User Management (Existing)
            _buildAdminCard(
              context,
              title: "User Management",
              subtitle: "Manage Students & Guards",
              icon: Icons.people_alt,
              color: Colors.blue,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserManagementScreen())),
            ),
            SizedBox(height: 16),
            
             // 2. Add User (New Separate Section)
            _buildAdminCard(
              context,
              title: "Add New User",
              subtitle: "Register Student, Guard, or Admin",
              icon: Icons.person_add,
              color: Colors.green,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddUserScreen())),
            ),
            SizedBox(height: 16),

            // 3. Active Tickets (New Specific Section)
            _buildAdminCard(
              context,
              title: "Unclosed Tickets",
              subtitle: "View Active / Departed Tickets",
              icon: Icons.confirmation_number_outlined, // Changed icon slightly
              color: Colors.orange,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActiveTicketsScreen())),
            ),
            SizedBox(height: 16),

            // 4. Ticket Analytics (Existing - kept for charts/history)
            _buildAdminCard(
              context,
              title: "Ticket Analytics",
              subtitle: "Stats, Charts & History",
              icon: Icons.analytics,
              color: Colors.purple,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketAnalyticsScreen())),
            ),
            SizedBox(height: 40),

            // Logout Button (User Request)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => authProvider.signOut(),
                icon: Icon(Icons.logout, color: Colors.red),
                label: Text("LOGOUT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.red, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight
            )
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle
                ),
                child: Icon(icon, color: Colors.white, size: 32),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.white70)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}
