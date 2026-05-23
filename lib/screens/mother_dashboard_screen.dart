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
    final normalizedRisk = risk.toUpperCase().replaceAll(' ', '_');

    if (normalizedRisk == 'HIGH_RISK') return Colors.red;
    if (normalizedRisk == 'MEDIUM_RISK') return Colors.orange;
    if (normalizedRisk == 'LOW_RISK') return Colors.green;

    return Colors.grey;
  }

  Color riskBackground(String risk) {
    final normalizedRisk = risk.toUpperCase().replaceAll(' ', '_');

    if (normalizedRisk == 'HIGH_RISK') return Colors.red.shade50;
    if (normalizedRisk == 'MEDIUM_RISK') return Colors.orange.shade50;
    if (normalizedRisk == 'LOW_RISK') return Colors.green.shade50;

    return Colors.grey.shade100;
  }

  String formatRiskLevel(String risk) {
    if (risk.trim().isEmpty) return 'UNKNOWN';
    return risk.replaceAll('_', ' ');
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
                      'DOB: $dob | Age: ${widget.mother.maternalAge} years',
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
                    title: 'Gravidity',
                    value: '${widget.mother.gravidity}',
                    icon: Icons.family_restroom,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: infoCard(
                    title: 'Parity',
                    value: '${widget.mother.parity}',
                    icon: Icons.child_care,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: infoCard(
                    title: 'Miscarriages',
                    value: '${widget.mother.numberOfMiscarriages}',
                    icon: Icons.medical_information,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: infoCard(
                    title: 'C-Section History',
                    value: widget.mother.previousCSection ? 'Yes' : 'No',
                    icon: Icons.local_hospital,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            pregnancyHistoryCard(),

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
                ? emptyVisitsCard()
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
                          'BP: ${visit.systolicBp}/${visit.diastolicBp} mmHg\n'
                              'Temperature: ${visit.temperatureC}°C\n'
                              'Blood Sugar: ${visit.bloodSugarMmolL} mmol/L\n'
                              //'Hemoglobin: ${visit.hemoglobinGdl} g/dL\n'
                              'Gestational Age: ${visit.gestationalAgeWeeks} weeks\n'
                              'Confidence: ${(visit.confidence * 100).toStringAsFixed(2)}%\n'
                              'Risk Level: ${formatRiskLevel(visit.riskLevel)}',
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
                          formatRiskLevel(visit.riskLevel),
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

  Widget pregnancyHistoryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pregnancy History',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            historyRow(
              'Previous pregnancy complications',
              widget.mother.previousPregnancyComplications,
            ),
            historyRow('Previous preeclampsia', widget.mother.previousPreeclampsia),
            historyRow(
              'Previous gestational diabetes',
              widget.mother.previousGestationalDiabetes,
            ),
            historyRow('Previous stillbirth', widget.mother.previousStillbirth),
            historyRow('Previous preterm birth', widget.mother.previousPretermBirth),
          ],
        ),
      ),
    );
  }

  Widget historyRow(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            value ? Icons.check_circle : Icons.cancel,
            color: value ? Colors.red : Colors.grey,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(value ? 'Yes' : 'No'),
        ],
      ),
    );
  }

  Widget emptyVisitsCard() {
    return Card(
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
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
