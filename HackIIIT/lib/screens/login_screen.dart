import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _emailController, decoration: InputDecoration(labelText: "Email")),
            TextField(controller: _passwordController, decoration: InputDecoration(labelText: "Password"), obscureText: true),
            SizedBox(height: 20),
            // Note: Role is determined by the database after login, but we can show UI instructions if needed.
            // For now, simple login works for both.
            _isLoading 
              ? CircularProgressIndicator()
              : ElevatedButton(onPressed: _signIn, child: Text("Sign In")),
            SizedBox(height: 20),
            Text("Login as Guard or Student", style: TextStyle(color: Colors.grey)), 
            SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => SignupScreen())
                );
              }, 
              child: Text("Don't have an account? Sign Up")
            ),
          ],
        ),
      ),
    );
  }
}
