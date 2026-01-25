import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;
  final String title;

  const AuthBackground({Key? key, required this.child, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Gradient Background
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.sunsetGradient,
            ),
          ),
          
          // 2. Abstract Shapes (Circles)
          Positioned(
            top: -50,
            left: -50,
            child: _buildCircle(200, AppTheme.accentPrimary.withOpacity(0.15)),
          ),
          Positioned(
            top: 100,
            right: -30,
            child: _buildCircle(150, AppTheme.accentSecondary.withOpacity(0.15)),
          ),
          Positioned(
            bottom: -50,
            right: -10,
            child: _buildCircle(250, AppTheme.primaryLight.withOpacity(0.2)),
          ),
           Positioned(
            bottom: 150,
            left: 20,
            child: _buildCircle(100, Colors.white.withOpacity(0.05)),
          ),

          // 3. Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon/Logo
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                           BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
                        ]
                      ),
                      child: Icon(Icons.school, size: 50, color: AppTheme.accentPrimary),
                    ),
                    SizedBox(height: 20),
                    
                    // App Title
                    Text(
                      "HackIIIT Campus",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                        shadows: [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))]
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 40),

                    // Main Card Content
                    child,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
