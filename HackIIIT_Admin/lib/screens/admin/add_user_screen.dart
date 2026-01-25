
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';

import '../../widgets/admin_scaffold.dart';

class AddUserScreen extends StatefulWidget {
  @override
  _AddUserScreenState createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _auth = AuthService();
  bool _isLoading = false;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _rollNoController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _selectedRole = 'student';

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      UserModel newUser = UserModel(
        uid: '', // Will be set by Auth
        name: _nameController.text.trim(),
        rollNo: _rollNoController.text.trim(),
        laptopDetails: {},
        photoUrl: '',
        role: _selectedRole,
        mobileNumber: _phoneController.text.trim(),
        hostelName: '', 
        roomNo: '', 
      );

      String? error = await _auth.createAccountAsAdmin(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        newUser
      );

      setState(() => _isLoading = false);

      if (error == null) {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User Created Successfully!")));
           Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $error")));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: "Add New User",
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text("Create Account Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                   SizedBox(height: 20),
                   
                   // Role Selection
                   DropdownButtonFormField<String>(
                     value: _selectedRole,
                     decoration: InputDecoration(labelText: "Role"),
                     items: ['student', 'guard', 'admin'].map((role) => DropdownMenuItem(
                       value: role,
                       child: Text(role.toUpperCase()),
                     )).toList(),
                     onChanged: (val) {
                       setState(() {
                         _selectedRole = val!;
                       });
                     },
                   ),
                   SizedBox(height: 16),

                   CustomTextField(controller: _nameController, label: "Full Name", icon: Icons.person, validator: (v) => v!.isEmpty ? "Required" : null),
                   SizedBox(height: 16),
                   CustomTextField(controller: _emailController, label: "Email", icon: Icons.email, validator: (v) => v!.isEmpty ? "Required" : null),
                   SizedBox(height: 16),
                   CustomTextField(controller: _passwordController, label: "Password", isPassword: true, icon: Icons.lock, validator: (v) => v!.length < 6 ? "Min 6 chars" : null),
                   SizedBox(height: 16),
                   CustomTextField(controller: _phoneController, label: "Phone (Optional)", icon: Icons.phone),
                   
                   if (_selectedRole == 'student') ...[
                     SizedBox(height: 16),
                     CustomTextField(controller: _rollNoController, label: "Roll Number", icon: Icons.badge, validator: (v) => v!.isEmpty ? "Required for Students" : null),
                   ],

                   SizedBox(height: 30),
                   SizedBox(
                     width: double.infinity,
                     height: 50,
                     child: ElevatedButton(
                       onPressed: _isLoading ? null : _submit,
                       child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text("CREATE USER"),
                     ),
                   )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
