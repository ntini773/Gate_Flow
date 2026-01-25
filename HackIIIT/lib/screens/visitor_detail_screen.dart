import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/visitor_pass_model.dart';
import '../services/database_service.dart';

class VisitorDetailScreen extends StatefulWidget {
  final VisitorPassModel pass; // Contains ID

  const VisitorDetailScreen({Key? key, required this.pass}) : super(key: key);

  @override
  _VisitorDetailScreenState createState() => _VisitorDetailScreenState();
}

class _VisitorDetailScreenState extends State<VisitorDetailScreen> {
  final DatabaseService _db = DatabaseService();
  bool _isLoading = false;

  // Extend validity logic remains mostly same but uses the stream data
  Future<void> _extendValidity(VisitorPassModel currentPass) async {
    TextEditingController _hoursCtrl = TextEditingController(text: "1");

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text("Extend Validity"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Add extra hours to the current expiry time."),
                TextField(
                  controller: _hoursCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Hours",
                    suffixText: "hr",
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  int hours = int.tryParse(_hoursCtrl.text) ?? 0;
                  if (hours > 0) {
                    Navigator.pop(context); // Close dialog
                    setState(() => _isLoading = true);
                    try {
                      await _db.extendVisitorPassValidity(currentPass.id, hours);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Validity Extented")),
                      );
                      // Stream will update UI automatically
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text("Error: $e")));
                    } finally {
                      if (mounted) setState(() => _isLoading = false);
                    }
                  }
                },
                child: Text("Extend"),
              ),
            ],
          ),
    );
  }

  Future<void> _cancelPass(String passId) async {
    bool confirm =
        await showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text("Cancel Pass"),
                content: Text(
                  "Are you sure you want to cancel this visitor pass?",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text("No"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      "Yes, Cancel",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
        ) ??
        false;

    if (confirm) {
      setState(() => _isLoading = true);
      try {
        await _db.cancelVisitorPass(passId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Pass Cancelled")));
          Navigator.pop(context); // Go back to dashboard
        }
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: $e")));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to live updates of the pass
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('visitor_passes').doc(widget.pass.id).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(appBar: AppBar(title: Text("Error")), body: Center(child: Text("Something went wrong")));
        }
        
        // Use widget.pass as placeholder while loading or if data matches
        VisitorPassModel pass = widget.pass;

        if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
           pass = VisitorPassModel.fromSnapshot(snapshot.data!);
        }

        // Format dates
        final dateFormat = DateFormat('MMM d, yyyy h:mm a');
        final pEntry = dateFormat.format(pass.plannedEntryTime.toDate());
        final expiry = dateFormat.format(pass.validityExpiryTime.toDate());

        // Status Logic
        Color statusColor = Colors.grey;
        if (pass.status == 'created')
          statusColor = Colors.blue;
        else if (pass.status == 'checked_in')
          statusColor = Colors.green;
        else if (pass.status == 'expired')
          statusColor = Colors.red;
        else if (pass.status == 'cancelled')
          statusColor = Colors.red;

        return Scaffold(
          appBar: AppBar(title: Text("Pass Details")),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // QR Code Center
                if (pass.status != 'cancelled') ...[
                  QrImageView(
                    data: pass.id,
                    version: QrVersions.auto,
                    size: 250.0,
                  ),
                  SizedBox(height: 8),
                  Text(
                    "ID: ${pass.id}",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ] else
                  Column(
                    children: [
                      Icon(Icons.cancel, size: 100, color: Colors.grey[300]),
                      Text(
                        "CANCELLED",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),

                SizedBox(height: 24),

                // Info Card
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pass.visitorName,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(pass.visitorPhone),
                            Chip(
                              label: Text("${pass.visitorCount} Person(s)"),
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              labelStyle: TextStyle(color: Colors.blue),
                            ),
                          ],
                        ),
                        Divider(),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Status:",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              pass.status.toUpperCase(),
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text("Purpose: ${pass.visitPurpose}"),
                        SizedBox(height: 12),
                        Text("Planned Entry: $pEntry"),
                        SizedBox(height: 12),
                        Text(
                          "Valid Until: $expiry",
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Actions
                if (pass.status == 'created' || pass.status == 'checked_in') ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.timer),
                      label: Text("Extend Validity"),
                      onPressed: _isLoading ? null : () => _extendValidity(pass),
                      style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
                    ),
                  ),
                  SizedBox(height: 12),
                ],

                // Cancel Button (Only if still 'created')
                if (pass.status == 'created')
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: Icon(Icons.cancel, color: Colors.red),
                      label: Text(
                        "Cancel Pass",
                        style: TextStyle(color: Colors.red),
                      ),
                      onPressed: _isLoading ? null : () => _cancelPass(pass.id),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.all(16),
                        side: BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }
    );
  }
}

// Extension to help with copyWith if not in model yet, but I'll patch it in model if needed or inline it manually.
// Wait, VisitorPassModel doesn't have copyWith. I'll just manual construct for now to be safe.
extension VisitorPassModelExt on VisitorPassModel {
  VisitorPassModel copyWith({
    int? estimatedDurationHours,
    Timestamp? validityExpiryTime,
  }) {
    return VisitorPassModel(
      id: this.id,
      studentUid: this.studentUid,
      visitorName: this.visitorName,
      visitorPhone: this.visitorPhone,
      visitPurpose: this.visitPurpose,
      plannedEntryTime: this.plannedEntryTime,
      estimatedDurationHours:
          estimatedDurationHours ?? this.estimatedDurationHours,
      validityExpiryTime: validityExpiryTime ?? this.validityExpiryTime,
      status: this.status,
      logs: this.logs,
      createdAt: this.createdAt,
      visitorCount: this.visitorCount,
    );
  }
}
