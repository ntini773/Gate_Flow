import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _auth = AuthService();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _rollNoController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _hostelController = TextEditingController();
  final TextEditingController _roomController = TextEditingController();

  bool _isStudent = true;
  bool _isLoading = false;

  void _signUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Create model (uid will be updated in AuthService)
      UserModel newUser = UserModel(
        uid: '',
        name: _nameController.text.trim(),
        rollNo: _rollNoController.text.trim(),
        laptopDetails: {},
        photoUrl: '', // Could add image picker later
        role: 'student',
        mobileNumber: _mobileController.text.trim(),
        hostelName: _hostelController.text.trim(),
        roomNo: _roomController.text.trim(),
      );

      print("DEBUG: Registering user with role: ${newUser.role}");

      final user = await _auth.registerStudent(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        newUser,
      );

      setState(() => _isLoading = false);

      if (user != null) {
        // success, pop back to login or let auth wrapper handle it
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration Failed. Check email or connection.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Sign Up")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Role Toggle
              // Role is strictly Student for this app
              SizedBox(height: 20),
              SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? "Enter Name" : null,
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? "Enter Email" : null,
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator:
                    (val) => val!.length < 6 ? "Password too short" : null,
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _mobileController,
                decoration: InputDecoration(
                  labelText: "Mobile Number",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (val) => val!.isEmpty ? "Required" : null,
              ),

              if (_isStudent) ...[
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _rollNoController,
                        decoration: InputDecoration(
                          labelText: "Roll No",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? "Required" : null,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _roomController,
                        decoration: InputDecoration(
                          labelText: "Room No",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? "Required" : null,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: _hostelController,
                  decoration: InputDecoration(
                    labelText: "Hostel Name (e.g. BH-1)",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val!.isEmpty ? "Required" : null,
                ),
              ],

              SizedBox(height: 20),
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                    onPressed: _signUp,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                      child: Text("Register"),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
