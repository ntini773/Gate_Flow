import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/visitor_pass_model.dart';
import '../services/database_service.dart';

class VisitorDetailScreen extends StatefulWidget {
  final VisitorPassModel pass;

  const VisitorDetailScreen({Key? key, required this.pass}) : super(key: key);

  @override
  _VisitorDetailScreenState createState() => _VisitorDetailScreenState();
}

class _VisitorDetailScreenState extends State<VisitorDetailScreen> {
  final DatabaseService _db = DatabaseService();
  bool _isLoading = false;
  late VisitorPassModel _pass;

  @override
  void initState() {
    super.initState();
    _pass = widget.pass;
  }

  Future<void> _extendValidity() async {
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
                      await _db.extendVisitorPassValidity(_pass.id, hours);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Validity Extented")),
                      );

                      // Optimistically update local state or re-fetch?
                      // Let's re-fetch the specific pass from the list logic if we had it,
                      // but we don't have a single-doc stream here.
                      // We'll trust the Dashboard update when we go back, or manually update local expiry for display.
                      setState(() {
                        final newExpiry = _pass.validityExpiryTime.toDate().add(
                          Duration(hours: hours),
                        );
                        // Update local state to reflect change immediately
                        _pass = VisitorPassModel(
                          id: _pass.id,
                          studentUid: _pass.studentUid,
                          visitorName: _pass.visitorName,
                          visitorPhone: _pass.visitorPhone,
                          visitPurpose: _pass.visitPurpose,
                          plannedEntryTime: _pass.plannedEntryTime,
                          estimatedDurationHours:
                              _pass.estimatedDurationHours + hours,
                          validityExpiryTime: Timestamp.fromDate(newExpiry),
                          status: _pass.status,
                          logs: _pass.logs,
                          createdAt: _pass.createdAt,
                        );
                      });
                      Navigator.pop(
                        context,
                      ); // Go back to dashboard to see updated data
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

  @override
  Widget build(BuildContext context) {
    // Format dates
    final dateFormat = DateFormat('MMM d, yyyy h:mm a');
    final pEntry = dateFormat.format(_pass.plannedEntryTime.toDate());
    final expiry = dateFormat.format(_pass.validityExpiryTime.toDate());

    // Status Logic
    Color statusColor = Colors.grey;
    if (_pass.status == 'created')
      statusColor = Colors.blue;
    else if (_pass.status == 'checked_in')
      statusColor = Colors.green;
    else if (_pass.status == 'expired')
      statusColor = Colors.red;

    return Scaffold(
      appBar: AppBar(title: Text("Pass Details")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // QR Code Center
            QrImageView(data: _pass.id, version: QrVersions.auto, size: 250.0),
            SizedBox(height: 8),
            Text(
              "ID: ${_pass.id}",
              style: TextStyle(color: Colors.grey, fontSize: 12),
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
                      _pass.visitorName,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(_pass.visitorPhone),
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
                          _pass.status.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text("Purpose: ${_pass.visitPurpose}"),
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
            // Only allow extension if not completely expired/checked-out (depends on rules, but let's say 'checked_in' or 'created')
            if (_pass.status == 'created' || _pass.status == 'checked_in')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.timer),
                  label: Text("Extend Validity"),
                  onPressed: _isLoading ? null : _extendValidity,
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
