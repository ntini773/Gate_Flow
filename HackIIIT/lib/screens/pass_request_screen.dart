import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';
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
  final TextEditingController _daysController = TextEditingController(
    text: "1",
  );

  // Feature 1: Gadgets
  final List<Map<String, TextEditingController>> _gadgetsControllers = [];

  bool _isLoading = false;
  bool _checkingActive = true;
  String? _blockMessage;

  @override
  void initState() {
    super.initState();
    _checkActivePass();
  }

  void _checkActivePass() {
    // Feature 2: Active Pass Blocking
    final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
    final user = authProvider.firebaseUser;
    
    if (user != null) {
      // Listen to the stream just once or grab latest
      _db.getUserPasses(user.uid).first.then((passes) {
        if (mounted) {
          setState(() {
            _checkingActive = false;
            // ... logic continues ...
            if (passes.isNotEmpty) {
              final last = passes.first;
              if (last.status != 'returned_to_hostel' &&
                  last.status != 'expired' &&
                  last.status != 'cancelled') {
                _blockMessage =
                    "You already have an active pass.\nYou cannot generate a new one until the current one is returned or expired.";
              }
            }
          });
        }
      });
    }
  }

  void _addGadget() {
    setState(() {
      _gadgetsControllers.add({
        'name': TextEditingController(),
        'serial': TextEditingController(),
      });
    });
  }

  void _removeGadget(int index) {
    setState(() {
      _gadgetsControllers.removeAt(index);
    });
  }

  void _submitRequest() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
        final user = authProvider.firebaseUser;
        
        if (user == null) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User not found')));
           return;
        }

        int days = int.tryParse(_daysController.text) ?? 1;
        DateTime returnDate = DateTime.now().add(Duration(days: days));

        // Collect Gadgets
        List<Map<String, String>> gadgets =
            _gadgetsControllers
                .map(
                  (g) => {
                    'name': g['name']!.text.trim(),
                    'serial': g['serial']!.text.trim(),
                  },
                )
                .where((g) => g['name']!.isNotEmpty)
                .toList();

        await _db.createOutPass(
          uid: user.uid,
          destination: _destinationController.text.trim(),
          purpose: _purposeController.text.trim(),
          expectedReturnTime: Timestamp.fromDate(returnDate),
          gadgets: gadgets,
        );

        // Success - Navigate to QR Screen to show status
        Navigator.pop(context); // Remove request form
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => StudentQrScreen()),
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingActive)
      return Scaffold(body: Center(child: CircularProgressIndicator()));

    if (_blockMessage != null) {
      return Scaffold(
        appBar: AppBar(title: Text("Request Out-Pass")),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block, size: 60, color: Colors.red),
                SizedBox(height: 20),
                Text(
                  "Active Pass Exists",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(_blockMessage!, textAlign: TextAlign.center),
                SizedBox(height: 20),
                ElevatedButton(
                  child: Text("View Active Pass"),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => StudentQrScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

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
                validator:
                    (val) =>
                        (int.tryParse(val ?? '') ?? 0) <= 0 ? "Invalid" : null,
              ),
              SizedBox(height: 24),

              // Gadgets Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Gadgets Declaration",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: Colors.blue),
                    onPressed: _addGadget,
                  ),
                ],
              ),
              ..._gadgetsControllers.asMap().entries.map((entry) {
                int idx = entry.key;
                var controllers = entry.value;
                return Card(
                  margin: EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controllers['name'],
                            decoration: InputDecoration(
                              labelText: "Gadget Name (e.g. Laptop)",
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: controllers['serial'],
                            decoration: InputDecoration(
                              labelText: "Serial/Model",
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeGadget(idx),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              SizedBox(height: 24),
              _isLoading
                  ? CircularProgressIndicator()
                  : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitRequest,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.all(16),
                      ),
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
