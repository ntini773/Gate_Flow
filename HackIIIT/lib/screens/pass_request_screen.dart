import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import 'student_qr_screen.dart';

class PassRequestScreen extends StatefulWidget {
  @override
  _PassRequestScreenState createState() => _PassRequestScreenState();
}

class _PassRequestScreenState extends State<PassRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _db = DatabaseService();
  
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _daysController = TextEditingController(text: "1");
  
  bool _isLoading = false;

  void _submitRequest() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final user = Provider.of<User?>(context, listen: false);
        if (user == null) return;

        int days = int.tryParse(_daysController.text) ?? 1;
        DateTime returnDate = DateTime.now().add(Duration(days: days));

        await _db.createOutPass(
          uid: user.uid,
          destination: _destinationController.text.trim(),
          purpose: _purposeController.text.trim(),
          expectedReturnTime: Timestamp.fromDate(returnDate),
        );

        // Success - Navigate to QR Screen to show status
        Navigator.pop(context); // Remove request form
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => StudentQrScreen())
        );

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Request Out-Pass")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _destinationController,
                decoration: InputDecoration(
                  labelText: "Destination",
                  hintText: "e.g., Hospital, Home, Market",
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val!.isEmpty ? "Required" : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _purposeController,
                decoration: InputDecoration(
                  labelText: "Purpose",
                  hintText: "Reason for leaving",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) => val!.isEmpty ? "Required" : null,
              ),
               SizedBox(height: 16),
              TextFormField(
                controller: _daysController,
                decoration: InputDecoration(
                  labelText: "Number of Days",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (val) => (int.tryParse(val ?? '') ?? 0) <= 0 ? "Invalid" : null,
              ),
              SizedBox(height: 24),
              _isLoading 
              ? CircularProgressIndicator()
              : SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitRequest,
                    style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
                    child: Text("Submit Request"),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
