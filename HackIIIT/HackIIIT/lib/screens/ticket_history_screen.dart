import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ticket_model.dart';
import '../models/user_model.dart';
import '../services/ticket_service.dart';

class TicketHistoryScreen extends StatelessWidget {
  final UserModel user;
  final TicketService _ticketService = TicketService();

  TicketHistoryScreen({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket History'),
      ),
      body: StreamBuilder<List<Ticket>>(
        stream: _ticketService.getTicketHistory(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final tickets = snapshot.data ?? [];

          if (tickets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No ticket history',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tickets.length,
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              return _buildHistoryCard(context, ticket);
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, Ticket ticket) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    ticket.type == TicketType.outpass
                        ? 'Outpass - ${ticket.destination}'
                        : 'Visitor - ${ticket.visitorName}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Completed',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            if (ticket.type == TicketType.outpass)
              ..._buildOutpassInfo(ticket, dateFormat)
            else
              ..._buildVisitorInfo(ticket, dateFormat),
            const Divider(height: 24),
            _buildTimelineRow(
              'Created',
              ticket.createdAt,
              Icons.create,
              Colors.blue,
            ),
            if (ticket.approvedAt != null)
              _buildTimelineRow(
                'Approved',
                ticket.approvedAt!,
                Icons.check_circle,
                Colors.green,
              ),
            if (ticket.checkOutTime != null)
              _buildTimelineRow(
                'Checked Out',
                ticket.checkOutTime!,
                Icons.logout,
                Colors.orange,
              ),
            if (ticket.checkInTime != null)
              _buildTimelineRow(
                'Checked In',
                ticket.checkInTime!,
                Icons.login,
                Colors.purple,
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOutpassInfo(Ticket ticket, DateFormat dateFormat) {
    final widgets = <Widget>[
      _buildInfoRow('Destination', ticket.destination ?? ''),
      _buildInfoRow('Duration', '${ticket.numberOfDays} days'),
      _buildInfoRow('Room No', ticket.roomNo ?? ''),
    ];
    
    if (ticket.laptopSerialNo != null && ticket.laptopSerialNo!.isNotEmpty) {
      widgets.add(_buildInfoRow('Laptop', '${ticket.laptopModel} (${ticket.laptopSerialNo})'));
    }
    
    return widgets;
  }

  List<Widget> _buildVisitorInfo(Ticket ticket, DateFormat dateFormat) {
    final widgets = <Widget>[
      _buildInfoRow('Visitor Name', ticket.visitorName ?? ''),
      _buildInfoRow('Relation', ticket.visitorRelation ?? ''),
    ];
    
    if (ticket.visitorEntryDate != null) {
      widgets.add(_buildInfoRow('Entry Date', dateFormat.format(ticket.visitorEntryDate!)));
    }
    
    return widgets;
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineRow(String label, DateTime time, IconData icon, Color color) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            dateFormat.format(time),
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
