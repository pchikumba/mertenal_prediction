import 'package:flutter/material.dart';

import '../models/mother.dart';
import '../services/local_storage_service.dart';
import 'mother_dashboard_screen.dart';

class MotherListScreen extends StatefulWidget {
  const MotherListScreen({super.key});

  @override
  State<MotherListScreen> createState() => _MotherListScreenState();
}

class _MotherListScreenState extends State<MotherListScreen> {
  List<Mother> mothers = [];

  @override
  void initState() {
    super.initState();
    loadMothers();
  }

  void loadMothers() {
    setState(() {
      mothers = LocalStorageService.getMothers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registered Mothers'),
      ),
      body: mothers.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.pregnant_woman,
                    size: 70,
                    color: Colors.teal,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No mothers registered yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add a new mother from the home page to begin recording home visits.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: mothers.length,
        itemBuilder: (context, index) {
          final mother = mothers[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MotherDashboardScreen(mother: mother),
                  ),
                ).then((_) => loadMothers());
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.pregnant_woman,
                        color: Colors.teal,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mother.fullName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Age: ${mother.maternalAge} years',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Gravidity: ${mother.gravidity} | Parity: ${mother.parity} | Miscarriages: ${mother.numberOfMiscarriages}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Previous complications: ${mother.previousPregnancyComplications ? 'Yes' : 'No'}",
                            style: TextStyle(
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.teal,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
