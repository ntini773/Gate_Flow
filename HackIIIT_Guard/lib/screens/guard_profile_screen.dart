import 'package:flutter/material.dart';
import '../services/database_service.dart'; // Added
import '../models/user_model.dart'; // Added
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class GuardProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.userModel;
    final firebaseUser = authProvider.firebaseUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("Profile"),
        elevation: 0,
        backgroundColor: Color(0xFF2E1C59), // Deep Purple from dashboard
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                   CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[200],
                    child: Icon(Icons.person, size: 60, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text(
              user?.name ?? "Security Officer",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              user?.role.toUpperCase() ?? "GUARD",
              style: TextStyle(fontSize: 16, color: Colors.grey[600], letterSpacing: 1.0),
            ),
            SizedBox(height: 40),
            
            _buildProfileItem(context, Icons.phone, "Mobile Number", user?.mobileNumber.isNotEmpty == true ? user!.mobileNumber : "Add Number", isEditable: true, onEdit: () => _showEditPhoneDialog(context, user)),
            _buildProfileItem(context, Icons.email, "Email", firebaseUser?.email ?? "N/A"),
            
            

            SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                   AuthService().signOut();
                   Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: Icon(Icons.logout),
                label: Text("Logout"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(BuildContext context, IconData icon, String label, String value, {bool isEditable = false, VoidCallback? onEdit}) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color(0xFF2E1C59).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Color(0xFF2E1C59)),
          ),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          if (isEditable)
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blueGrey),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }

  void _showEditPhoneDialog(BuildContext context, UserModel? user) {
    if (user == null) return;
    final TextEditingController _phoneController = TextEditingController(text: user.mobileNumber);
    final DatabaseService _db = DatabaseService();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Update Mobile Number"),
        content: TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: "Enter new number",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              String newPhone = _phoneController.text.trim();
              if (newPhone.isNotEmpty) {
                 // Create updated user object
                 // We need a copyWith method in UserModel, but we don't have it yet.
                 // So we construct manually.
                 UserModel updatedUser = UserModel(
                    uid: user.uid,
                    name: user.name,
                    rollNo: user.rollNo,
                    laptopDetails: user.laptopDetails,
                    photoUrl: user.photoUrl,
                    role: user.role,
                    mobileNumber: newPhone,
                    hostelName: user.hostelName,
                    roomNo: user.roomNo
                 );
                 
                 await _db.updateUser(updatedUser);
                 
                 // Ideally update provider, but stream/listener might handle it? 
                 // If AuthProvider listens to user stream, it updates automatically.
                 // If it fetches once, we need to manually trigger refresh or rely on rebuild if StreamProvider is used.
                 // Looking at main.dart, it uses ChangeNotifierProvider<AppAuthProvider>.
                 // Let's assume we need to trigger a reload or just let the user know.
                 // Actually AppAuthProvider might not be listening to stream of user doc changes.
                 // Let's just update DB and show success. The UI might not update immediately if not listening.
                 
                 Navigator.pop(context);
                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Mobile number updated")));
                 
                 // Trigger provider update
                 await Provider.of<AppAuthProvider>(context, listen: false).reloadUser();
              }
            },
            child: Text("Update"),
          ),
        ],
      ),
    );
  }
}
