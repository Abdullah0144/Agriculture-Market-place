import 'package:flutter/material.dart';
import '../../widgets/top_appbar.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopAppBar(title: 'Help & FAQ'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [
            Text('Help & FAQ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Text('Q: How to post a crop?\nA: Go to Farmer Home and tap +.'),
            SizedBox(height: 8),
            Text('Q: How to contact support?\nA: Use the Contact Support option.'),
          ],
        ),
      ),
    );
  }
}
