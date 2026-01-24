import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/ticket_service.dart';
import '../models/ticket_model.dart';

class GuardScannerScreen extends StatefulWidget {
  // Pass the location of this guard (hostel or main_gate)
  final String location; // 'hostel' or 'exit_gate'

  const GuardScannerScreen({Key? key, required this.location}) : super(key: key);

  @override
  _GuardScannerScreenState createState() => _GuardScannerScreenState();
}

class _GuardScannerScreenState extends State<GuardScannerScreen> {
  final TicketService _ticketService = TicketService();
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
        
        // Parse QR code format: TYPE|DIRECTION|TICKET_ID|STUDENT_ID|TIMESTAMP
        try {
          final parts = code.split('|');
          if (parts.length >= 3) {
            final direction = parts[1]; // IN or OUT
            final ticketId = parts[2];
            
            // Fetch ticket details
            Ticket? ticket = await _ticketService.getTicketById(ticketId);
            if (ticket != null) {
              _showActionDialog(ticket, direction);
            } else {
              _showError('Invalid Ticket ID');
            }
          } else {
            _showError('Invalid QR Code Format');
          }
        } catch (e) {
          _showError('Error parsing QR: $e');
        }
      }
    }
  }

  void _showActionDialog(Ticket ticket, String direction) {
    String title = "";
    String message = "";
    String? actionLabel;
    Function? action;
    
    // Logic for OUTPASS tickets
    if (ticket.type == TicketType.outpass) {
      if (widget.location == 'hostel') {
        // Hostel security checks ticket and laptop
        if (direction == 'OUT' && ticket.status == TicketStatus.approved) {
          title = "Verify Student & Laptop";
          message = "Please manually verify:\n"
                   "- Student identity\n"
                   "- Laptop: ${ticket.laptopModel ?? 'N/A'}\n"
                   "- Serial: ${ticket.laptopSerialNo ?? 'N/A'}";
          actionLabel = "Verified - Mark Check Out";
          action = () => _updateTicketStatus(ticket.id, TicketStatus.checkedOut);
        } else if (direction == 'IN' && ticket.status == TicketStatus.checkedOut) {
          title = "Student Returning";
          message = "Student ${ticket.studentName} is returning from ${ticket.destination}";
          actionLabel = "Mark Check In";
          action = () => _updateTicketStatus(ticket.id, TicketStatus.checkedIn);
        } else {
          title = "Invalid Action";
          message = "Ticket status: ${ticket.status}\nDirection: $direction\n"
                   "This action is not allowed at this checkpoint.";
        }
      } else if (widget.location == 'exit_gate') {
        // Exit gate only logs the exit
        if (direction == 'OUT' && ticket.status == TicketStatus.checkedOut) {
          title = "Exit Gate Verification";
          message = "Student: ${ticket.studentName}\n"
                   "Roll No: ${ticket.rollNo}\n"
                   "Destination: ${ticket.destination}\n"
                   "Already checked out from hostel";
          actionLabel = "Log Exit";
          action = () => _logExit(ticket);
        } else {
          title = "Cannot Exit";
          message = "Student must first check out from hostel.\n"
                   "Current status: ${ticket.status}";
        }
      }
    } 
    // Logic for VISITOR tickets
    else if (ticket.type == TicketType.visitor) {
      if (widget.location == 'exit_gate') {
        if (direction == 'OUT' && ticket.status == TicketStatus.approved) {
          title = "Visitor Exit";
          message = "Visitor: ${ticket.visitorName}\n"
                   "Relation: ${ticket.visitorRelation}\n"
                   "Student: ${ticket.studentName}";
          actionLabel = "Mark Check Out";
          action = () => _updateTicketStatus(ticket.id, TicketStatus.checkedOut);
        } else if (direction == 'IN' && ticket.status == TicketStatus.checkedOut) {
          title = "Visitor Entry";
          message = "Visitor: ${ticket.visitorName}\n"
                   "Relation: ${ticket.visitorRelation}\n"
                   "Student: ${ticket.studentName}";
          actionLabel = "Mark Check In";
          action = () => _updateTicketStatus(ticket.id, TicketStatus.checkedIn);
        } else {
          title = "Invalid Action";
          message = "Ticket status: ${ticket.status}\nDirection: $direction";
        }
      } else {
        title = "Wrong Checkpoint";
        message = "Visitor passes are only verified at Exit Gate.";
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const Divider(height: 24),
              _buildTicketInfo(ticket),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _isScanning = true);
            },
            child: const Text("Cancel"),
          ),
          if (action != null)
            ElevatedButton(
              onPressed: () {
                action!();
                Navigator.pop(context);
                setState(() => _isScanning = true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: Text(actionLabel!, style: const TextStyle(color: Colors.white)),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildTicketInfo(Ticket ticket) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ticket Details:',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Text('ID: ${ticket.id.substring(0, 12)}...', style: const TextStyle(fontSize: 12)),
        Text('Type: ${ticket.type == TicketType.outpass ? 'Outpass' : 'Visitor'}', 
             style: const TextStyle(fontSize: 12)),
        Text('Status: ${ticket.status}', style: const TextStyle(fontSize: 12)),
        Text('Created: ${ticket.createdAt.day}/${ticket.createdAt.month}/${ticket.createdAt.year}',
             style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _updateTicketStatus(String ticketId, TicketStatus newStatus) async {
    try {
      await _ticketService.updateTicketStatus(ticketId, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status Updated to ${newStatus.toString().split('.').last}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _logExit(Ticket ticket) async {
    // Just log that student passed exit gate - no status change needed
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exit logged for ${ticket.studentName}'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isScanning = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.location == 'hostel' 
            ? 'Hostel Security Scanner' 
            : 'Exit Gate Scanner'
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showLocationInfo(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: _onDetect,
          ),
          if (!_isScanning)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.location == 'hostel'
                        ? 'Hostel Checkpoint'
                        : 'Exit Gate Checkpoint',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isScanning ? 'Scan student QR code' : 'Processing...',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLocationInfo() {
    String info = "";
    if (widget.location == 'hostel') {
      info = "Hostel Checkpoint:\n\n"
             "• OUT: Verify student & laptop, mark check-out\n"
             "• IN: Mark student return (check-in)";
    } else {
      info = "Exit Gate Checkpoint:\n\n"
             "• OUT: Log student exit (outpass) or visitor exit\n"
             "• IN: Mark visitor return";
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Checkpoint Info'),
        content: Text(info),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}

