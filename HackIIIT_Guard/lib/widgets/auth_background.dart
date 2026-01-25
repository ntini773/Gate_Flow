
import 'package:flutter/material.dart';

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
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF6E45E2), // Deep Purple
                  Color(0xFF88D3CE), // Teal
                ],
              ),
            ),
          ),
          
          // 2. Abstract Shapes (Circles)
          Positioned(
            top: -50,
            left: -50,
            child: _buildCircle(200, Colors.white.withOpacity(0.1)),
          ),
          Positioned(
            top: 100,
            right: -30,
            child: _buildCircle(150, Colors.white.withOpacity(0.1)),
          ),
          Positioned(
            bottom: -50,
            right: -10,
            child: _buildCircle(250, Colors.white.withOpacity(0.1)),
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
                      child: Icon(Icons.security, size: 50, color: Color(0xFF6E45E2)),
                    ),
                    SizedBox(height: 20),
                    
                    // App Title
                    Text(
                      "HackIIIT Guard",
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
