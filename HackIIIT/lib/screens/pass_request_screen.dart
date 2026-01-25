import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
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
        Navigator.push(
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
        appBar: AppBar(
          title: Text("Request Out-Pass"),
          flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.sunsetGradient)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block, size: 80, color: Colors.redAccent),
                SizedBox(height: 20),
                Text(
                  "Active Pass Exists",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                ),
                SizedBox(height: 10),
                Text(
                  _blockMessage!, 
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[700], fontSize: 16),
                ),
                SizedBox(height: 30),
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
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text("Request Out-Pass"),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.sunsetGradient)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _destinationController,
                        decoration: InputDecoration(
                          labelText: "Destination",
                          hintText: "e.g., Hospital, Home, Market",
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        validator: (val) => val!.isEmpty ? "Required" : null,
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _purposeController,
                        decoration: InputDecoration(
                          labelText: "Purpose",
                          hintText: "Reason for leaving",
                          prefixIcon: Icon(Icons.notes),
                        ),
                        maxLines: 3,
                        validator: (val) => val!.isEmpty ? "Required" : null,
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _daysController,
                        decoration: InputDecoration(
                          labelText: "Number of Days",
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        keyboardType: TextInputType.number,
                        validator:
                            (val) =>
                                (int.tryParse(val ?? '') ?? 0) <= 0 ? "Invalid" : null,
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 24),

              // Gadgets Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Gadgets Declaration",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                  ),
                  TextButton.icon(
                    icon: Icon(Icons.add_circle),
                    label: Text("Add"),
                    onPressed: _addGadget,
                  ),
                ],
              ),
              
              if (_gadgetsControllers.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text("No gadgets declared", style: TextStyle(color: Colors.grey)),
                ),

              ..._gadgetsControllers.asMap().entries.map((entry) {
                int idx = entry.key;
                var controllers = entry.value;
                return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controllers['name'],
                            decoration: InputDecoration(
                              labelText: "Gadget Name",
                              prefixIcon: Icon(Icons.laptop),
                              border: InputBorder.none, // Nested simple look
                            ),
                          ),
                        ),
                        Container(width: 1, height: 40, color: Colors.grey[300]),
                        Expanded(
                          child: TextField(
                            controller: controllers['serial'],
                            decoration: InputDecoration(
                              labelText: "Serial/Model",
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.only(left: 10),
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

              SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitRequest,
                  child: _isLoading 
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Submit Request"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
