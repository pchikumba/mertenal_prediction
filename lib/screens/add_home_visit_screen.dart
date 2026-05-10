import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/mother.dart';
import '../models/home_visit.dart';
import '../services/local_storage_service.dart';

class AddHomeVisitScreen extends StatefulWidget {
  final Mother mother;

  const AddHomeVisitScreen({super.key, required this.mother});

  @override
  State<AddHomeVisitScreen> createState() => _AddHomeVisitScreenState();
}

class _AddHomeVisitScreenState extends State<AddHomeVisitScreen> {
  final systolicController = TextEditingController();
  final diastolicController = TextEditingController();
  final temperatureController = TextEditingController();
  final bloodSugarController = TextEditingController();
  final gestationalAgeController = TextEditingController();

  bool headache = false;
  bool dizziness = false;
  bool bleeding = false;
  bool swelling = false;
  bool abdominalPain = false;

  String result = '';
  String recommendation = '';

  String predictRiskLevel({
    required int systolic,
    required int diastolic,
    required double temperature,
    required double bloodSugar,
  }) {
    if (systolic >= 140 ||
        diastolic >= 90 ||
        temperature >= 38 ||
        bloodSugar >= 7.8 ||
        widget.mother.age < 18 ||
        widget.mother.age > 35 ||
        bleeding ||
        swelling ||
        abdominalPain ||
        widget.mother.previousPregnancyComplications) {
      return 'High Risk';
    }

    if (systolic >= 130 ||
        diastolic >= 85 ||
        temperature >= 37.5 ||
        headache ||
        dizziness) {
      return 'Medium Risk';
    }

    return 'Low Risk';
  }

  String getRecommendation(String riskLevel) {
    if (riskLevel == 'High Risk') {
      return 'Refer the mother to a health facility urgently.';
    } else if (riskLevel == 'Medium Risk') {
      return 'Monitor closely and consider clinic referral.';
    } else {
      return 'Continue routine monitoring.';
    }
  }

  Future<void> saveVisit() async {
    final systolic = int.tryParse(systolicController.text) ?? 0;
    final diastolic = int.tryParse(diastolicController.text) ?? 0;
    final temperature = double.tryParse(temperatureController.text) ?? 0;
    final bloodSugar = double.tryParse(bloodSugarController.text) ?? 0;
    final gestationalAge = int.tryParse(gestationalAgeController.text) ?? 0;

    final riskLevel = predictRiskLevel(
      systolic: systolic,
      diastolic: diastolic,
      temperature: temperature,
      bloodSugar: bloodSugar,
    );

    final advice = getRecommendation(riskLevel);

    final visit = HomeVisit(
      id: const Uuid().v4(),
      motherId: widget.mother.id,
      visitDate: DateTime.now(),
      systolicBp: systolic,
      diastolicBp: diastolic,
      temperature: temperature,
      bloodSugar: bloodSugar,
      gestationalAgeWeeks: gestationalAge,
      headache: headache,
      dizziness: dizziness,
      bleeding: bleeding,
      swelling: swelling,
      abdominalPain: abdominalPain,
      riskLevel: riskLevel,
      recommendation: advice,
    );

    await LocalStorageService.saveHomeVisit(visit);

    setState(() {
      result = riskLevel;
      recommendation = advice;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Home visit saved successfully')),
    );

    Navigator.pop(context);
  }

  Widget inputField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget symptomSwitch(String label, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  void dispose() {
    systolicController.dispose();
    diastolicController.dispose();
    temperatureController.dispose();
    bloodSugarController.dispose();
    gestationalAgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Home Visit'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              widget.mother.fullName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            Text('Age: ${widget.mother.age} years'),

            const SizedBox(height: 20),

            inputField('Systolic Blood Pressure', systolicController),
            const SizedBox(height: 12),

            inputField('Diastolic Blood Pressure', diastolicController),
            const SizedBox(height: 12),

            inputField('Body Temperature', temperatureController),
            const SizedBox(height: 12),

            inputField('Blood Sugar Level', bloodSugarController),
            const SizedBox(height: 12),

            inputField('Gestational Age in Weeks', gestationalAgeController),
            const SizedBox(height: 12),

            symptomSwitch('Headache?', headache, (value) {
              setState(() => headache = value);
            }),

            symptomSwitch('Dizziness?', dizziness, (value) {
              setState(() => dizziness = value);
            }),

            symptomSwitch('Bleeding?', bleeding, (value) {
              setState(() => bleeding = value);
            }),

            symptomSwitch('Swelling?', swelling, (value) {
              setState(() => swelling = value);
            }),

            symptomSwitch('Abdominal Pain?', abdominalPain, (value) {
              setState(() => abdominalPain = value);
            }),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Save Visit & Predict Risk'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: saveVisit,
            ),
          ],
        ),
      ),
    );
  }
}