import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../models/visitor_pass_model.dart';
import '../theme/app_theme.dart';
import 'pass_request_screen.dart';
import 'profile_screen.dart';
import 'student_qr_screen.dart';
import 'visitor_dashboard_screen.dart';
import 'pass_history_screen.dart';
import 'visitor_detail_screen.dart';

class StudentHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.userModel;
    final firebaseUser = authProvider.firebaseUser;

    // Greeting Logic
    final hour = DateTime.now().hour;
    String greeting = "Welcome";
    if (hour < 12) greeting = "Good Morning";
    else if (hour < 17) greeting = "Good Afternoon";
    else greeting = "Good Evening";

    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context, user?.name ?? "Student", greeting, user?.photoUrl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildActionGrid(context),
                  SizedBox(height: 24),
                  _buildProfileSection(context),
                  SizedBox(height: 30),
                  _buildUpcomingVisitors(context, firebaseUser?.uid),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String userName, String greeting, String? photoUrl) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 60, 24, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E1C59), Color(0xFF533394)], // Deep Purple/Blue gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.greenAccent, width: 2), // Status indicator ring
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: Colors.white,
              backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                  ? NetworkImage(photoUrl)
                  : null,
              child: (photoUrl == null || photoUrl.isEmpty)
                  ? Icon(Icons.person, size: 32, color: Color(0xFF2E1C59))
                  : null,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$greeting,",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                Text(
                  userName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(Icons.logout, color: Colors.white),
              onPressed: () => AuthService().signOut(),
              tooltip: "Logout",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 0.9, // Adjust for card height
      children: [
        _buildActionCard(
          context,
          "Request Pass",
          "Apply for gate leave",
          Icons.location_on,
          Colors.blueAccent,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => PassRequestScreen())),
        ),
        _buildActionCard(
          context,
          "My QR Code",
          "Scan at entrance",
          Icons.qr_code_2,
          Colors.green,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudentQrScreen())),
        ),
        _buildActionCard(
          context,
          "Visitor Pass",
          "Invite guests",
          Icons.people_alt,
          Colors.orangeAccent,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => VisitorDashboardScreen())),
        ),
        _buildActionCard(
          context,
          "History",
          "Past activity logs",
          Icons.history,
          Colors.teal,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => PassHistoryScreen())),
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: color.withOpacity(0.1),
          highlightColor: color.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                Spacer(),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person, color: Colors.purple, size: 24),
          ),
          title: Text(
            "Profile",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          subtitle: Text(
            "Manage account & settings",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen())),
        ),
      ),
    );
  }

  Widget _buildUpcomingVisitors(BuildContext context, String? userId) {
    if (userId == null) return SizedBox.shrink();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "UPCOMING VISITORS",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
                letterSpacing: 1.0,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VisitorDashboardScreen())),
              child: Text("View All", style: TextStyle(color: Color(0xFF533394))),
            ),
          ],
        ),
        SizedBox(height: 10),
        StreamBuilder<List<VisitorPassModel>>(
          stream: DatabaseService().getUserVisitorPasses(userId),
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text("Error loading visitors");
            if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

            final passes = snapshot.data!;
            // Filter: Created or Checked In (active passes)
            final activePasses = passes.where((p) => p.status == 'created' || p.status == 'checked_in').take(3).toList();

            if (activePasses.isEmpty) {
              return Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Text(
                    "No upcoming visitors",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              );
            }

            return Column(
              children: activePasses.map((pass) => _buildVisitorCard(context, pass)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildVisitorCard(BuildContext context, VisitorPassModel pass) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material( // For ripple effect
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
           onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VisitorDetailScreen(pass: pass))),
           splashColor: Colors.purple.withOpacity(0.1),
           highlightColor: Colors.purple.withOpacity(0.05),
           child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      pass.visitorName.isNotEmpty ? pass.visitorName[0].toUpperCase() : "?",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pass.visitorName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Visit • ${DateFormat('h:mm a Today').format(pass.plannedEntryTime.toDate())}", // Simplified date for now
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(pass.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pass.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(pass.status),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'created': return Colors.orange;
      case 'checked_in': return Colors.green;
      case 'approved': return Colors.green; // Assuming 'approved' might be a state
      default: return Colors.grey;
    }
  }
}
