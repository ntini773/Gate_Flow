
import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_scaffold.dart';
import 'add_user_screen.dart';

class UserManagementScreen extends StatefulWidget {
  @override
  _UserManagementScreenState createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final DatabaseService _db = DatabaseService();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: "User Management",
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        tooltip: "Add New User",
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => AddUserScreen()));
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search Name or Roll No...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _db.getAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text("No users found."));
                }

                final users = snapshot.data!.where((u) {
                  final matchesName = u.name.toLowerCase().contains(_searchQuery);
                  final matchesRoll = u.rollNo.toLowerCase().contains(_searchQuery);
                  return matchesName || matchesRoll;
                }).toList();

                return ListView.builder(
                  padding: EdgeInsets.zero, // Remove top padding as header handles it
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8), // Adjusted margins
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: user.photoUrl.isNotEmpty ? NetworkImage(user.photoUrl) : null,
                          child: (user.photoUrl.isEmpty) 
                              ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : "?") 
                              : null,
                          backgroundColor: user.role == 'guard' ? Colors.orange[100] : Colors.blue[100],
                        ),
                        title: Text("${user.name} (${user.role.toUpperCase()})"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.rollNo.isNotEmpty ? user.rollNo : "No Roll No"),
                            if (user.isDisabled) 
                              Text("ACCOUNT DISABLED", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (val) => _handleAction(val, user),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'toggle_status',
                              child: Text(user.isDisabled ? "Enable Account" : "Disable Account"),
                            ),
                            PopupMenuItem(
                              value: 'upload_photo',
                              child: Text("Upload Photo"), 
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _handleAction(String action, UserModel user) {
    if (action == 'toggle_status') {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(user.isDisabled ? "Enable User?" : "Disable User?"),
          content: Text("Are you sure you want to ${user.isDisabled ? 'enable' : 'disable'} access for ${user.name}?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: user.isDisabled ? Colors.green : Colors.red),
              onPressed: () async {
                await _db.toggleUserStatus(user.uid, !user.isDisabled);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Status Updated")));
              },
              child: Text(user.isDisabled ? "Enable" : "Disable"),
            )
          ],
        )
      );
    } else if (action == 'upload_photo') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Photo Upload Feature Coming Soon (Requires Storage)")));
    }
  }
}
