import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/out_pass_model.dart';
import '../models/visitor_pass_model.dart';
import '../models/user_model.dart';

class GuardScannerScreen extends StatefulWidget {
  // Pass the location of this guard (hostel or main_gate)
  final String location; // 'hostel' or 'main_gate'
  final String scanMode; // 'student' or 'visitor'

  const GuardScannerScreen({
    Key? key, 
    required this.location,
    this.scanMode = 'student' // Default to student for backward compatibility
  }) : super(key: key);

  @override
  _GuardScannerScreenState createState() => _GuardScannerScreenState();
}

class _GuardScannerScreenState extends State<GuardScannerScreen> {
  final DatabaseService _db = DatabaseService();
  final AuthService _auth = AuthService();
  bool _isScanning = true;
  MobileScannerController cameraController = MobileScannerController();

  void _onDetect(BarcodeCapture capture) async {
    if (!_isScanning) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? code = barcodes.first.rawValue;
      if (code != null) {
        setState(() {
          _isScanning = false;
        });
        cameraController.stop();
        
        if (widget.scanMode == 'student') {
          // --- Student Pass Logic ---
          OutPassModel? pass = await _db.getPass(code);
          if (pass != null) {
             _showActionDialog(pass);
          } else {
             _showError("Invalid Student Pass");
          }
        } else {
          // --- Visitor Pass Logic ---
          VisitorPassModel? pass = await _db.getVisitorPass(code);
          if (pass != null) {
            _showVisitorActionDialog(pass);
          } else {
            _showError("Invalid Visitor Pass");
          }
        }
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    Future.delayed(Duration(seconds: 2), () {
       if (mounted) setState(() => _isScanning = true);
    });
  }

  void _showActionDialog(OutPassModel pass) {
    String title = "Pass Found";
    String actionLabel = "";
    Function? action;
    
    // Logic to determine action based on Guard Location and Pass Status
    if (widget.location == 'hostel') {
      if (pass.status == 'pending') {
        title = "Verify Student & Laptop?";
        actionLabel = "Hostel Verify (Exit)";
        action = () => _updateStatus(pass.id, 'pending', true);
      } else if (pass.status == 'returned_to_campus') {
         title = "Confirm Return to Hostel?";
         actionLabel = "Hostel Verify (Entry)";
         action = () => _updateStatus(pass.id, 'returned_to_campus', false); // isExit = false
      }
    } else if (widget.location == 'main_gate') {
      if (pass.status == 'departed_hostel') {
        title = "Allow Exit from Campus?";
        actionLabel = "Main Gate Exit";
        action = () => _updateStatus(pass.id, 'departed_hostel', true);
      } else if (pass.status == 'departed_campus') {
        title = "Mark Entry to Campus?";
        actionLabel = "Main Gate Entry";
        action = () => _updateStatus(pass.id, 'departed_campus', false);
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Pass ID: ${pass.id}"),
            Text("Current Status: ${pass.status}"),
            // Ideally assume we fetch user details here too to show photo/laptop
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),
          if (action != null)
            ElevatedButton(
              onPressed: () async {
                await action!();
                if (mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context);
                }
              },
              child: Text(actionLabel),
            )
          else
            Text("No valid action for this status"),
        ],
      ),
    );
  }

  // --- Visitor Dialog ---
  void _showVisitorActionDialog(VisitorPassModel pass) async {
    // Ideally fetch host student details too
    UserModel? host = await _db.getUser(pass.studentUid);
    String hostName = host?.name ?? "Unknown Student";

    String title = "Visitor Pass";
    String actionLabel = "";
    Function? action;

    // Only Main Gate handles visitors mostly? Assuming Main Gate logic.
    if (pass.status == 'created') {
       title = "Allow Visitor Entry?";
       actionLabel = "Check In";
       action = () => _updateVisitorStatus(pass.id, 'created', true);
    } else if (pass.status == 'checked_in') {
      title = "Visitor Leaving?";
      actionLabel = "Check Out";
      action = () => _updateVisitorStatus(pass.id, 'checked_in', false);
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Visitor: ${pass.visitorName}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text("Phone: ${pass.visitorPhone}"),
              Divider(),
              Text("Host: $hostName"),
              Text("Purpose: ${pass.visitPurpose}"),
              SizedBox(height: 10),
              Text("Status: ${pass.status.toUpperCase()}"),
            ],
          ),
        ),
        actions: [
          TextButton(
             onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),
           if (action != null)
            ElevatedButton(
              onPressed: () async {
                await action!();
                if (mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context);
                }
              },
              child: Text(actionLabel),
            )
             else
            Text("No action needed"),
        ],
      ),
    );
  }

  Future<void> _updateStatus(String passId, String currentStatus, bool isExit) async {
    try {
      final guardId = _auth.currentUserId ?? 'unknown_guard';
      await _db.updatePassStatus(
        passId: passId, 
        guardId: guardId, 
        currentStatus: currentStatus, 
        location: widget.location, 
        isExit: isExit
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status Updated Successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _updateVisitorStatus(String passId, String currentStatus, bool isEntry) async {
    try {
      final guardId = _auth.currentUserId ?? 'unknown_guard';
      await _db.updateVisitorPassStatus(
        passId: passId, 
        guardId: guardId, 
        currentStatus: currentStatus, 
        isEntry: isEntry
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Visitor Status Updated')),
      );
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Guard Scanner (${widget.scanMode.toUpperCase()})")),
      body: MobileScanner(
        controller: cameraController,
        onDetect: _onDetect,
      ),
    );
  }
}
