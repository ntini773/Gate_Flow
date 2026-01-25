import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/out_pass_model.dart';
import '../models/visitor_pass_model.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart'; // Import AppAuthProvider

class PassHistoryScreen extends StatefulWidget {
  @override
  _PassHistoryScreenState createState() => _PassHistoryScreenState();
}

class _PassHistoryScreenState extends State<PassHistoryScreen> {
  String _filter = 'All'; // 'All', 'Active', 'Completed'

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Ticket History"),
          bottom: TabBar(
            tabs: [Tab(text: "Leave History"), Tab(text: "Visitor History")],
          ),
        ),
        body: Column(
          children: [
            // Filter Chips - Shared for now, or could be per tab if state was distributed
            Container(
              padding: EdgeInsets.symmetric(vertical: 10),
              color: Colors.grey[100],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildFilterChip("All"),
                  SizedBox(width: 10),
                  _buildFilterChip("Active"),
                  SizedBox(width: 10),
                  _buildFilterChip("Completed"),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _LeaveHistoryTab(filter: _filter),
                  _VisitorHistoryTab(filter: _filter),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isSelected = _filter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        if (selected) setState(() => _filter = label);
      },
      selectedColor: Colors.blue.withOpacity(0.2),
    );
  }
}

class _LeaveHistoryTab extends StatelessWidget {
  final String filter;
  final DatabaseService _db = DatabaseService();

  _LeaveHistoryTab({required this.filter});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final userId = authProvider.currentUserId;
    
    if (userId == null) return Center(child: Text("Please Login"));

    return StreamBuilder<List<OutPassModel>>(
      stream: _db.getUserPasses(userId),
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return Center(child: Text("Error: ${snapshot.error}"));
        if (!snapshot.hasData)
          return Center(child: CircularProgressIndicator());

        List<OutPassModel> passes = snapshot.data!;

        List<OutPassModel> filteredPasses =
            passes.where((pass) {
              bool isCompleted =
                  pass.status == 'returned_to_hostel' ||
                  pass.status == 'expired' ||
                  pass.status == 'cancelled';
              if (filter == 'Active') return !isCompleted;
              if (filter == 'Completed') return isCompleted;
              return true;
            }).toList();

        if (filteredPasses.isEmpty)
          return Center(child: Text("No records found"));

        return ListView.builder(
          padding: EdgeInsets.all(8),
          itemCount: filteredPasses.length,
          itemBuilder:
              (context, index) => _buildPassCard(filteredPasses[index]),
        );
      },
    );
  }

  Widget _buildPassCard(OutPassModel pass) {
    final dateStr = DateFormat(
      'MMM d, y h:mm a',
    ).format(pass.createdAt.toDate());
    IconData icon = Icons.receipt;
    Color color = Colors.grey;

    if (pass.status == 'pending') {
      icon = Icons.hourglass_empty;
      color = Colors.orange;
    } else if (pass.status == 'departed_hostel') {
      icon = Icons.directions_walk;
      color = Colors.blue;
    } else if (pass.status == 'departed_campus') {
      icon = Icons.outbound;
      color = Colors.green;
    } else if (pass.status == 'returned_to_campus') {
      icon = Icons.domain;
      color = Colors.purple;
    } else if (pass.status == 'returned_to_hostel') {
      icon = Icons.check_circle;
      color = Colors.grey;
    } else if (pass.status == 'cancelled') {
      icon = Icons.cancel;
      color = Colors.red;
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          pass.destination.isNotEmpty
              ? pass.destination
              : "Unknown Destination",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "ID: ${pass.id}\n$dateStr",
          style: TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: Chip(
          label: Text(
            pass.status.toUpperCase().replaceAll('_', ' '),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          backgroundColor: color.withOpacity(0.1),
        ),
      ),
    );
  }
}

class _VisitorHistoryTab extends StatelessWidget {
  final String filter;
  final DatabaseService _db = DatabaseService();

  _VisitorHistoryTab({required this.filter});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final userId = authProvider.currentUserId;

    if (userId == null) return Center(child: Text("Please Login"));

    return StreamBuilder<List<VisitorPassModel>>(
      stream: _db.getUserVisitorPasses(userId),
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return Center(child: Text("Error: ${snapshot.error}"));
        if (!snapshot.hasData)
          return Center(child: CircularProgressIndicator());

        List<VisitorPassModel> passes = snapshot.data!;

        List<VisitorPassModel> filteredPasses =
            passes.where((pass) {
              bool isCompleted =
                  pass.status == 'checked_out' ||
                  pass.status == 'expired' ||
                  pass.status == 'cancelled';
              // 'created' and 'checked_in' are Active
              if (filter == 'Active') return !isCompleted;
              if (filter == 'Completed') return isCompleted;
              return true;
            }).toList();

        if (filteredPasses.isEmpty)
          return Center(child: Text("No records found"));

        return ListView.builder(
          padding: EdgeInsets.all(8),
          itemCount: filteredPasses.length,
          itemBuilder:
              (context, index) => _buildVisitorCard(filteredPasses[index]),
        );
      },
    );
  }

  Widget _buildVisitorCard(VisitorPassModel pass) {
    final dateStr = DateFormat(
      'MMM d, y h:mm a',
    ).format(pass.createdAt.toDate());
    IconData icon = Icons.people;
    Color color = Colors.grey;

    if (pass.status == 'created') {
      icon = Icons.confirmation_number;
      color = Colors.blue;
    } else if (pass.status == 'checked_in') {
      icon = Icons.login;
      color = Colors.green;
    } else if (pass.status == 'checked_out') {
      icon = Icons.logout;
      color = Colors.grey;
    } else if (pass.status == 'expired') {
      icon = Icons.timer_off;
      color = Colors.red;
    } else if (pass.status == 'cancelled') {
      icon = Icons.cancel;
      color = Colors.red;
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          pass.visitorName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "Ph: ${pass.visitorPhone}\nCount: ${pass.visitorCount} | $dateStr",
          style: TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: Chip(
          label: Text(
            pass.status.toUpperCase().replaceAll('_', ' '),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          backgroundColor: color.withOpacity(0.1),
        ),
      ),
    );
  }
}
