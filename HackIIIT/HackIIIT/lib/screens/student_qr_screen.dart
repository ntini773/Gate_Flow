import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/out_pass_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

class StudentQrScreen extends StatefulWidget {
  @override
  _StudentQrScreenState createState() => _StudentQrScreenState();
}

class _StudentQrScreenState extends State<StudentQrScreen> {
  final DatabaseService _db = DatabaseService();
  final AuthService _auth = AuthService();


  @override
  Widget build(BuildContext context) {
    final user = Provider.of<User?>(context); // Assuming using Provider for Auth
    
    if (user == null) return Scaffold(body: Center(child: Text("Please Login")));

    return Scaffold(
      appBar: AppBar(
        title: Text("Student Out-Pass"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => _auth.signOut(),
            tooltip: "Logout",
          ),
        ],
      ),
      body: StreamBuilder<List<OutPassModel>>(
        stream: _db.getUserPasses(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            print("Firestore Error: ${snapshot.error}"); // Print to console for link
            return Text("Error: ${snapshot.error}");
          }
          if (!snapshot.hasData) return CircularProgressIndicator();

          final passes = snapshot.data!;
          
          // Check for any active pass (not returned)
          // Ideally we show the latest one
          if (passes.isEmpty) {
            return Center(
              child: Text("No active passes.\nGo back to Dashboard to apply.", textAlign: TextAlign.center),
            );
          }

          final latestPass = passes.first;

          // If returned
          if (latestPass.status == 'returned') {
            return Center(
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   Text("Latest pass returned."),
                   SizedBox(height: 20),
                   Text("Apply for a new pass from Dashboard."),
                 ],
               ),
            );
          }
          
          // Determine Status Color and Text
          Color statusColor = Colors.grey;
          String statusText = latestPass.status.toUpperCase();
          
          if (latestPass.status == 'pending') {
            statusColor = Colors.orange;
            statusText = "PENDING APPROVAL";
          } else if (latestPass.status == 'hostel_verified') {
            statusColor = Colors.blue;
            statusText = "HOSTEL VERIFIED\n(Proceed to Main Gate)";
          } else if (latestPass.status == 'out') {
            statusColor = Colors.green;
            statusText = "OUT - ON LEAVE";
          } else if (latestPass.status == 'returning') {
             statusColor = Colors.purple;
             statusText = "RETURNING\n(Proceed to Hostel)";
          }

          // Show QR Code for active pass
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  statusText,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: statusColor),
                ),
                SizedBox(height: 20),
                QrImageView(
                  data: latestPass.id, // The QR code contains the Pass ID
                  version: QrVersions.auto,
                  size: 250.0,
                ),
                SizedBox(height: 20),
                Text("Show this to the guard"),
              ],
            ),
          );
        },
      ),
    );
  }
}
