import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart'; // Added
import 'package:provider/provider.dart'; // Added
import '../models/out_pass_model.dart';
import '../models/visitor_pass_model.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';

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
             // Check if it is a visitor pass
             VisitorPassModel? vPass = await _db.getVisitorPass(code);
             if (vPass != null) {
               _showErrorAndRedirect("Warning: Visitor Pass scanned in Student Mode! Redirecting...");
             } else {
               _showError("Invalid Student Pass");
             }
          }
        } else {
          // --- Visitor Pass Logic ---
          VisitorPassModel? pass = await _db.getVisitorPass(code);
          if (pass != null) {
            _showVisitorActionDialog(pass);
          } else {
             // Check if it is a student pass
             OutPassModel? sPass = await _db.getPass(code);
             if (sPass != null) {
               _showErrorAndRedirect("Warning: Student Pass scanned in Visitor Mode! Redirecting...");
             } else {
               _showError("Invalid Visitor Pass");
             }
          }
        }
      }
    }
  }

  void _showErrorAndRedirect(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(Duration(seconds: 2), () {
       if (mounted) {
         Navigator.pop(context); // Go back to Dashboard
       }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    Future.delayed(Duration(seconds: 2), () {
       if (mounted) setState(() => _isScanning = true);
       cameraController.start();
    });
  }

  void _showActionDialog(OutPassModel pass) async {
    // Fetch User Details
    UserModel? user = await _db.getUser(pass.uid);
    // If user is null, create a dummy placeholder to avoid null checks everywhere
    user ??= UserModel(uid: pass.uid, name: "Unknown", rollNo: "N/A", laptopDetails: {}, photoUrl: "");

    String title = "Pass Found";
    String actionLabel = "Verify";
    Function? action;
    
    // Logic to determine action based on Guard Location and Pass Status
    if (widget.location == 'hostel') {
      if (pass.status == 'pending') {
        title = "Verify Student & Laptop";
        actionLabel = "Approved: Student Left Hostel";
        action = () => _updateStatus(pass.id, 'pending', true, user!.name, user!.rollNo);
      } else if (pass.status == 'returned_to_campus') {
         title = "Confirm Return to Hostel";
         actionLabel = "Approved: Student Returned to Hostel";
         action = () => _updateStatus(pass.id, 'returned_to_campus', false, user!.name, user!.rollNo); // isExit = false
      }
    } else if (widget.location == 'main_gate') {
      if (pass.status == 'departed_hostel') {
        title = "Allow Exit from Campus";
        actionLabel = "Approved: Student Left Campus";
        action = () => _updateStatus(pass.id, 'departed_hostel', true, user!.name, user!.rollNo);
      } else if (pass.status == 'departed_campus') {
        title = "Mark Entry to Campus";
        actionLabel = "Approved: Student Entered Campus";
        action = () => _updateStatus(pass.id, 'departed_campus', false, user!.name, user!.rollNo);
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentVerificationPage(
          pass: pass,
          user: user!,
          title: title,
          actionLabel: actionLabel,
          onAction: action != null ? () async {
             await action!();
             Navigator.pop(context); // Pop the verification page
             if (mounted) {
               setState(() => _isScanning = true);
               cameraController.start();
             }
          } : null,
          onCancel: () {
            Navigator.pop(context); // Pop the verification page
            if (mounted) {
               setState(() => _isScanning = true);
               cameraController.start();
            }
          },
        ),
      ),
    );
  }

  // --- Visitor Dialog ---
  void _showVisitorActionDialog(VisitorPassModel pass) async {
    // Ideally fetch host student details too
    UserModel? host = await _db.getUser(pass.studentUid);
    String hostName = host?.name ?? "Unknown Student";
    String hostRollNo = host?.rollNo ?? "N/A";

    String title = "Visitor Pass";
    String actionLabel = "Verify";
    Function? action;

    // Only Main Gate handles visitors mostly? Assuming Main Gate logic.
    if (pass.status == 'created') {
       title = "Allow Visitor Entry?";
       actionLabel = "Approve Entry (Check-In)";
       action = () => _updateVisitorStatus(pass.id, 'created', true, pass.visitorName);
    } else if (pass.status == 'checked_in') {
      title = "Visitor Leaving?";
      actionLabel = "Approve Exit (Check-Out)";
      action = () => _updateVisitorStatus(pass.id, 'checked_in', false, pass.visitorName);
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VisitorVerificationPage(
          pass: pass,
          hostName: hostName,
          hostRollNo: hostRollNo,
          title: title,
          actionLabel: actionLabel,
          onAction: action != null ? () async {
             await action!();
             Navigator.pop(context);
             if (mounted) {
               setState(() => _isScanning = true);
               cameraController.start();
             }
          } : null,
          onCancel: () {
            Navigator.pop(context);
            if (mounted) {
               setState(() => _isScanning = true);
               cameraController.start();
            }
          },
        ),
      ),
    );
  }

  Future<void> _updateStatus(String passId, String currentStatus, bool isExit, String studentName, String studentRollNo) async {
    try {
      final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
      final guardId = authProvider.firebaseUser?.uid ?? 'unknown_guard';
      // final guardId = _auth.currentUserId ?? 'unknown_guard'; // Removed direct usage
      await _db.updatePassStatus(
        passId: passId, 
        guardId: guardId, 
        currentStatus: currentStatus, 
        location: widget.location, 
        isExit: isExit,
        studentName: studentName, // Added
        studentRollNo: studentRollNo, // Added
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status Updated Successfully', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _updateVisitorStatus(String passId, String currentStatus, bool isEntry, String visitorName) async {
    try {
      final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
      final guardId = authProvider.firebaseUser?.uid ?? 'unknown_guard';
      // final guardId = _auth.currentUserId ?? 'unknown_guard';
      await _db.updateVisitorPassStatus(
        passId: passId, 
        guardId: guardId, 
        currentStatus: currentStatus, 
        isEntry: isEntry,
        visitorName: visitorName, // Added
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Visitor Status Updated', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green),
      );
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text("Guard Scanner (${widget.scanMode.toUpperCase()})"),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.sunsetGradient)),
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: _onDetect,
      ),
    );
  }
}

