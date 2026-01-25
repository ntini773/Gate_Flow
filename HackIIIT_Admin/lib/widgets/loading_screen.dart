
import 'package:flutter/material.dart';

class LoadingScreen extends StatelessWidget {
  final String message;
  const LoadingScreen({Key? key, this.message = "Loading..."}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
    );
  }
}
