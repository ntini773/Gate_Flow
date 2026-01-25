import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'pass_request_screen.dart';
import 'profile_screen.dart';
import 'student_qr_screen.dart';
import 'visitor_dashboard_screen.dart';
import 'pass_history_screen.dart';

class StudentHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.userModel;
    
    // Greeting Logic
    final hour = DateTime.now().hour;
    String greeting = "Welcome";
    if (hour < 12) greeting = "Good Morning";
    else if (hour < 17) greeting = "Good Afternoon";
    else greeting = "Good Evening";

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // 1. Sunset App Bar
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.sunsetGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 60),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.accentSecondary, // Ring border
                            ),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.white,
                              backgroundImage: (user != null && user.photoUrl.isNotEmpty) 
                                  ? NetworkImage(user.photoUrl) 
                                  : null,
                              child: (user == null || user.photoUrl.isEmpty) 
                                  ? Icon(Icons.person, size: 30, color: AppTheme.primaryDark)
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
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  user?.name ?? "Student",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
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
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 2. Dashboard Grid
          SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              delegate: SliverChildListDelegate([
                _buildAnimatedCard(
                  context, 0,
                  "Request Pass",
                  "Apply for leave",
                  Icons.add_location_alt,
                  Colors.blueAccent,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => PassRequestScreen())),
                ),
                _buildAnimatedCard(
                  context, 1,
                  "My QR Code",
                  "Show at gate",
                  Icons.qr_code_2,
                  Colors.green,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudentQrScreen())),
                ),
                _buildAnimatedCard(
                  context, 2,
                  "Visitor Pass",
                  "Invite guests",
                  Icons.people_alt,
                  Colors.orangeAccent,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => VisitorDashboardScreen())),
                ),
                _buildAnimatedCard(
                  context, 3,
                  "History",
                  "Past records",
                  Icons.history,
                  Colors.teal,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => PassHistoryScreen())),
                ),
                _buildAnimatedCard(
                  context, 4,
                  "Profile",
                  "View details",
                  Icons.person,
                  Colors.purple,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen())),
                ),
              ]),
            ),
          ),
          
          // 3. Bottom Spacer
          SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  Widget _buildAnimatedCard(
    BuildContext context,
    int index,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    // Simple staggered animation using TweenAnimationBuilder
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500),
      curve: Interval(index * 0.1, 1.0, curve: Curves.easeOut),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryDark.withOpacity(0.08),
                blurRadius: 15,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 30),
                ),
                SizedBox(height: 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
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
