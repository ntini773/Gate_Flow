import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../widgets/auth_background.dart';
import '../widgets/custom_text_field.dart';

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

      final user = await _auth.registerStudent(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        newUser,
      );

      if (mounted) {
        setState(() => _isLoading = false);

        if (user != null) {
          // success, pop back to login
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Registration Successful! Please Login.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Registration Failed. Check email or connection.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackground(
      title: "Create Account",
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CustomTextField(
              controller: _nameController,
              label: "Full Name",
              icon: Icons.person_outline,
              validator: (val) => val!.isEmpty ? "Enter Name" : null,
            ),
            SizedBox(height: 16),
            CustomTextField(
              controller: _emailController,
              label: "Email Address",
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (val) => val!.isEmpty ? "Enter Email" : null,
            ),
            SizedBox(height: 16),
            CustomTextField(
              controller: _passwordController,
              label: "Password",
              icon: Icons.lock_outline,
              isPassword: true,
              validator: (val) => val!.length < 6 ? "Min 6 chars" : null,
            ),
            SizedBox(height: 16),
            CustomTextField(
              controller: _rollNoController,
              label: "Roll Number",
              icon: Icons.badge_outlined,
              validator: (val) => val!.isEmpty ? "Enter Roll No" : null,
            ),
            SizedBox(height: 16),
            CustomTextField(
              controller: _mobileController,
              label: "Mobile Number",
              icon: Icons.phone_android_outlined,
              keyboardType: TextInputType.phone,
              validator: (val) => val!.isEmpty ? "Enter Mobile No" : null,
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _hostelController,
                    label: "Hostel",
                    icon: Icons.apartment,
                    validator: (val) => val!.isEmpty ? "Required" : null,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _roomController,
                    label: "Room No",
                    icon: Icons.meeting_room_outlined,
                    validator: (val) => val!.isEmpty ? "Required" : null,
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),

            // Sign Up Button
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
                      onPressed: _signUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        "REGISTER",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),

            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Already have an account?", style: TextStyle(color: Colors.white70)),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("Sign In", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
