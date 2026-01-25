import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; 
import '../models/out_pass_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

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
                    child: Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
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
    Color inactiveColor = Colors.grey[200]!;
    Color stepColor = isCompleted ? activeColor : (isActive ? Colors.blue : Colors.grey);

    return Expanded(
      child: Column(
        children: [
          Container(
            height: 30,
            child: Stack(
              children: [
                // Connector Line
                Positioned(
                  top: 14,
                  left: 0,
                  right: 0,
                  height: 2,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          color: index == 0 ? Colors.transparent : (isActive || isCompleted ? activeColor : inactiveColor),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color: index == total - 1 ? Colors.transparent : (isCompleted ? activeColor : inactiveColor),
                        ),
                      ),
                    ],
                  ),
                ),
                // Dot
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: isCompleted ? activeColor : (isActive ? Colors.blue : Colors.white),
                      shape: BoxShape.circle,
                      border: Border.all(color: isCompleted || isActive ? Colors.transparent : Colors.grey[300]!, width: 2),
                    ),
                    child: isCompleted ? Icon(Icons.check, size: 10, color: Colors.white) : null,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: stepColor,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
          if (time != null)
            Text(
              "${time.toDate().hour}:${time.toDate().minute.toString().padLeft(2, '0')}",
              style: TextStyle(fontSize: 9, color: Colors.grey[600]),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final user = authProvider.firebaseUser;
    final userModel = authProvider.userModel;

    if (user == null)
      return Scaffold(body: Center(child: Text("Please Login")));

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.sunsetGradient),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text("Digital Out-Pass"),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: StreamBuilder<List<OutPassModel>>(
            stream: _db.getUserPasses(user.uid),
            builder: (context, snapshot) {
              if (snapshot.hasError) return Center(child: Text("Error loading pass", style: TextStyle(color: Colors.white)));
              if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Colors.white));

              final passes = snapshot.data!;
              if (passes.isEmpty) {
                 return Center(
                  child: Card(
                    margin: EdgeInsets.all(30),
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.airplane_ticket, size: 50, color: Colors.grey),
                          SizedBox(height: 20),
                          Text("No active passes", style: TextStyle(fontSize: 18, color: Colors.grey[700])),
                          TextButton(onPressed: () => Navigator.pop(context), child: Text("Go Back"))
                        ],
                      ),
                    ),
                  ),
                );
              }

              final latestPass = passes.first;

              // Handle Returned/Cancelled specially or just show them in the card
              // For better UX, if returned/cancelled, maybe show a summary card instead of full QR
              if (latestPass.status == 'returned_to_hostel' || latestPass.status == 'cancelled') {
                 // Keep simple logic for now, or just show the card with "Completed" header
                 // Let's stick to the card style but maybe greyed out or special header
              }

              // Status Styling
              Color statusColor = Colors.grey;
              String statusText = latestPass.status.toUpperCase();
              IconData statusIcon = Icons.info;

              if (latestPass.status == 'pending') {
                statusColor = Colors.orange;
                statusText = "PENDING";
                statusIcon = Icons.pending_actions;
              } else if (latestPass.status == 'departed_hostel') {
                statusColor = Colors.indigo;
                statusText = "LEFT HOSTEL";
                statusIcon = Icons.directions_walk;
              } else if (latestPass.status == 'departed_campus') {
                statusColor = Colors.green;
                statusText = "OUTSIDE CAMPUS";
                statusIcon = Icons.school_outlined;
              } else if (latestPass.status == 'returned_to_campus') {
                statusColor = Colors.purple;
                statusText = "ON CAMPUS";
                statusIcon = Icons.domain;
              } else if (latestPass.status == 'returned_to_hostel') {
                statusColor = Colors.teal;
                statusText = "COMPLETED";
                statusIcon = Icons.check_circle;
              } else if (latestPass.status == 'cancelled') {
                statusColor = Colors.red;
                statusText = "CANCELLED";
                statusIcon = Icons.cancel;
              }

              // Timeline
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
                padding: EdgeInsets.fromLTRB(24, 10, 24, 30),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header
                           Container(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(statusIcon, color: statusColor, size: 20),
                                    SizedBox(width: 8),
                                    Text("OUT PASS", style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                  ],
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(20)),
                                  child: Text(statusText, style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                )
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              children: [
                                // QR Code
                                if (latestPass.status != 'cancelled' && latestPass.status != 'returned_to_hostel')
                                  QrImageView(data: latestPass.id, version: QrVersions.auto, size: 220.0)
                                else if (latestPass.status == 'cancelled')
                                  Icon(Icons.cancel_presentation, size: 150, color: Colors.red[100])
                                else
                                  Icon(Icons.check_circle_outline, size: 150, color: Colors.teal[100]),
                                
                                SizedBox(height: 20),
                                Text(
                                  userModel?.name ?? "Student",
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  userModel?.rollNo ?? "",
                                  style: TextStyle(fontSize: 16, color: Colors.grey[600]), 
                                  textAlign: TextAlign.center
                                ),
                                
                                SizedBox(height: 20),
                                Divider(),
                                SizedBox(height: 15),
                                
                                // Details Grid
                                Row(
                                  children: [
                                    Expanded(child: _ticketInfo("Destination", latestPass.destination)),
                                    Expanded(child: _ticketInfo("Purpose", latestPass.purpose)),
                                  ],
                                ),
                                SizedBox(height: 15),
                                
                                if (latestPass.gadgets.isNotEmpty) ...[
                                   Divider(),
                                   SizedBox(height: 10),
                                   Align(alignment: Alignment.centerLeft, child: Text("GADGETS", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold))),
                                   ...latestPass.gadgets.map((g) => 
                                     Padding(
                                       padding: const EdgeInsets.only(top: 4.0),
                                       child: Row(
                                         children: [
                                           Icon(Icons.laptop_mac, size: 14, color: Colors.grey),
                                           SizedBox(width: 6),
                                           Text("${g['name']} (${g['serial']})", style: TextStyle(fontSize: 13)),
                                         ],
                                       ),
                                     )
                                   ).toList(),
                                   SizedBox(height: 15),
                                ],

                                Divider(),
                                SizedBox(height: 10),
                                // Timeline
                                Text("JOURNEY STATUS", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                                SizedBox(height: 10),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildTimelineStep("Hostel Out", s1Active, s1Done, s1Done ? logs['hostelOut']['time'] : null, 0, 4),
                                    _buildTimelineStep("Gate Out", s2Active, s2Done, s2Done ? logs['mainGateOut']['time'] : null, 1, 4),
                                    _buildTimelineStep("Gate In", s3Active, s3Done, s3Done ? logs['mainGateIn']['time'] : null, 2, 4),
                                    _buildTimelineStep("Hostel In", s4Active, s4Done, s4Done ? logs['hostelIn']['time'] : null, 3, 4),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 25),
                    
                    // Cancel Button
                    if (latestPass.logs.isEmpty && latestPass.status != 'cancelled')
                       TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
                        ),
                        icon: Icon(Icons.cancel, size: 18),
                        label: Text("Cancel Request"),
                        onPressed: () => _cancelPass(latestPass.id),
                      ),
                      
                    SizedBox(height: 20),
                    Text(
                      "Show this QR to Security Guard",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    )
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  
  Widget _ticketInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87), overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
