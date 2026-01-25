
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/out_pass_model.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../../theme/app_theme.dart';
import 'package:intl/intl.dart';

import '../../jsons/admin_scaffold.dart'; // Mistake? No, file is in widgets/admin_scaffold.dart
import '../../widgets/admin_scaffold.dart';

class TicketDetailsScreen extends StatefulWidget {
  final OutPassModel ticket;

  const TicketDetailsScreen({Key? key, required this.ticket}) : super(key: key);

  @override
  _TicketDetailsScreenState createState() => _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends State<TicketDetailsScreen> {
  final DatabaseService _db = DatabaseService();
  UserModel? _user;
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    final user = await _db.getUser(widget.ticket.uid);
    if (mounted) {
      setState(() {
        _user = user;
        _isLoadingUser = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    return AdminScaffold(
      title: "Ticket Details",
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Card(
          elevation: 4, 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Details Section
                Text("User Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
                SizedBox(height: 10),
                
                if (_isLoadingUser) 
                  Center(child: CircularProgressIndicator())
                else if (_user == null)
                  Text("User not found (ID: ${ticket.uid})", style: TextStyle(color: Colors.red))
                else 
                  Row(
                    children: [
                       CircleAvatar(
                         radius: 30,
                         backgroundImage: _user!.photoUrl.isNotEmpty ? NetworkImage(_user!.photoUrl) : null,
                         child: _user!.photoUrl.isEmpty ? Text(_user!.name[0].toUpperCase(), style: TextStyle(fontSize: 24)) : null,
                       ),
                       SizedBox(width: 16),
                       Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(_user!.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                             if (_user!.rollNo.isNotEmpty) Text("Roll No: ${_user!.rollNo}"),
                             if (_user!.mobileNumber.isNotEmpty) Text("Phone: ${_user!.mobileNumber}"),
                             Text("Role: ${_user!.role.toUpperCase()}", style: TextStyle(color: Colors.grey)),
                           ],
                         ),
                       )
                    ],
                  ),

                Divider(height: 40),

                // Ticket Details Section
                Text("Ticket Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
                SizedBox(height: 10),
                _buildDetailRow(Icons.confirmation_number, "Ticket ID", ticket.id),
                _buildDetailRow(Icons.place, "Destination", ticket.destination),
                _buildDetailRow(Icons.info_outline, "Purpose", ticket.purpose),
                _buildDetailRow(Icons.calendar_today, "Created At", DateFormat('dd MMM yyyy, hh:mm a').format(ticket.createdAt.toDate())),
                _buildDetailRow(Icons.timer, "Expected Return", ticket.expectedReturnTime != null ? DateFormat('dd MMM yyyy, hh:mm a').format(ticket.expectedReturnTime!.toDate()) : "N/A"),
                
                SizedBox(height: 20),
                Text("Current Status:", style: TextStyle(fontWeight: FontWeight.bold)),
                Container(
                  margin: EdgeInsets.only(top: 8),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(ticket.status),
                    borderRadius: BorderRadius.circular(20)
                  ),
                  child: Text(ticket.status.toUpperCase(), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),

                Divider(height: 40),
                
                // Gadgets
                if (ticket.gadgets.isNotEmpty) ...[
                   Text("Gadgets Declared", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
                   SizedBox(height: 10),
                   ...ticket.gadgets.map((g) => ListTile(
                     leading: Icon(Icons.laptop),
                     title: Text(g['brand'] ?? 'Unknown Device'),
                     subtitle: Text(g['serial'] ?? 'No Serial'),
                     contentPadding: EdgeInsets.zero,
                   )).toList(),
                   Divider(height: 40),
                ],

                // Timeline/Logs
                Text("Activity Logs", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
                SizedBox(height: 10),
                ListView(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  children: ticket.logs.entries.map((entry) {
                     final val = entry.value as Map<String, dynamic>;
                     final timestamp = val['time'] as Timestamp;
                     return ListTile(
                       leading: Icon(Icons.check_circle_outline, color: Colors.green),
                       title: Text(_formatLogKey(entry.key)),
                       subtitle: Text("Guard/Admin: ${val['guardId'] ?? val['adminId'] ?? 'System'}"),
                       trailing: Text(DateFormat('hh:mm a').format(timestamp.toDate())),
                       contentPadding: EdgeInsets.zero,
                     );
                  }).toList(),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value, style: TextStyle(fontSize: 16)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'departed_hostel': return Colors.amber;
      case 'departed_campus': return Colors.red;
      case 'returned_to_campus': return Colors.blue;
      case 'returned_to_hostel': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _formatLogKey(String key) {
    // Convert camelCase log keys to readable text
    switch(key) {
      case 'hostelOut': return "Hostel Exit";
      case 'mainGateOut': return "Main Gate Exit";
      case 'mainGateIn': return "Main Gate Entry";
      case 'hostelIn': return "Hostel Entry";
      case 'adminOverride': return "Admin Override";
      default: return key;
    }
  }
}
