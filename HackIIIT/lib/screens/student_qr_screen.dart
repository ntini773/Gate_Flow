import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/out_pass_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';

class StudentQrScreen extends StatefulWidget {
  @override
  _StudentQrScreenState createState() => _StudentQrScreenState();
}

class _StudentQrScreenState extends State<StudentQrScreen> {
  final DatabaseService _db = DatabaseService();
  final AuthService _auth = AuthService();

  Future<void> _cancelPass(String passId) async {
    bool confirm =
        await showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text("Cancel Pass"),
                content: Text(
                  "Are you sure you want to cancel this pass request?",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text("No"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text("Yes, Cancel"),
                  ),
                ],
              ),
        ) ??
        false;

    if (confirm) {
      await _db
          .updatePassStatus(
            passId: passId,
            guardId: 'USER_CANCEL',
            currentStatus:
                'active', // Hack to bypass simple check in updatePassStatus
            location: 'cancel',
            isExit: false,
          )
          .catchError((e) {
            FirebaseFirestore.instance
                .collection('out_passes')
                .doc(passId)
                .update({'status': 'cancelled'});
          });
    }
  }

  Widget _buildTimelineStep(
    String label,
    bool isActive,
    bool isCompleted,
    Timestamp? time,
    int index,
    int total,
  ) {
    Color activeColor = Colors.green;
    Color inactiveColor = Colors.grey[300]!;
    Color stepColor =
        isCompleted ? activeColor : (isActive ? Colors.blue : Colors.grey);

    return Expanded(
      child: Column(
        children: [
          Container(
            height: 30,
            child: Stack(
              children: [
                // Connector Line - Vertically Centered
                Positioned(
                  top: 14, // Center of 30px height = 15, line heigt 2 -> top 14
                  left: 0,
                  right: 0,
                  height: 2,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          color:
                              index == 0
                                  ? Colors.transparent
                                  : (isActive || isCompleted
                                      ? activeColor
                                      : inactiveColor),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color:
                              index == total - 1
                                  ? Colors.transparent
                                  : (isCompleted ? activeColor : inactiveColor),
                        ),
                      ),
                    ],
                  ),
                ),
                // Dot - Centered
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color:
                          isCompleted
                              ? activeColor
                              : (isActive ? Colors.blue : Colors.white),
                      shape: BoxShape.circle,
                      border: Border.all(color: stepColor, width: 2),
                    ),
                    child:
                        isCompleted
                            ? Icon(Icons.check, size: 14, color: Colors.white)
                            : null,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: stepColor,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
          if (time != null)
            Text(
              "${time.toDate().hour}:${time.toDate().minute.toString().padLeft(2, '0')}",
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.firebaseUser;

    if (user == null)
      return Scaffold(body: Center(child: Text("Please Login")));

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
            print("Firestore Error: ${snapshot.error}");
            return Text("Error: ${snapshot.error}");
          }
          if (!snapshot.hasData) return CircularProgressIndicator();

          final passes = snapshot.data!;

          if (passes.isEmpty) {
            return Center(
              child: Text(
                "No active passes.\nGo back to Dashboard to apply.",
                textAlign: TextAlign.center,
              ),
            );
          }

          final latestPass = passes.first;

          // If returned
          if (latestPass.status == 'returned_to_hostel') {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, size: 60, color: Colors.green),
                  SizedBox(height: 20),
                  Text(
                    "Latest pass returned successfully.",
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    child: Text("Apply New Pass"),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          }

          // Cancelled State
          if (latestPass.status == 'cancelled') {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cancel, size: 60, color: Colors.red),
                  SizedBox(height: 20),
                  Text(
                    "This pass has been cancelled.",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Please go back to dashboard to regenerate.",
                    style: TextStyle(color: Colors.grey),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    child: Text("Back to Dashboard"),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          }

          // Status Logic
          Color statusColor = Colors.grey;
          String statusText = latestPass.status.toUpperCase();
          if (latestPass.status == 'pending') {
            statusColor = Colors.orange;
            statusText = "PENDING APPROVAL";
          } else if (latestPass.status == 'departed_hostel') {
            statusColor = Colors.blue;
            statusText = "LEFT HOSTEL\n(Proceed to Main Gate)";
          } else if (latestPass.status == 'departed_campus') {
            statusColor = Colors.green;
            statusText = "OUTSIDE CAMPUS";
          } else if (latestPass.status == 'returned_to_campus') {
            statusColor = Colors.purple;
            statusText = "ON CAMPUS\n(Proceed to Hostel)";
          }

          // Timeline Logic
          Map<String, dynamic> logs = latestPass.logs;
          bool s1Done = logs.containsKey('hostelOut');
          bool s2Done = logs.containsKey('mainGateOut');
          bool s3Done = logs.containsKey('mainGateIn');
          bool s4Done = logs.containsKey('hostelIn');

          bool s1Active = !s1Done;
          bool s2Active = s1Done && !s2Done;
          bool s3Active = s2Done && !s3Done;
          bool s4Active = s3Done && !s4Done;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Timeline
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTimelineStep(
                      "Hostel Out",
                      s1Active,
                      s1Done,
                      s1Done ? logs['hostelOut']['time'] : null,
                      0,
                      4,
                    ),
                    _buildTimelineStep(
                      "Campus Out",
                      s2Active,
                      s2Done,
                      s2Done ? logs['mainGateOut']['time'] : null,
                      1,
                      4,
                    ),
                    _buildTimelineStep(
                      "Campus In",
                      s3Active,
                      s3Done,
                      s3Done ? logs['mainGateIn']['time'] : null,
                      2,
                      4,
                    ),
                    _buildTimelineStep(
                      "Hostel In",
                      s4Active,
                      s4Done,
                      s4Done ? logs['hostelIn']['time'] : null,
                      3,
                      4,
                    ),
                  ],
                ),
                SizedBox(height: 30),
                Text(
                  statusText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                SizedBox(height: 20),
                QrImageView(
                  data: latestPass.id,
                  version: QrVersions.auto,
                  size: 250.0,
                ),
                SizedBox(height: 20),

                // Gadgets
                if (latestPass.gadgets.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Declared Gadgets:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...latestPass.gadgets.map(
                    (g) => ListTile(
                      dense: true,
                      leading: Icon(Icons.devices, size: 18),
                      title: Text(g['name'] ?? ''),
                      subtitle: Text("SN: ${g['serial']}"),
                    ),
                  ),
                  Divider(),
                ],

                // Cancel Button
                if (latestPass.logs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: OutlinedButton.icon(
                      icon: Icon(Icons.cancel, color: Colors.red),
                      label: Text(
                        "Cancel Pass Request",
                        style: TextStyle(color: Colors.red),
                      ),
                      onPressed: () => _cancelPass(latestPass.id),
                    ),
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
