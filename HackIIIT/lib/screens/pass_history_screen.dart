import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/out_pass_model.dart';
import '../models/visitor_pass_model.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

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
        backgroundColor: AppTheme.backgroundLight,
        appBar: AppBar(
          title: Text("Ticket History"),
          flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.sunsetGradient)),
          bottom: TabBar(
            indicatorColor: AppTheme.accentSecondary,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorWeight: 3,
            tabs: [Tab(text: "Leave History"), Tab(text: "Visitor History")],
          ),
        ),
        body: Column(
          children: [
            // Filter Chips
            Container(
              padding: EdgeInsets.symmetric(vertical: 12),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildFilterChip("All"),
                  SizedBox(width: 12),
                  _buildFilterChip("Active"),
                  SizedBox(width: 12),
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
      selectedColor: AppTheme.accentPrimary.withOpacity(0.1),
      backgroundColor: Colors.grey[100],
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.accentPrimary : Colors.grey[600],
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: isSelected ? BorderSide(color: AppTheme.accentPrimary) : BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
          return Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history_toggle_off, size: 60, color: Colors.grey[300]),
              SizedBox(height: 10),
              Text("No records found", style: TextStyle(color: Colors.grey)),
            ],
          ));

        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: filteredPasses.length,
          itemBuilder:
              (context, index) => _buildPassCard(filteredPasses[index]),
        );
      },
    );
  }

  Widget _buildPassCard(OutPassModel pass) {
    final dateStr = DateFormat(
      'MMM d, h:mm a',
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
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          pass.destination.isNotEmpty
              ? pass.destination
              : "Unknown Destination",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            "$dateStr\nID: ...${pass.id.substring(pass.id.length - 6)}",
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            pass.status.toUpperCase().replaceAll('_', ' '),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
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
          return Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history_toggle_off, size: 60, color: Colors.grey[300]),
              SizedBox(height: 10),
              Text("No records found", style: TextStyle(color: Colors.grey)),
            ],
          ));

        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: filteredPasses.length,
          itemBuilder:
              (context, index) => _buildVisitorCard(filteredPasses[index]),
        );
      },
    );
  }

  Widget _buildVisitorCard(VisitorPassModel pass) {
    final dateStr = DateFormat(
      'MMM d, h:mm a',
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
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          pass.visitorName,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            "Ph: ${pass.visitorPhone}\nCount: ${pass.visitorCount} | $dateStr",
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            pass.status.toUpperCase().replaceAll('_', ' '),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
