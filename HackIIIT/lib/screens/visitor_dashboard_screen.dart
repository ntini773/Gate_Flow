import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../models/visitor_pass_model.dart';
import '../providers/auth_provider.dart';
import 'visitor_pass_request_screen.dart';
import 'visitor_detail_screen.dart';

class VisitorDashboardScreen extends StatelessWidget {
  final DatabaseService _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.firebaseUser;

    if (user == null)
      return Scaffold(body: Center(child: Text("Please Login")));

    return Scaffold(
      appBar: AppBar(title: Text("My Visitor Passes")),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        tooltip: "Create Pass",
        onPressed:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => VisitorPassRequestScreen()),
            ),
      ),
      body: StreamBuilder<List<VisitorPassModel>>(
        stream: _db.getUserVisitorPasses(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint("FIRESTORE ERROR: ${snapshot.error}");
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final allPasses = snapshot.data!;
          // Filter: Only show Active passes (created, checked_in)
          final passes =
              allPasses
                  .where(
                    (p) => p.status == 'created' || p.status == 'checked_in',
                  )
                  .toList();

          if (passes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("No active visitor passes."),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: passes.length,
            padding: EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final pass = passes[index];
              final dateStr = DateFormat(
                'MMM d, h:mm a',
              ).format(pass.plannedEntryTime.toDate());

              Color statusColor = Colors.grey;
              if (pass.status == 'created')
                statusColor = Colors.blue;
              else if (pass.status == 'checked_in')
                statusColor = Colors.green;
              else if (pass.status == 'expired')
                statusColor = Colors.red;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.2),
                    child: Icon(Icons.qr_code, color: statusColor),
                  ),
                  title: Text(
                    pass.visitorName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "$dateStr\nStatus: ${pass.status.toUpperCase()}",
                  ),
                  isThreeLine: true,
                  trailing: Icon(Icons.chevron_right),
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VisitorDetailScreen(pass: pass),
                        ),
                      ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
