import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseService _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _rollNoController;
  late TextEditingController _laptopBrandController;

  late TextEditingController _laptopSerialController;
  late TextEditingController _mobileController;
  late TextEditingController _hostelController;
  late TextEditingController _roomController;

  bool _isLoading = false;
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final user = Provider.of<User?>(context);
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
      _nameController = TextEditingController(text: userModel.name);
      _rollNoController = TextEditingController(text: userModel.rollNo);
      _laptopBrandController = TextEditingController(
        text: userModel.laptopDetails['brand'] ?? '',
      );
      _laptopSerialController = TextEditingController(
        text: userModel.laptopDetails['serial'] ?? '',
      );
      _mobileController = TextEditingController(text: userModel.mobileNumber);
      _hostelController = TextEditingController(text: userModel.hostelName);
      _roomController = TextEditingController(text: userModel.roomNo);
    } else {
      // Fallback
      _nameController = TextEditingController();
      _rollNoController = TextEditingController();
      _laptopBrandController = TextEditingController();
      _laptopSerialController = TextEditingController();
      _mobileController = TextEditingController();
      _hostelController = TextEditingController();
      _roomController = TextEditingController();
    }
    setState(() => _isLoading = false);
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final user = Provider.of<User?>(context, listen: false);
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
