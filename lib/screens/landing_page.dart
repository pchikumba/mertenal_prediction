import 'package:flutter/material.dart';

import 'add_mother_screen.dart';
import 'mother_list_screen.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maternal Health Assistant'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.pregnant_woman, size: 90, color: Colors.teal),

            const SizedBox(height: 20),

            const Text(
              'Village Health Worker Portal',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 40),

            ElevatedButton.icon(
              icon: const Icon(Icons.person_add),
              label: const Text('Add New Mother'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddMotherScreen()),
                );
              },
            ),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              icon: const Icon(Icons.list),
              label: const Text('View Mothers List'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MotherListScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}