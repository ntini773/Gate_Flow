import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseService _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  TextEditingController _nameController = TextEditingController();
  TextEditingController _rollNoController = TextEditingController();
  TextEditingController _laptopBrandController = TextEditingController();
  TextEditingController _laptopSerialController = TextEditingController();
  TextEditingController _mobileController = TextEditingController();
  TextEditingController _hostelController = TextEditingController();
  TextEditingController _roomController = TextEditingController();

  bool _isLoading = false;
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final authProvider = Provider.of<AppAuthProvider>(context);
      final user = authProvider.firebaseUser;
      if (user != null) {
        _loadUserData(user.uid);
      }
      _isInit = false;
    }
  }

  void _loadUserData(String uid) async {
    setState(() => _isLoading = true);
    UserModel? userModel = await _db.getUser(uid);

    if (userModel != null) {
      _nameController.text = userModel.name;
      _rollNoController.text = userModel.rollNo;
      _laptopBrandController.text = userModel.laptopDetails['brand'] ?? '';
      _laptopSerialController.text = userModel.laptopDetails['serial'] ?? '';
      _mobileController.text = userModel.mobileNumber;
      _hostelController.text = userModel.hostelName;
      _roomController.text = userModel.roomNo;
    } 
    // No else block needed as they are already empty
    setState(() => _isLoading = false);
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
        final user = authProvider.firebaseUser;
        if (user != null) {
          UserModel updatedUser = UserModel(
            uid: user.uid,
            name: _nameController.text.trim(),
            rollNo: _rollNoController.text.trim(),
            laptopDetails: {
              'brand': _laptopBrandController.text.trim(),
              'serial': _laptopSerialController.text.trim(),
            },
            photoUrl: '', // Preserve existing or add logic
            role: 'student',
            mobileNumber: _mobileController.text.trim(),
            hostelName: _hostelController.text.trim(),
            roomNo: _roomController.text.trim(),
          );

          await _db.updateUser(updatedUser);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Profile Updated Successfully')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _isInit)
      return Scaffold(body: Center(child: CircularProgressIndicator()));

    // Ensure controllers are initialized if logic above failed or in weird state
    // (Simple safety check, though didChangeDependencies usually handles it)

    return Scaffold(
      appBar: AppBar(title: Text("My Profile")),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: "Full Name",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? "Req." : null,
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _rollNoController,
                              decoration: InputDecoration(
                                labelText: "Roll No",
                                border: OutlineInputBorder(),
                              ),
                              validator: (val) => val!.isEmpty ? "Req." : null,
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
                              validator: (val) => val!.isEmpty ? "Req." : null,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _hostelController,
                        decoration: InputDecoration(
                          labelText: "Hostel Name",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? "Req." : null,
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _mobileController,
                        decoration: InputDecoration(
                          labelText: "Mobile Number",
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      SizedBox(height: 24),
                      Text(
                        "Laptop Details (Required for Pass)",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _laptopBrandController,
                        decoration: InputDecoration(
                          labelText: "Laptop Brand",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _laptopSerialController,
                        decoration: InputDecoration(
                          labelText: "Serial Number",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _saveProfile,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text("Save Changes"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
