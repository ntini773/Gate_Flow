import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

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
  String _photoUrl = '';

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
      _photoUrl = userModel.photoUrl;
    } 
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
            photoUrl: _photoUrl,
            role: 'student',
            mobileNumber: _mobileController.text.trim(),
            hostelName: _hostelController.text.trim(),
            roomNo: _roomController.text.trim(),
          );

          await _db.updateUser(updatedUser);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Profile Updated Successfully', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green),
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

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: AppTheme.sunsetGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  left: 10,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Positioned(
                  top: 60,
                  child: Text(
                    "Edit Profile",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -50,
                  child: Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppTheme.primaryDark.withOpacity(0.2), blurRadius: 10, offset: Offset(0,5))
                      ]
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _photoUrl.isNotEmpty ? NetworkImage(_photoUrl) : null,
                      child: _photoUrl.isEmpty ? Icon(Icons.person, size: 60, color: AppTheme.primaryDark) : null,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 60),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildSectionTitle("Personal Information"),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nameController,
                              decoration: _inputDeco("Full Name", Icons.person),
                              validator: (val) => val!.isEmpty ? "Required" : null,
                            ),
                            SizedBox(height: 16),
                            TextFormField(
                              controller: _mobileController,
                              decoration: _inputDeco("Mobile Number", Icons.phone),
                              keyboardType: TextInputType.phone,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    _buildSectionTitle("Academic & Hostel"),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _rollNoController,
                              decoration: _inputDeco("Roll Number", Icons.badge),
                              validator: (val) => val!.isEmpty ? "Required" : null,
                            ),
                            SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _hostelController,
                                    decoration: _inputDeco("Hostel", Icons.apartment),
                                    validator: (val) => val!.isEmpty ? "Required" : null,
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: TextFormField(
                                    controller: _roomController,
                                    decoration: _inputDeco("Room", Icons.meeting_room),
                                    validator: (val) => val!.isEmpty ? "Required" : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    _buildSectionTitle("Laptop Details"),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _laptopBrandController,
                              decoration: _inputDeco("Brand", Icons.laptop),
                            ),
                            SizedBox(height: 16),
                            TextFormField(
                              controller: _laptopSerialController,
                              decoration: _inputDeco("Serial Number", Icons.qr_code),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        // Theme handles style
                        child: _isLoading 
                          ? CircularProgressIndicator(color: Colors.white)
                          : Text("Save Changes"),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: 10, left: 5),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryDark,
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    // We rely mostly on Theme, but add Label and Icon
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon), // Theme handles color
    );
  }
}
