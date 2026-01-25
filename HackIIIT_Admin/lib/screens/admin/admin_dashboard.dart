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
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.userModel;

    return Scaffold(
      backgroundColor: Color(0xFFF5F5FA), // Light grey background
      body: Stack(
        children: [
          // 1. Purple Header Background
          Container(
            height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2C1F63), Color(0xFF4B39A0)], // Deep Purple to Lighter
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  // 2. Profile Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        backgroundImage: (user?.photoUrl.isNotEmpty ?? false) ? NetworkImage(user!.photoUrl) : null,
                        child: (user?.photoUrl.isEmpty ?? true) 
                           ? Text(user?.name.isNotEmpty == true ? user!.name[0] : "A", style: TextStyle(color: Colors.white, fontSize: 24))
                           : null,
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Good Afternoon,", style: TextStyle(color: Colors.white70, fontSize: 14)),
                            Text(user?.name ?? "Admin", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
                          child: Icon(Icons.logout, color: Colors.white, size: 20),
                        ),
                        onPressed: () => authProvider.signOut(),
                      )
                    ],
                  ),
                  
                  SizedBox(height: 30),

                  // 3. Grid Menu
                  Expanded(
                     child: GridView.count(
                       crossAxisCount: 2,
                       crossAxisSpacing: 16,
                       mainAxisSpacing: 16,
                       childAspectRatio: 0.85, // Adjust for card height
                       children: [
                         _buildModernCard(
                           context, 
                           title: "User\nManagement", 
                           subtitle: "Students & Guards", 
                           icon: Icons.people_alt_rounded, 
                           color: Color(0xFFE0E0FF), 
                           iconColor: Color(0xFF5C5CFF),
                           onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserManagementScreen()))
                         ),
                         _buildModernCard(
                           context, 
                           title: "Add\nUser", 
                           subtitle: "Register New", 
                           icon: Icons.person_add_rounded, 
                           color: Color(0xFFE0F7FA), 
                           iconColor: Color(0xFF00ACC1),
                           onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddUserScreen()))
                         ),
                         _buildModernCard(
                           context, 
                           title: "Active\nTickets", 
                           subtitle: "Unclosed Passes", 
                           icon: Icons.confirmation_number_rounded, 
                           color: Color(0xFFFFF3E0), 
                           iconColor: Color(0xFFFF9800),
                           onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActiveTicketsScreen()))
                         ),
                         _buildModernCard(
                           context, 
                           title: "Ticket\nAnalytics", 
                           subtitle: "Stats & History", 
                           icon: Icons.analytics_rounded, 
                           color: Color(0xFFF3E5F5), 
                           iconColor: Color(0xFF9C27B0),
                           onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketAnalyticsScreen()))
                         ),
                       ],
                     ),
                  ),
                  
                  // 4. Logout Button (Bottom) - Keeping as requested previously
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        surfaceTintColor: Colors.white,
                        elevation: 4,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => authProvider.signOut(),
                      child: Text("LOGOUT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                Spacer(),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2D2D),
                    height: 1.2
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
