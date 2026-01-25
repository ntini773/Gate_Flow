import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../widgets/auth_background.dart';
import '../widgets/custom_text_field.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // final AuthService _auth = AuthService(); // Removed direct dependency
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  void _signIn() async {
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
    
    final success = await authProvider.signIn(
      _emailController.text.trim(), 
      _passwordController.text.trim()
    );
    
    if (mounted) {
       setState(() => _isLoading = false);
       if (!success) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text(authProvider.errorMessage ?? 'Sign In Failed')),
         );
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackground(
      title: "Student Login",
      child: Column(
        children: [
          CustomTextField(
            controller: _emailController,
            label: "Email Address",
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: 20),
          CustomTextField(
            controller: _passwordController,
            label: "Password",
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {}, // Add forgot password logic if needed
              child: Text("Forgot Password?", style: TextStyle(color: Colors.white70)),
            ),
          ),
          SizedBox(height: 30),

          // Action Button
          _isLoading
              ? CircularProgressIndicator(color: Colors.white)
              : Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [Color(0xFF6E45E2), Color(0xFF88D3CE)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF6E45E2).withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _signIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      "SIGN IN",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
          
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Don't have an account?", style: TextStyle(color: Colors.white70)),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => SignupScreen())
                  );
                }, 
                child: Text("Sign Up", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
