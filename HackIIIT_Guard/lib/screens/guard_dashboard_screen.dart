import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Added
 
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'guard_scanner_screen.dart';
import 'guard_profile_screen.dart';
import 'guard_history_screen.dart'; // Added // Added

class GuardDashboardScreen extends StatelessWidget {
  final DatabaseService _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.userModel;
    final firebaseUser = authProvider.firebaseUser;

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA), // Light grey background
      body: Column(
        children: [
          _buildHeader(context, user?.name ?? "Security Officer", firebaseUser?.uid),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 32, 24, 100), // Increased top padding for gap
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildActionGrid(context, firebaseUser),
                  SizedBox(height: 30),
                  _buildRecentScansSection(context, firebaseUser?.uid),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String guardName, String? uid) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 60, 24, 50), // Added bottom padding to overlap cards
      decoration: BoxDecoration(
        color: Color(0xFF2E1C59), // Deep Purple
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
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardProfileScreen())),
            child: Container(
              padding: EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.greenAccent, width: 2),
              ),
              child: CircleAvatar(
                radius: 28,
                backgroundColor: Colors.amber[100],
                child: Icon(Icons.security, color: Colors.amber[800], size: 28),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Security Officer",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                Text(
                  guardName, // Dynamic Guard Name
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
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

  Widget _buildActionGrid(BuildContext context, User? firebaseUser) {
    // Overlapping visual effect using Transform.translate if needed, or just layout
    // The mockup shows cards overlapping the header slightly. 
    // For simplicity, we'll keep it standard initially, or add negative margin.
    return GridView.count(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
        children: [
          _buildActionCard(
            context,
            "Hostel\nMode",
            Icons.apartment, // Hostel icon
            Color(0xFFE3F2FD), // Light Blue bg
            Color(0xFF1E88E5), // Blue icon
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'hostel'))),
          ),
          _buildActionCard(
            context,
            "Main Gate\nMode",
            Icons.school, // Cap/Student icon
            Color(0xFFF3E5F5), // Light Purple bg
            Color(0xFF8E24AA), // Purple icon
             () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'main_gate'))),
          ),
          _buildActionCard(
            context,
            "Scan\nVisitor",
            Icons.qr_code_scanner, 
            Color(0xFFFFF3E0), // Light Orange bg
            Color(0xFFFF6F00), // Orange icon
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardScannerScreen(location: 'main_gate', scanMode: 'visitor'))),
          ),
          _buildActionCard(
            context,
            "History\nLog",
            Icons.history, 
            Color(0xFFE0F2F1), // Light Teal bg
            Color(0xFF00897B), // Teal icon
            () {
               if (firebaseUser?.uid != null) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => GuardHistoryScreen(guardId: firebaseUser!.uid)));
               }
            }, 
          ),
        ],
      );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color bgColor, Color iconColor, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias, // Important for ripple to respect border
        child: InkWell(
          onTap: onTap,
          splashColor: iconColor.withOpacity(0.1), // Subtle splash
          highlightColor: iconColor.withOpacity(0.05), // Subtle highlight
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 30),
                ),
                SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentScansSection(BuildContext context, String? guardId) {
    if (guardId == null) return SizedBox.shrink();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "RECENT SCANS",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
                letterSpacing: 1.0,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuardHistoryScreen(guardId: guardId))),
              child: Text("View All", style: TextStyle(color: Color(0xFF2E1C59))),
            ),
          ],
        ),
        SizedBox(height: 10),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _db.getGuardLogs(guardId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              print("Firestore Query Error: ${snapshot.error}");
              return Text("Error: ${snapshot.error}", style: TextStyle(color: Colors.red));
            }
            if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
            
            final logs = snapshot.data!;
            if (logs.isEmpty) {
              return Center(child: Text("No recent activity.", style: TextStyle(color: Colors.grey)));
            }

            return Column(
              children: logs.take(3).map((log) => _buildLogCard(log)).toList(), // Limit to 3
            );
          },
        ),
      ],
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    String type = log['type'] ?? 'unknown';
    String description = log['description'] ?? 'Activity';
    Timestamp? ts = log['timestamp'];
    String timeStr = ts != null ? _formatTimeAgo(ts.toDate()) : 'Unknown time';
    
    IconData icon;
    Color iconBg;
    Color iconColor;
    String statusLabel = "LOGGED";
    Color statusColor = Colors.grey;

    if (type == 'visitor') {
      icon = Icons.qr_code_2;
      iconBg = Colors.blue[50]!;
      iconColor = Colors.blue;
      statusLabel = "VALID";
      statusColor = Colors.green;
    } else {
      icon = Icons.school;
      iconBg = Colors.purple[50]!;
      iconColor = Colors.purple;
      statusLabel = "LOGGED";
      statusColor = Colors.grey;
    }

    if (description.contains("Invalid") || description.contains("Denied")) {
       icon = Icons.warning;
       iconBg = Colors.orange[50]!;
       iconColor = Colors.orange;
       statusLabel = "DENIED";
       statusColor = Colors.red;
    }

    String name = log['name'] ?? '';
    String rollNo = log['rollNo'] ?? '';
    
    // Construct Main Title
    String titleText = description;
    if (name.isNotEmpty) {
      if (type == 'visitor') {
        titleText = "$name (Visitor)";
      } else {
        titleText = "$name (${rollNo.isNotEmpty ? rollNo : 'Student'})";
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                SizedBox(height: 4),
                // Subtitle with Action Description and Time
                Row(
                  children: [
                    if (name.isNotEmpty) 
                      Expanded(child: Text(description, style: TextStyle(fontSize: 12, color: Colors.grey[700]), overflow: TextOverflow.ellipsis)),
                    if (name.isNotEmpty) SizedBox(width: 8),
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return "${diff.inDays} days ago";
    if (diff.inHours > 0) return "${diff.inHours} hours ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes} mins ago";
    return "Just now";
  }
}
