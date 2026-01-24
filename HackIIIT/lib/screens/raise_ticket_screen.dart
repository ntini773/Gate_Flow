import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/ticket_service.dart';

class RaiseTicketScreen extends StatefulWidget {
  final UserModel user;

  const RaiseTicketScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends State<RaiseTicketScreen> {
  final _ticketService = TicketService();
  bool _isOutpass = true; // true for outpass, false for visitor

  // Outpass form controllers
  final _destinationController = TextEditingController();
  final _numberOfDaysController = TextEditingController();
  final _roomNoController = TextEditingController();
  final _laptopSerialNoController = TextEditingController();
  final _laptopModelController = TextEditingController();

  // Visitor form controllers
  final _visitorNameController = TextEditingController();
  final _visitorRelationController = TextEditingController();
  DateTime? _visitorEntryDate;

  bool _isLoading = false;

  @override
  void dispose() {
    _destinationController.dispose();
    _numberOfDaysController.dispose();
    _roomNoController.dispose();
    _laptopSerialNoController.dispose();
    _laptopModelController.dispose();
    _visitorNameController.dispose();
    _visitorRelationController.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (_isOutpass) {
      if (_destinationController.text.isEmpty ||
          _numberOfDaysController.text.isEmpty ||
          _roomNoController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all required fields')),
        );
        return;
      }
    } else {
      if (_visitorNameController.text.isEmpty ||
          _visitorRelationController.text.isEmpty ||
          _visitorEntryDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all required fields')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      String ticketId;
      if (_isOutpass) {
        ticketId = await _ticketService.createOutpassTicket(
          studentId: widget.user.uid,
          studentName: widget.user.name,
          rollNo: widget.user.rollNumber,
          destination: _destinationController.text,
          numberOfDays: int.parse(_numberOfDaysController.text),
          roomNo: _roomNoController.text,
          laptopSerialNo: _laptopSerialNoController.text.isEmpty
              ? null
              : _laptopSerialNoController.text,
          laptopModel: _laptopModelController.text.isEmpty
              ? null
              : _laptopModelController.text,
        );
      } else {
        ticketId = await _ticketService.createVisitorTicket(
          studentId: widget.user.uid,
          studentName: widget.user.name,
          rollNo: widget.user.rollNumber,
          visitorName: _visitorNameController.text,
          visitorRelation: _visitorRelationController.text,
          visitorEntryDate: _visitorEntryDate!,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket raised successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Raise Ticket'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Outpass (Self)')),
                ButtonSegment(value: false, label: Text('Visitor (Parent)')),
              ],
              selected: {_isOutpass},
              onSelectionChanged: (Set<bool> selection) {
                setState(() => _isOutpass = selection.first);
              },
            ),
            const SizedBox(height: 24),
            if (_isOutpass) _buildOutpassForm() else _buildVisitorForm(),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitTicket,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Raise Ticket'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutpassForm() {
    return Column(
      children: [
        TextField(
          controller: _destinationController,
          decoration: const InputDecoration(
            labelText: 'Destination',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _numberOfDaysController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Number of Days',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _roomNoController,
          decoration: const InputDecoration(
            labelText: 'Room Number',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _laptopSerialNoController,
          decoration: const InputDecoration(
            labelText: 'Laptop Serial Number (Optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _laptopModelController,
          decoration: const InputDecoration(
            labelText: 'Laptop Model (Optional)',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildVisitorForm() {
    return Column(
      children: [
        TextField(
          controller: _visitorNameController,
          decoration: const InputDecoration(
            labelText: 'Parent/Visitor Name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _visitorRelationController,
          decoration: const InputDecoration(
            labelText: 'Relation (e.g., Father, Mother)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        ListTile(
          title: Text(_visitorEntryDate == null
              ? 'Select Entry Date'
              : 'Entry Date: ${_visitorEntryDate!.day}/${_visitorEntryDate!.month}/${_visitorEntryDate!.year}'),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 30)),
            );
            if (date != null) {
              setState(() => _visitorEntryDate = date);
            }
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: Colors.grey),
          ),
        ),
      ],
    );
  }
}