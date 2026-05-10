import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/mother.dart';
import '../models/home_visit.dart';
import '../services/local_storage_service.dart';
import 'add_home_visit_screen.dart';

class MotherDashboardScreen extends StatefulWidget {
  final Mother mother;

  const MotherDashboardScreen({
    super.key,
    required this.mother,
  });

  @override
  State<MotherDashboardScreen> createState() => _MotherDashboardScreenState();
}

class _MotherDashboardScreenState extends State<MotherDashboardScreen> {
  List<HomeVisit> visits = [];

  @override
  void initState() {
    super.initState();
    loadVisits();
  }

  void loadVisits() {
    setState(() {
      visits = LocalStorageService.getVisitsByMother(widget.mother.id);
    });
  }

  Future<void> openAddHomeVisit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddHomeVisitScreen(mother: widget.mother),
      ),
    );

    loadVisits();
  }

  Color riskColor(String risk) {
    if (risk == 'High Risk') return Colors.red;
    if (risk == 'Medium Risk') return Colors.orange;
    return Colors.green;
  }

  Color riskBackground(String risk) {
    if (risk == 'High Risk') return Colors.red.shade50;
    if (risk == 'Medium Risk') return Colors.orange.shade50;
    return Colors.green.shade50;
  }

  @override
  Widget build(BuildContext context) {
    final dob = DateFormat('dd/MM/yyyy').format(widget.mother.dob);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mother Dashboard'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      Colors.teal.shade600,
                      Colors.teal.shade400,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.pregnant_woman,
                      size: 60,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.mother.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'DOB: $dob | Age: ${widget.mother.age} years',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: infoCard(
                    title: 'Pregnancies',
                    value: '${widget.mother.numberOfPregnancies}',
                    icon: Icons.family_restroom,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: infoCard(
                    title: 'Miscarriages',
                    value: '${widget.mother.numberOfMiscarriages}',
                    icon: Icons.medical_information,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Home Visit',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: openAddHomeVisit,
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Home Visits',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${visits.length} visits',
                    style: const TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            visits.isEmpty
                ? Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Icon(
                      Icons.home_filled,
                      size: 55,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No home visits recorded yet.',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap Add Home Visit to record the first screening.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visits.length,
              itemBuilder: (context, index) {
                final visit = visits[index];
                final visitDate =
                DateFormat('dd/MM/yyyy').format(visit.visitDate);

                final color = riskColor(visit.riskLevel);

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    decoration: BoxDecoration(
                      color: riskBackground(visit.riskLevel),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: color,
                        width: 1.5,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        backgroundColor: color,
                        child: const Icon(
                          Icons.medical_services,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        'Visit Date: $visitDate',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'BP: ${visit.systolicBp}/${visit.diastolicBp}\n'
                              'Temperature: ${visit.temperature}°C\n'
                              'Blood Sugar: ${visit.bloodSugar}\n'
                              'Gestational Age: ${visit.gestationalAgeWeeks} weeks\n'
                              'Risk Level: ${visit.riskLevel}',
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          visit.riskLevel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget infoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: Colors.teal, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}