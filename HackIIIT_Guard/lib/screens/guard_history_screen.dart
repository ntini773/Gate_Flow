import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database_service.dart';
import '../models/user_model.dart';

class GuardHistoryScreen extends StatefulWidget {
  final String guardId;

  GuardHistoryScreen({required this.guardId});

  @override
  _GuardHistoryScreenState createState() => _GuardHistoryScreenState();
}

class _GuardHistoryScreenState extends State<GuardHistoryScreen> {
  final DatabaseService _db = DatabaseService();
  String _selectedFilter = 'All'; // 'All', 'Student', 'Visitor', 'Alerts'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text("History Log"),
        backgroundColor: Color(0xFF2E1C59),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All'),
                  SizedBox(width: 8),
                  _buildFilterChip('Student'),
                  SizedBox(width: 8),
                  _buildFilterChip('Visitor'),
                  SizedBox(width: 8),
                  _buildFilterChip('Alerts'),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _db.getGuardLogs(widget.guardId), 
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                   return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: Colors.red)));
                }
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

                final allLogs = snapshot.data!;
                
                // Client-side Filtering
                final logs = allLogs.where((log) {
                   if (_selectedFilter == 'All') return true;
                   
                   String type = log['type'] ?? '';
                   String description = log['description'] ?? '';
                   
                   if (_selectedFilter == 'Student') return type == 'student';
                   if (_selectedFilter == 'Visitor') return type == 'visitor';
                   if (_selectedFilter == 'Alerts') {
                      return description.contains('Invalid') || description.contains('Denied');
                   }
                   
                   return true;
                }).toList();

                if (logs.isEmpty) {
                  return Center(child: Text("No history found for $_selectedFilter.", style: TextStyle(color: Colors.grey)));
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    return _buildLogCard(logs[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFilterChip(String label) {
    bool isSelected = _selectedFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = label;
          });
        }
      },
      selectedColor: Color(0xFF2E1C59).withOpacity(0.1),
      backgroundColor: Colors.grey[100],
      labelStyle: TextStyle(
        color: isSelected ? Color(0xFF2E1C59) : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    String type = log['type'] ?? 'unknown';
    String description = log['description'] ?? 'Activity';
    Timestamp? ts = log['timestamp'];
    String timeStr = ts != null ? _formatDateTime(ts.toDate()) : 'Unknown time';
    
    IconData icon;
    Color iconBg;
    Color iconColor;
    String statusLabel = "LOGGED";
    Color statusColor = Colors.grey;

    if (type == 'visitor') {
      icon = Icons.qr_code_2;
      iconBg = Colors.blue[50]!;
      iconColor = Colors.blue;
      statusLabel = "VALID";
      statusColor = Colors.green;
    } else {
      icon = Icons.school;
      iconBg = Colors.purple[50]!;
      iconColor = Colors.purple;
      statusLabel = "LOGGED";
      statusColor = Colors.grey;
    }

    if (description.contains("Invalid") || description.contains("Denied")) {
       icon = Icons.warning;
       iconBg = Colors.orange[50]!;
       iconColor = Colors.orange;
       statusLabel = "DENIED";
       statusColor = Colors.red;
    }

    String name = log['name'] ?? '';
    String rollNo = log['rollNo'] ?? '';
    
    // Construct Main Title
    String titleText = description;
    if (name.isNotEmpty) {
      if (type == 'visitor') {
        titleText = "$name (Visitor)";
      } else {
        titleText = "$name (${rollNo.isNotEmpty ? rollNo : 'Student'})";
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                SizedBox(height: 4),
                 // Subtitle with Action Description and Time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty) 
                       Text(description, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                    SizedBox(height: 4),
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    // Simple format suitable for list
    // You might want to use intl package here if available, but for now manual or simple
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    
    if (diff.inDays < 1 && now.day == dateTime.day) {
      // Time like "10:30 AM"
      return "${dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour >= 12 ? 'PM' : 'AM'}";
    } else {
      // Date like "2023-10-25 10:30 AM"
      return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
    }
  }
}
