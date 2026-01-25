import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/visitor_pass_model.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

class VisitorDetailScreen extends StatefulWidget {
  final VisitorPassModel pass;

  const VisitorDetailScreen({Key? key, required this.pass}) : super(key: key);

  @override
  _VisitorDetailScreenState createState() => _VisitorDetailScreenState();
}

class _VisitorDetailScreenState extends State<VisitorDetailScreen> {
  final DatabaseService _db = DatabaseService();
  final ScreenshotController _screenshotController = ScreenshotController(); // Added
  bool _isLoading = false;

  Future<void> _sharePass() async {
    try {
      final directory = await getTemporaryDirectory();
      final fileName = 'visitor_pass_${widget.pass.id}.png';
      
      // Capture the screenshot
      final Uint8List? image = await _screenshotController.capture();

      if (image != null) {
        final imagePath = '${directory.path}/$fileName';
        final file = File(imagePath);
        await file.writeAsBytes(image);
        
        // Share the image file
        await Share.shareXFiles([XFile(imagePath)], text: 'Visitor Pass for ${widget.pass.visitorName}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error sharing pass: $e')));
    }
  }

  Future<void> _extendValidity(VisitorPassModel currentPass) async {
    TextEditingController _hoursCtrl = TextEditingController(text: "1");

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Extend Validity"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Add extra hours to the current expiry time."),
             SizedBox(height: 10),
            TextField(
              controller: _hoursCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Hours",
                suffixText: "hr",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              int hours = int.tryParse(_hoursCtrl.text) ?? 0;
              if (hours > 0) {
                Navigator.pop(context);
                setState(() => _isLoading = true);
                try {
                  await _db.extendVisitorPassValidity(currentPass.id, hours);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Validity Extended")));
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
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
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Cancel Pass"),
        content: Text("Are you sure you want to cancel this visitor pass?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("No")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      setState(() => _isLoading = true);
      try {
        await _db.cancelVisitorPass(passId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Pass Cancelled")));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('visitor_passes').doc(widget.pass.id).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Scaffold(appBar: AppBar(title: Text("Error")), body: Center(child: Text("Something went wrong")));
        
        VisitorPassModel pass = widget.pass;
        if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
           pass = VisitorPassModel.fromSnapshot(snapshot.data!);
        }

        final dateFormat = DateFormat('MMM d, h:mm a');
        final pEntry = dateFormat.format(pass.plannedEntryTime.toDate());
        final expiry = dateFormat.format(pass.validityExpiryTime.toDate());

        Color statusColor = Colors.grey;
        String statusText = pass.status.toUpperCase();
        if (pass.status == 'created') { statusColor = Colors.blue; statusText = "VALID PASS"; }
        else if (pass.status == 'checked_in') { statusColor = Colors.green; statusText = "CHECKED IN"; }
        else if (pass.status == 'checked_out') { statusColor = Colors.purple; statusText = "CHECKED OUT"; }
        else if (pass.status == 'expired') { statusColor = Colors.orange; statusText = "EXPIRED"; }
        else if (pass.status == 'cancelled') { statusColor = Colors.red; statusText = "CANCELLED"; }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: AppTheme.sunsetGradient),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text("Digital Ticket"),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: Icon(Icons.share, color: Colors.white),
                    onPressed: _sharePass,
                    tooltip: "Share Pass",
                  )
                ],
              ),
              body: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Ticket Container wrapped in Screenshot
                    Screenshot(
                      controller: _screenshotController,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))
                          ],
                        ),
                        child: Column(
                          children: [
                            // Header Section
                            Container(
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("VISITOR PASS", style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(20)),
                                    child: Text(statusText, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                  )
                                ],
                              ),
                            ),
                            
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                   // QR Code
                                  if (pass.status != 'cancelled') 
                                    QrImageView(data: pass.id, version: QrVersions.auto, size: 200.0)
                                  else
                                    Icon(Icons.cancel_presentation, size: 150, color: Colors.grey[300]),
                                  
                                  SizedBox(height: 10),
                                  Text("ID: ${pass.id.substring(0, 8)}...", style: TextStyle(color: Colors.grey[400],fontFamily: 'monospace')),
                                  SizedBox(height: 20),
                                  Divider(color: Colors.grey[300], thickness: 1, indent: 20, endIndent: 20),
                                  SizedBox(height: 20),

                                  Text(pass.visitorName, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                                  Text(pass.visitorPhone, style: TextStyle(fontSize: 16, color: Colors.grey), textAlign: TextAlign.center),
                                  
                                  SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      _ticketInfo("Visitors", "${pass.visitorCount}"),
                                      _ticketInfo("Duration", "${pass.estimatedDurationHours} hr"),
                                    ],
                                  ),
                                  SizedBox(height: 20),
                                  _ticketInfoFull("Purpose", pass.visitPurpose),
                                  SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _ticketInfo("Planned Entry", pEntry),
                                      _ticketInfo("Valid Until", expiry),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 30),

                    // Actions
                    if (pass.status == 'created' || pass.status == 'checked_in')
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.primaryDark,
                          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
                        ),
                        icon: Icon(Icons.timer),
                        label: Text("Extend Validity"),
                        onPressed: _isLoading ? null : () => _extendValidity(pass),
                      ),
                    
                    if (pass.status == 'created') ...[
                      SizedBox(height: 16),
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: Colors.white70),
                        icon: Icon(Icons.cancel),
                        label: Text("Cancel Pass"),
                        onPressed: _isLoading ? null : () => _cancelPass(pass.id),
                      )
                    ]
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ticketInfo(String label, String value) {
    return Column(
      children: [
        Text(label.toUpperCase(), style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _ticketInfoFull(String label, String value, {bool isRed = false}) {
    return Column(
      children: [
        Text(label.toUpperCase(), style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isRed ? Colors.red : Colors.black)),
      ],
    );
  }
}
