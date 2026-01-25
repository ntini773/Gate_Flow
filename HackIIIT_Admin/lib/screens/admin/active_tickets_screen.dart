
import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/out_pass_model.dart';
import '../../models/user_model.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import 'ticket_details_screen.dart';

class ActiveTicketsScreen extends StatefulWidget {
  @override
  _ActiveTicketsScreenState createState() => _ActiveTicketsScreenState();
}

class _ActiveTicketsScreenState extends State<ActiveTicketsScreen> {
  final DatabaseService _db = DatabaseService();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Active (Unclosed) Tickets"),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.primaryGradient)),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search Name, Ticket ID or Destination...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<OutPassModel>>(
              stream: _db.getAllPasses(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text("No tickets found."));
                }

                // Fetch Users for Name Search (Optimized: StreamBuilder inside FutureBuilder or simple Stream combination)
                // For simplicity/performance in admin panel: We will fetch all users once
                return StreamBuilder<List<UserModel>>(
                  stream: _db.getAllUsers(),
                  builder: (context, userSnapshot) {
                     if (!userSnapshot.hasData) return Center(child: CircularProgressIndicator());
                     
                     final users = userSnapshot.data!;
                     final userMap = {for (var u in users) u.uid: u};

                     final activePasses = snapshot.data!.where((p) => p.status != 'returned_to_hostel').toList();
                     
                     // Filter by Search
                     final filteredPasses = activePasses.where((p) {
                        final idMatch = p.id.toLowerCase().contains(_searchQuery);
                        final destMatch = p.destination.toLowerCase().contains(_searchQuery);
                        final userName = userMap[p.uid]?.name.toLowerCase() ?? '';
                        final nameMatch = userName.contains(_searchQuery);
                        
                        return idMatch || destMatch || nameMatch;
                     }).toList();

                     if (filteredPasses.isEmpty) {
                       return Center(child: Column(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           Icon(Icons.search_off, size: 64, color: Colors.grey),
                           SizedBox(height: 16),
                           Text("No matches found.", style: TextStyle(fontSize: 18, color: Colors.grey)),
                         ],
                       ));
                     }

                     return ListView.builder(
                       padding: EdgeInsets.symmetric(horizontal: 16),
                       itemCount: filteredPasses.length,
                       itemBuilder: (context, index) {
                         final pass = filteredPasses[index];
                         final user = userMap[pass.uid];
                         return _buildTicketTile(pass, userName: user?.name);
                       },
                     );
                  }
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketTile(OutPassModel pass, {String? userName}) {
    return Card(
      elevation: 4,
      color: Colors.blue.withOpacity(0.05),
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TicketDetailsScreen(ticket: pass)));
        },
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                // Display User Name if available
                title: Text(userName != null ? "$userName (${pass.id.substring(0, 5)}...)" : "Ref: ${pass.id.substring(0, 5)}...", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${pass.destination}", style: TextStyle(fontWeight: FontWeight.w500)),
                    Text("Status: ${pass.status.toUpperCase()}", style: TextStyle(color: Colors.blue)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showManualOverrideDialog(pass),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTicket(pass),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showManualOverrideDialog(OutPassModel pass) {
    String selectedStatus = pass.status;
    final List<String> statuses = ['pending', 'departed_hostel', 'departed_campus', 'returned_to_campus', 'returned_to_hostel'];
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Manual Status Override"),
              content: DropdownButton<String>(
                value: statuses.contains(selectedStatus) ? selectedStatus : null,
                hint: Text("Select Status"),
                isExpanded: true,
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => selectedStatus = val!),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                ElevatedButton(
                  onPressed: () async {
                     final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
                     final adminId = authProvider.firebaseUser?.uid ?? 'unknown_admin';
                     await _db.forceUpdatePassStatus(passId: pass.id, newStatus: selectedStatus, adminId: adminId);
                     Navigator.pop(context);
                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Status Overridden")));
                  },
                  child: Text("Update"),
                )
              ],
            );
          }
        );
      }
    );
  }

  void _deleteTicket(OutPassModel pass) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete Ticket?"),
        content: Text("This action cannot be undone. Are you sure?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _db.deletePass(pass.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ticket Deleted")));
            },
            child: Text("Delete"),
          )
        ],
      )
    );
  }
}
