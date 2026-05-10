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

  final pregnanciesController = TextEditingController();
  final liveBirthsController = TextEditingController();
  final miscarriagesController = TextEditingController();

  DateTime? selectedDob;

  bool previousCSection = false;
  bool previousPregnancyComplications = false;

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
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        selectedDob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill first name, last name and DOB')),
      );
      return;
    }

    final mother = Mother(
      id: const Uuid().v4(),
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      dob: selectedDob!,
      numberOfPregnancies: int.tryParse(pregnanciesController.text) ?? 0,
      numberOfLiveBirths: int.tryParse(liveBirthsController.text) ?? 0,
      numberOfMiscarriages: int.tryParse(miscarriagesController.text) ?? 0,
      previousCSection: previousCSection,
      previousPregnancyComplications: previousPregnancyComplications,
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

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    dobController.dispose();
    pregnanciesController.dispose();
    liveBirthsController.dispose();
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

            numberField('Number of Pregnancies', pregnanciesController),

            const SizedBox(height: 12),

            numberField('Number of Live Births', liveBirthsController),

            const SizedBox(height: 12),

            numberField('Number of Miscarriages', miscarriagesController),

            const SizedBox(height: 12),

            SwitchListTile(
              title: const Text('Previous C-Section?'),
              value: previousCSection,
              onChanged: (value) {
                setState(() {
                  previousCSection = value;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Previous Pregnancy Complications?'),
              value: previousPregnancyComplications,
              onChanged: (value) {
                setState(() {
                  previousPregnancyComplications = value;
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