// --- Full Screen Widgets ---

class StudentVerificationPage extends StatelessWidget {
  final OutPassModel pass;
  final UserModel user;
  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onCancel;

  const StudentVerificationPage({
    Key? key,
    required this.pass,
    required this.user,
    required this.title,
    required this.actionLabel,
    this.onAction,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String hostelInfo = "${user.hostelName.isNotEmpty ? user.hostelName : 'Unknown Hostel'} - ${user.roomNo.isNotEmpty ? user.roomNo : 'N/A'}";
    Map<String, dynamic> laptop = user.laptopDetails;
    String laptopInfo = (laptop.isNotEmpty) 
        ? "${laptop['brand'] ?? ''} (${laptop['serial'] ?? ''})" 
        : "No Laptop Declared";
    List<dynamic> gadgets = pass.gadgets;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Color(0xFF2E1C59), // Fixed white text on white bg
        leading: IconButton(icon: Icon(Icons.close), onPressed: onCancel),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              elevation: 4,
              color: AppTheme.surfaceWhite,
              shadowColor: AppTheme.primaryDark.withOpacity(0.1),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 80, 
                      backgroundColor: AppTheme.primaryLight.withOpacity(0.1),
                      backgroundImage: user.photoUrl.isNotEmpty ? NetworkImage(user.photoUrl) : null,
                      child: user.photoUrl.isEmpty 
                          ? Icon(Icons.person, size: 80, color: AppTheme.primaryDark) 
                          : null,
                    ),
                    SizedBox(height: 16),
                    Text(user.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryDark), textAlign: TextAlign.center),
                    SizedBox(height: 4),
                    Text(user.rollNo, style: TextStyle(fontSize: 20, color: Colors.grey[700]), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            _buildSectionTitle("Hostel Details"),
            _buildInfoRow(Icons.home, "Room", hostelInfo),
            Divider(),

            _buildSectionTitle("Electronics & Gadgets"),
            if (gadgets.isNotEmpty)
              Container(
                 margin: EdgeInsets.only(top: 5),
                 padding: EdgeInsets.all(10),
                 decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                 child: Text(gadgets.join(', '), style: TextStyle(fontSize: 16, color: Colors.black)),
              )
            else 
              Text("No extra gadgets declared.", style: TextStyle(fontStyle: FontStyle.italic)),
            
            Divider(),

            _buildSectionTitle("Pass Information"),
            _buildInfoRow(Icons.location_on, "Destination", pass.destination),
            _buildInfoRow(Icons.assignment, "Purpose", pass.purpose),
             Container(
              margin: EdgeInsets.symmetric(vertical: 10),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.orange[100], borderRadius: BorderRadius.circular(20)),
              child: Text("Status: ${pass.status.toUpperCase()}", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[800])),
            ),
            
            SizedBox(height: 30),
            
            // Big Action Button
             SizedBox(
              width: double.infinity,
              height: 50,
              child: onAction != null 
                ? ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: onAction,
                    child: Text(actionLabel, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  )
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                    onPressed: null,
                    child: Text("No Action Available"),
                  ),
            ),
            SizedBox(height: 10),
            Center(child: TextButton(onPressed: onCancel, child: Text("Cancel", style: TextStyle(color: Colors.grey)))),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 10),
      child: Text(title.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value, style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VisitorVerificationPage extends StatelessWidget {
  final VisitorPassModel pass;
  final String hostName;
  final String hostRollNo;
  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onCancel;

  const VisitorVerificationPage({
    Key? key,
    required this.pass,
    required this.hostName,
    required this.hostRollNo,
    required this.title,
    required this.actionLabel,
    this.onAction,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Color(0xFF2E1C59), // Fixed white text on white bg
        leading: IconButton(icon: Icon(Icons.close), onPressed: onCancel),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visitor Header
             Card(
              elevation: 4,
              color: Colors.white,
              shadowColor: AppTheme.accentSecondary.withOpacity(0.2),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.accentSecondary,
                      child: Icon(Icons.person, color: Colors.white, size: 30),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pass.visitorName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          Text(pass.visitorPhone, style: TextStyle(fontSize: 18, color: Colors.grey[700])),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

             _buildSectionTitle("Visit Details"),
             _buildInfoRow(Icons.people, "Visitor Count", "${pass.visitorCount} Person(s)"),
             _buildInfoRow(Icons.notes, "Purpose", pass.visitPurpose),
             Divider(),

             _buildSectionTitle("Host (Invited By)"),
             _buildInfoRow(Icons.account_circle, "Student Name", hostName),
             _buildInfoRow(Icons.badge, "Roll No", hostRollNo),
            
             Container(
              margin: EdgeInsets.symmetric(vertical: 20),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: pass.status == 'checked_in' ? Colors.green[100] : Colors.blue[100], 
                borderRadius: BorderRadius.circular(8)
              ),
              child: Row(
                children: [
                  Icon(pass.status == 'checked_in' ? Icons.check_circle : Icons.info, color: Colors.black54),
                  SizedBox(width: 10),
                  Text("Status: ${pass.status.toUpperCase()}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            SizedBox(height: 30),
            
            // Big Action Button
             SizedBox(
              width: double.infinity,
              height: 50,
              child: onAction != null 
                ? ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: onAction,
                    child: Text(actionLabel, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  )
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                    onPressed: null,
                    child: Text("No Action Available"),
                  ),
            ),
             SizedBox(height: 10),
            Center(child: TextButton(onPressed: onCancel, child: Text("Cancel", style: TextStyle(color: Colors.grey)))),
          ],
        ),
      ),
    );
  }

   Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 10),
      child: Text(title.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value, style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
