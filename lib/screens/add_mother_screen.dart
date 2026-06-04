import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../models/mother.dart';
import '../services/local_storage_service.dart';
import '../constants//app_colors.dart';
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
  Village? selectedVillage;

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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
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
        selectedDob == null ||
        selectedVillage == null) {
      showMessage('Please fill first name, last name, DOB and Village');
      return;
    }

    final gravidity = int.tryParse(gravidityController.text.trim()) ?? 0;
    final parity = int.tryParse(parityController.text.trim()) ?? 0;
    final miscarriages = int.tryParse(miscarriagesController.text.trim()) ?? 0;

    if (gravidity < 0 || parity < 0 || miscarriages < 0) {
      showMessage('Pregnancy history values cannot be negative');
      return;
    }

    if (parity > gravidity) {
      showMessage('Live births cannot be greater than total pregnancies');
      return;
    }

    if (miscarriages > gravidity) {
      showMessage('Miscarriages cannot be greater than total pregnancies');
      return;
    }

    final mother = Mother(
      id: const Uuid().v4(),
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      dob: selectedDob!,
      village: selectedVillage!,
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

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 13,
      ),
      prefixIcon: icon == null
          ? null
          : Icon(
        icon,
        color: AppColors.primary,
        size: 20,
      ),
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.primary.withOpacity(0.18),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget textField({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: inputDecoration(label, icon: icon),
    );
  }

  Widget numberField(String label, TextEditingController controller) {
    return textField(
      label: label,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
      ],
    );
  }
  Widget villageDropdown() {
    return DropdownButtonFormField<Village>(
      value: selectedVillage,
      isExpanded: true,
      decoration: inputDecoration(
        'Village',
        icon: Icons.location_on,
      ),
      items: Village.values.map((village) {
        return DropdownMenuItem<Village>(
          value: village,
          child: Text(village.label),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedVillage = value;
        });
      },
    );
  }

  Widget sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.primaryLight,
                child: Icon(
                  icon,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget complicationChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      checkmarkColor: Colors.white,
      selectedColor: AppColors.accent,
      backgroundColor: AppColors.background,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textDark,
        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
        fontSize: 13,
      ),
      side: BorderSide(
        color: selected
            ? AppColors.accent
            : AppColors.primary.withOpacity(0.18),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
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
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Add New Mother'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
        child: Column(
          children: [
            sectionCard(
              title: 'Mother Details',
              icon: Icons.pregnant_woman,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: textField(
                        label: 'First Name',
                        controller: firstNameController,
                        icon: Icons.person,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: textField(
                        label: 'Last Name',
                        controller: lastNameController,
                        icon: Icons.person_outline,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: dobController,
                  readOnly: true,
                  onTap: pickDate,
                  decoration: inputDecoration(
                    'Date of Birth',
                    icon: Icons.calendar_month,
                  ).copyWith(
                    suffixIcon: const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                villageDropdown(),
              ],
            ),

            sectionCard(
              title: 'Pregnancy History',
              icon: Icons.favorite,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: numberField(
                        'Gravidity',
                        gravidityController,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: numberField(
                        'Parity',
                        parityController,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                numberField(
                  'Miscarriages',
                  miscarriagesController,
                ),
              ],
            ),

            sectionCard(
              title: 'Previous Complications',
              icon: Icons.health_and_safety,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      complicationChip(
                        label: 'Complications',
                        selected: previousPregnancyComplications,
                        onSelected: (value) {
                          setState(() {
                            previousPregnancyComplications = value;
                          });
                        },
                      ),
                      complicationChip(
                        label: 'Pre-eclampsia',
                        selected: previousPreeclampsia,
                        onSelected: (value) {
                          setState(() {
                            previousPreeclampsia = value;
                          });
                        },
                      ),
                      complicationChip(
                        label: 'Gestational Diabetes',
                        selected: previousGestationalDiabetes,
                        onSelected: (value) {
                          setState(() {
                            previousGestationalDiabetes = value;
                          });
                        },
                      ),
                      complicationChip(
                        label: 'Stillbirth',
                        selected: previousStillbirth,
                        onSelected: (value) {
                          setState(() {
                            previousStillbirth = value;
                          });
                        },
                      ),
                      complicationChip(
                        label: 'Preterm Birth',
                        selected: previousPretermBirth,
                        onSelected: (value) {
                          setState(() {
                            previousPretermBirth = value;
                          });
                        },
                      ),
                      complicationChip(
                        label: 'C-Section',
                        selected: previousCSection,
                        onSelected: (value) {
                          setState(() {
                            previousCSection = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.background,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.save),
            label: const Text(
              'Save Mother',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 2,
            ),
            onPressed: saveMother,
          ),
        ),
      ),
    );
  }
}