import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/visitor_pass_model.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class VisitorPassRequestScreen extends StatefulWidget {
  @override
  _VisitorPassRequestScreenState createState() =>
      _VisitorPassRequestScreenState();
}

class _VisitorPassRequestScreenState extends State<VisitorPassRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _db = DatabaseService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _visitorCountController = TextEditingController(
    text: "1",
  );
  final TextEditingController _purposeController = TextEditingController();

  DateTime _plannedDate = DateTime.now();
  TimeOfDay _plannedTime = TimeOfDay.now();
  int _durationHours = 2; // Default duration

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _plannedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );
    if (picked != null) setState(() => _plannedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _plannedTime,
    );
    if (picked != null) setState(() => _plannedTime = picked);
  }

  void _submitRequest() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
        final userId = authProvider.currentUserId;
        
        if (userId == null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User not found")));
          return;
        }

        // Construct Planned Entry Timestamp
        final dt = DateTime(
          _plannedDate.year,
          _plannedDate.month,
          _plannedDate.day,
          _plannedTime.hour,
          _plannedTime.minute,
        );

        final expiry = dt.add(Duration(hours: _durationHours));

        final newPass = VisitorPassModel(
          id: '', 
          studentUid: userId,
          visitorName: _nameController.text.trim(),
          visitorPhone: _phoneController.text.trim(),
          visitPurpose: _purposeController.text.trim(),
          plannedEntryTime: Timestamp.fromDate(dt),
          estimatedDurationHours: _durationHours,
          validityExpiryTime: Timestamp.fromDate(expiry),
          status: 'created',
          logs: {},
          createdAt: Timestamp.now(),
          visitorCount: int.tryParse(_visitorCountController.text) ?? 1,
        );

        await _db.createVisitorPass(newPass);

        Navigator.pop(context); // Go back to dashboard
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text("New Visitor Pass"),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.sunsetGradient)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader("Visitor Details"),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: "Visitor Name",
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (val) => val!.isEmpty ? "Required" : null,
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _phoneController,
                              decoration: InputDecoration(
                                labelText: "Phone",
                                prefixIcon: Icon(Icons.phone),
                              ),
                              keyboardType: TextInputType.phone,
                              validator: (val) => val!.isEmpty ? "Required" : null,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: _visitorCountController,
                              decoration: InputDecoration(
                                labelText: "Count",
                                prefixIcon: Icon(Icons.people_alt),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (val) => (int.tryParse(val ?? '') ?? 0) <= 0 ? "Invalid" : null,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _purposeController,
                        decoration: InputDecoration(
                          labelText: "Purpose of Visit",
                          prefixIcon: Icon(Icons.assignment),
                        ),
                        maxLines: 2,
                        validator: (val) => val!.isEmpty ? "Required" : null,
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),
              _buildSectionHeader("Schedule & Duration"),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTimePickerButton(
                              icon: Icons.calendar_today,
                              label: "${_plannedDate.toLocal()}".split(' ')[0],
                              onTap: _pickDate,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: _buildTimePickerButton(
                              icon: Icons.access_time,
                              label: _plannedTime.format(context),
                              onTap: _pickTime,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _durationHours,
                        decoration: InputDecoration(
                          labelText: "Estimated Duration",
                          prefixIcon: Icon(Icons.timer),
                        ),
                        items: [1, 2, 4, 8, 24]
                            .map((h) => DropdownMenuItem(value: h, child: Text("$h Hours")))
                            .toList(),
                        onChanged: (val) => setState(() => _durationHours = val!),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitRequest,
                  // Theme handles style
                  child: _isLoading 
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Generate Pass"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
      ),
    );
  }

  Widget _buildTimePickerButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryDark, size: 20),
            SizedBox(width: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
