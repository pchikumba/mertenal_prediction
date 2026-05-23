import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/mother.dart';
import '../services/local_storage_service.dart';
import 'mother_dashboard_screen.dart';

class AddMotherScreen extends StatefulWidget {
  const AddMotherScreen({super.key});

  @override
  State<AddMotherScreen> createState() => _AddMotherScreenState();
}

class _AddMotherScreenState extends State<AddMotherScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final dobController = TextEditingController();

  final gravidityController = TextEditingController();
  final parityController = TextEditingController();
  final miscarriagesController = TextEditingController();

  DateTime? selectedDob;

  bool previousPregnancyComplications = false;
  bool previousPreeclampsia = false;
  bool previousGestationalDiabetes = false;
  bool previousStillbirth = false;
  bool previousPretermBirth = false;
  bool previousCSection = false;

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDob = date;
        dobController.text = '${date.day}/${date.month}/${date.year}';
      });
    }
  }

  Future<void> saveMother() async {
    if (firstNameController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty ||
        selectedDob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill first name, last name and DOB'),
        ),
      );
      return;
    }

    final gravidity = int.tryParse(gravidityController.text.trim()) ?? 0;
    final parity = int.tryParse(parityController.text.trim()) ?? 0;
    final miscarriages = int.tryParse(miscarriagesController.text.trim()) ?? 0;

    if (parity > gravidity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Live births cannot be greater than total pregnancies'),
        ),
      );
      return;
    }

    final mother = Mother(
      id: const Uuid().v4(),
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      dob: selectedDob!,
      gravidity: gravidity,
      parity: parity,
      numberOfMiscarriages: miscarriages,
      previousPregnancyComplications: previousPregnancyComplications,
      previousPreeclampsia: previousPreeclampsia,
      previousGestationalDiabetes: previousGestationalDiabetes,
      previousStillbirth: previousStillbirth,
      previousPretermBirth: previousPretermBirth,
      previousCSection: previousCSection,
    );

    await LocalStorageService.saveMother(mother);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MotherDashboardScreen(mother: mother),
      ),
    );
  }

  Widget numberField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    dobController.dispose();
    gravidityController.dispose();
    parityController.dispose();
    miscarriagesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Mother'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            sectionTitle('Mother Details'),

            TextField(
              controller: firstNameController,
              decoration: const InputDecoration(
                labelText: 'First Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: lastNameController,
              decoration: const InputDecoration(
                labelText: 'Last Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: dobController,
              readOnly: true,
              onTap: pickDate,
              decoration: const InputDecoration(
                labelText: 'Date of Birth',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_month),
              ),
            ),

            const SizedBox(height: 20),

            sectionTitle('Pregnancy History'),

            numberField('Gravidity / Number of Pregnancies', gravidityController),

            const SizedBox(height: 12),

            numberField('Parity / Number of Live Births', parityController),

            const SizedBox(height: 12),

            numberField('Number of Miscarriages', miscarriagesController),

            const SizedBox(height: 12),

            SwitchListTile(
              title: const Text('Previous Pregnancy Complications?'),
              value: previousPregnancyComplications,
              onChanged: (value) {
                setState(() {
                  previousPregnancyComplications = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Previous Pre-eclampsia?'),
              value: previousPreeclampsia,
              onChanged: (value) {
                setState(() {
                  previousPreeclampsia = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Previous Gestational Diabetes?'),
              value: previousGestationalDiabetes,
              onChanged: (value) {
                setState(() {
                  previousGestationalDiabetes = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Previous Stillbirth?'),
              value: previousStillbirth,
              onChanged: (value) {
                setState(() {
                  previousStillbirth = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Previous Preterm Birth?'),
              value: previousPretermBirth,
              onChanged: (value) {
                setState(() {
                  previousPretermBirth = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Previous C-Section?'),
              value: previousCSection,
              onChanged: (value) {
                setState(() {
                  previousCSection = value;
                });
              },
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Save Mother'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: saveMother,
            ),
          ],
        ),
      ),
    );
  }
}
