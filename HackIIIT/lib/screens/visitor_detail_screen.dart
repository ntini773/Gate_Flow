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

                      setState(() {
                        final newExpiry = _pass.validityExpiryTime.toDate().add(
                          Duration(hours: hours),
                        );
                        _pass = _pass.copyWith(
                          estimatedDurationHours:
                              _pass.estimatedDurationHours + hours,
                          validityExpiryTime: Timestamp.fromDate(newExpiry),
                        );
                      });
                      Navigator.pop(context);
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

  Future<void> _cancelPass() async {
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
        await _db.cancelVisitorPass(_pass.id);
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
    else if (_pass.status == 'cancelled')
      statusColor = Colors.red;

    return Scaffold(
      appBar: AppBar(title: Text("Pass Details")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // QR Code Center
            if (_pass.status != 'cancelled') ...[
              QrImageView(
                data: _pass.id,
                version: QrVersions.auto,
                size: 250.0,
              ),
              SizedBox(height: 8),
              Text(
                "ID: ${_pass.id}",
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
                      _pass.visitorName,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_pass.visitorPhone),
                        Chip(
                          label: Text("${_pass.visitorCount} Person(s)"),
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
            if (_pass.status == 'created' || _pass.status == 'checked_in') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.timer),
                  label: Text("Extend Validity"),
                  onPressed: _isLoading ? null : _extendValidity,
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
                ),
              ),
              SizedBox(height: 12),
            ],

            // Cancel Button (Only if still 'created')
            if (_pass.status == 'created')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: Icon(Icons.cancel, color: Colors.red),
                  label: Text(
                    "Cancel Pass",
                    style: TextStyle(color: Colors.red),
                  ),
                  onPressed: _isLoading ? null : _cancelPass,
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
