
import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseViewerScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Database Browser, System Logs
      child: Scaffold(
        appBar: AppBar(
          title: Text("Database & Logs"),
          bottom: TabBar(
            tabs: [
              Tab(text: "Collections", icon: Icon(Icons.folder)),
              Tab(text: "System Logs", icon: Icon(Icons.history)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
             _buildCollectionsTab(),
             _buildLogsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionsTab() {
    return ListView(
      children: [
        ListTile(
          leading: Icon(Icons.people),
          title: Text("Users Collection"),
          subtitle: Text("Raw view of all user documents"),
          onTap: () {}, // Could expand to show JSON view if needed
        ),
        ListTile(
          leading: Icon(Icons.confirmation_number),
          title: Text("Out Passes Collection"),
          subtitle: Text("Raw view of out passes"),
          onTap: () {},
        ),
        ListTile(
          leading: Icon(Icons.assignment_ind),
          title: Text("Visitor Passes Collection"),
          subtitle: Text("Raw view of visitor passes"),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildLogsTab() {
    final DatabaseService _db = DatabaseService();
    return StreamBuilder<QuerySnapshot>(
      stream: _db.getSystemLogs(),
      builder: (context, snapshot) {
         if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text("No Logs Found"));

         return ListView.builder(
           itemCount: snapshot.data!.docs.length,
           itemBuilder: (context, index) {
             final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
             final Timestamp ts = data['timestamp'] ?? Timestamp.now();
             final date = ts.toDate();
             return ListTile(
               leading: Icon(Icons.event_note, size: 20, color: Colors.grey),
               title: Text(data['description'] ?? 'Event'),
               subtitle: Text("${date.day}/${date.month} ${date.hour}:${date.minute}"),
             );
           },
         );
      },
    ); 
  }
}
