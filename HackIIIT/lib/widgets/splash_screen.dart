
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Can replace with app logo asset later
            Icon(Icons.school, size: 80, color: Colors.blue), 
            SizedBox(height: 20),
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text("Tip: Don't forget your gadget declaration!", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
