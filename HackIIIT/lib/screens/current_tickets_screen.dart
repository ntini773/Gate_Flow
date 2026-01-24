import 'package:flutter/material.dart';
import '../models/ticket_model.dart';
import '../models/user_model.dart';
import '../services/ticket_service.dart';
import 'ticket_detail_screen.dart';

class CurrentTicketsScreen extends StatefulWidget {
  final UserModel user;

  const CurrentTicketsScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<CurrentTicketsScreen> createState() => _CurrentTicketsScreenState();
}

class _CurrentTicketsScreenState extends State<CurrentTicketsScreen> {
  final TicketService _ticketService = TicketService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Current Tickets'),
      ),
      body: StreamBuilder<List<Ticket>>(
        stream: _ticketService.getCurrentTickets(widget.user.uid),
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
                  Icon(Icons.receipt_long, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No active tickets',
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
              return _buildTicketCard(context, ticket);
            },
          );
        },
      ),
    );
  }

  Widget _buildTicketCard(BuildContext context, Ticket ticket) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TicketDetailScreen(ticket: ticket),
            ),
          );
        },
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
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusChip(ticket.status),
                ],
              ),
              const SizedBox(height: 12),
              _buildInfoRow(Icons.confirmation_number, 'ID: ${ticket.id.substring(0, 8)}...'),
              const SizedBox(height: 8),
              if (ticket.type == TicketType.outpass) ...[
                _buildInfoRow(Icons.location_on, ticket.destination ?? ''),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.calendar_today, '${ticket.numberOfDays} days'),
                if (ticket.laptopSerialNo != null && ticket.laptopSerialNo!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.laptop, ticket.laptopSerialNo!),
                ],
              ] else ...[
                _buildInfoRow(Icons.person, ticket.visitorName ?? ''),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.family_restroom, ticket.visitorRelation ?? ''),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TicketDetailScreen(ticket: ticket),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_2),
                    label: const Text('View QR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (ticket.status == TicketStatus.approved)
                    TextButton.icon(
                      onPressed: () => _showDeleteConfirmation(context, ticket),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(TicketStatus status) {
    Color color;
    String label;

    switch (status) {
      case TicketStatus.approved:
        color = Colors.green;
        label = 'Approved';
        break;
      case TicketStatus.checkedOut:
        color = Colors.orange;
        label = 'Checked Out';
        break;
      case TicketStatus.pending:
        color = Colors.blue;
        label = 'Pending';
        break;
      default:
        color = Colors.grey;
        label = 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Ticket ticket) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this ticket?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _ticketService.deleteTicket(ticket.id);
                  if (context.mounted) {
                    Navigator.pop(dialogContext);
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
