import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../models/ticket_model.dart';
import '../services/ticket_service.dart';

class TicketDetailScreen extends StatefulWidget {
  final Ticket ticket;

  const TicketDetailScreen({Key? key, required this.ticket}) : super(key: key);

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final TicketService _ticketService = TicketService();
  bool _showingInQr = true; // true for IN QR, false for OUT QR

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket Details'),
        actions: [
          if (widget.ticket.status == TicketStatus.approved)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _showDeleteConfirmation(context),
              tooltip: 'Delete Ticket',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              color: _getStatusColor().withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      _getStatusIcon(),
                      size: 48,
                      color: _getStatusColor(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getStatusText(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Ticket Type Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          widget.ticket.type == TicketType.outpass
                              ? Icons.card_travel
                              : Icons.people,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.ticket.type == TicketType.outpass
                              ? 'Outpass Ticket'
                              : 'Visitor Ticket',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildDetailRow('Ticket ID', widget.ticket.id),
                    _buildDetailRow('Student Name', widget.ticket.studentName),
                    _buildDetailRow('Roll Number', widget.ticket.rollNo),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            if (widget.ticket.type == TicketType.outpass)
              _buildOutpassDetailsCard()
            else
              _buildVisitorDetailsCard(),
            const SizedBox(height: 24),

            // Timeline Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.timeline, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'Timeline',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildTimelineItem(
                      'Created',
                      dateFormat.format(widget.ticket.createdAt),
                      Icons.create,
                      Colors.blue,
                      true,
                    ),
                    if (widget.ticket.approvedAt != null)
                      _buildTimelineItem(
                        'Approved',
                        dateFormat.format(widget.ticket.approvedAt!),
                        Icons.check_circle,
                        Colors.green,
                        true,
                      ),
                    if (widget.ticket.checkOutTime != null)
                      _buildTimelineItem(
                        'Checked Out',
                        dateFormat.format(widget.ticket.checkOutTime!),
                        Icons.logout,
                        Colors.orange,
                        true,
                      ),
                    if (widget.ticket.checkInTime != null)
                      _buildTimelineItem(
                        'Checked In',
                        dateFormat.format(widget.ticket.checkInTime!),
                        Icons.login,
                        Colors.purple,
                        true,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // QR Code Section (only for approved or checked-out tickets)
            if (widget.ticket.status == TicketStatus.approved ||
                widget.ticket.status == TicketStatus.checkedOut)
              _buildQrSection(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOutpassDetails() {
    return [
      _buildDetailRow('Destination', widget.ticket.destination ?? 'N/A'),
      _buildDetailRow('Number of Days', '${widget.ticket.numberOfDays ?? 0}'),
      _buildDetailRow('Room Number', widget.ticket.roomNo ?? 'N/A'),
      if (widget.ticket.laptopSerialNo != null &&
          widget.ticket.laptopSerialNo!.isNotEmpty) ...[
        _buildDetailRow('Laptop Serial No', widget.ticket.laptopSerialNo!),
        if (widget.ticket.laptopModel != null &&
            widget.ticket.laptopModel!.isNotEmpty)
          _buildDetailRow('Laptop Model', widget.ticket.laptopModel!),
      ],
    ];
  }

  Widget _buildOutpassDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Outpass Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildDetailRow('Destination', widget.ticket.destination ?? 'N/A'),
            _buildDetailRow('Number of Days', '${widget.ticket.numberOfDays ?? 0}'),
            _buildDetailRow('Room Number', widget.ticket.roomNo ?? 'N/A'),
            if (widget.ticket.laptopSerialNo != null &&
                widget.ticket.laptopSerialNo!.isNotEmpty) ...[
              _buildDetailRow('Laptop Serial No', widget.ticket.laptopSerialNo!),
              if (widget.ticket.laptopModel != null &&
                  widget.ticket.laptopModel!.isNotEmpty)
                _buildDetailRow('Laptop Model', widget.ticket.laptopModel!),
            ],
          ],
        ),
      ),
    );
  }


  Widget _buildVisitorDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Visitor Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildDetailRow('Visitor Name', widget.ticket.visitorName ?? 'N/A'),
            _buildDetailRow('Relation', widget.ticket.visitorRelation ?? 'N/A'),
            if (widget.ticket.visitorEntryDate != null)
              _buildDetailRow(
                'Entry Date',
                DateFormat('MMM dd, yyyy').format(widget.ticket.visitorEntryDate!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String label,
    String time,
    IconData icon,
    Color color,
    bool completed,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: completed ? color : Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: completed ? color : Colors.grey,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrSection() {
    // Generate QR data
    final qrData = _generateQrData(_showingInQr ? 'IN' : 'OUT');

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Scan QR Code',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Toggle buttons for IN/OUT QR
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Out QR'),
                  icon: Icon(Icons.logout),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('In QR'),
                  icon: Icon(Icons.login),
                ),
              ],
              selected: {_showingInQr},
              onSelectionChanged: (Set<bool> selection) {
                setState(() => _showingInQr = selection.first);
              },
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 250.0,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _showingInQr
                  ? 'Scan this QR when entering college'
                  : 'Scan this QR when leaving college',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Ticket ID: ${widget.ticket.id.substring(0, 12)}...',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateQrData(String direction) {
    // Format: TYPE|DIRECTION|TICKET_ID|STUDENT_ID|TIMESTAMP
    return '${widget.ticket.type.toString()}|$direction|${widget.ticket.id}|${widget.ticket.studentId}|${DateTime.now().millisecondsSinceEpoch}';
  }

  Color _getStatusColor() {
    switch (widget.ticket.status) {
      case TicketStatus.pending:
        return Colors.orange;
      case TicketStatus.approved:
        return Colors.green;
      case TicketStatus.rejected:
        return Colors.red;
      case TicketStatus.checkedOut:
        return Colors.blue;
      case TicketStatus.checkedIn:
        return Colors.purple;
    }
  }

  IconData _getStatusIcon() {
    switch (widget.ticket.status) {
      case TicketStatus.pending:
        return Icons.pending;
      case TicketStatus.approved:
        return Icons.check_circle;
      case TicketStatus.rejected:
        return Icons.cancel;
      case TicketStatus.checkedOut:
        return Icons.logout;
      case TicketStatus.checkedIn:
        return Icons.login;
    }
  }

  String _getStatusText() {
    switch (widget.ticket.status) {
      case TicketStatus.pending:
        return 'Pending Approval';
      case TicketStatus.approved:
        return 'Approved';
      case TicketStatus.rejected:
        return 'Rejected';
      case TicketStatus.checkedOut:
        return 'Checked Out';
      case TicketStatus.checkedIn:
        return 'Checked In';
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text(
            'Are you sure you want to delete this ticket? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _ticketService.deleteTicket(widget.ticket.id);
                  if (context.mounted) {
                    Navigator.pop(dialogContext); // Close dialog
                    Navigator.pop(context); // Go back to previous screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ticket deleted successfully')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting ticket: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
