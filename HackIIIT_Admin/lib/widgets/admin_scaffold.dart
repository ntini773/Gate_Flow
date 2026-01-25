import 'package:flutter/material.dart';

class AdminScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? floatingActionButton;

  const AdminScaffold({
    Key? key,
    required this.title,
    required this.body,
    this.floatingActionButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5FA), // Light grey background
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          // 1. Purple Header Background
          Container(
            height: 180, // Shorter than dashboard
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2C1F63), Color(0xFF4B39A0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // 2. Custom App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: 48), // Balance for back button
                    ],
                  ),
                ),
                
                // 3. Main Content
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 16),
                    // If the body is a scrollable view (like ListView), it should handle itself.
                    // If users pass a non-scrollable column, they might need to wrap in scroll view or we do it here.
                    // For flexibility, we pass 'body' directly but wrapped in a Container for margins.
                    // Actually, we should probably allow the body to overlap or sit nicely. 
                    // Let's just put it in a column below the header for now, 
                    // or let the body contain Expanded/Flexible.
                    child: body,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
