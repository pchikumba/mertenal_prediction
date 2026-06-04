import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/mother.dart';
import '../models/home_visit.dart';
import '../services/local_storage_service.dart';
import '../services/maternal_health_ai_service.dart';

class AddHomeVisitScreen extends StatefulWidget {
  final Mother mother;

  const AddHomeVisitScreen({super.key, required this.mother});

  @override
  State<AddHomeVisitScreen> createState() => _AddHomeVisitScreenState();
}

class _AddHomeVisitScreenState extends State<AddHomeVisitScreen> {
  final _formKey = GlobalKey<FormState>();

  final systolicController = TextEditingController();
  final diastolicController = TextEditingController();
  final temperatureController = TextEditingController();
  final bloodSugarController = TextEditingController();
  final gestationalAgeController = TextEditingController();

  bool headache = false;
  bool dizziness = false;
  bool blurredVision = false;
  bool swelling = false;
  bool bleeding = false;
  bool abdominalPain = false;
  bool feverSymptoms = false;
  bool convulsions = false;
  bool vomiting = false;
  bool reducedFetalMovement = false;

  bool isSaving = false;

  Future<void> saveVisit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final systolic = int.parse(systolicController.text.trim());
      final diastolic = int.parse(diastolicController.text.trim());
      final temperatureC = double.parse(temperatureController.text.trim());
      final bloodSugarMmolL = double.parse(bloodSugarController.text.trim());
      final gestationalAgeWeeks = int.parse(gestationalAgeController.text.trim());

      final prediction = MaternalHealthAiService().predict(
        maternalAge: widget.mother.maternalAge,
        gestationalAgeWeeks: gestationalAgeWeeks,
        gravidity: widget.mother.gravidity,
        parity: widget.mother.parity,
        previousPregnancyComplications:
        widget.mother.previousPregnancyComplications,
        previousPreeclampsia: widget.mother.previousPreeclampsia,
        previousGestationalDiabetes:
        widget.mother.previousGestationalDiabetes,
        previousStillbirth: widget.mother.previousStillbirth,
        previousPretermBirth: widget.mother.previousPretermBirth,
        previousCSection: widget.mother.previousCSection,
        systolicBp: systolic.toDouble(),
        diastolicBp: diastolic.toDouble(),
        temperatureC: temperatureC,
        bloodSugarMmolL: bloodSugarMmolL,
        headache: headache,
        dizziness: dizziness,
        blurredVision: blurredVision,
        swelling: swelling,
        bleeding: bleeding,
        abdominalPain: abdominalPain,
        feverSymptoms: feverSymptoms,
        convulsions: convulsions,
        vomiting: vomiting,
        reducedFetalMovement: reducedFetalMovement,
      );

      final visit = HomeVisit(
        id: const Uuid().v4(),
        motherId: widget.mother.id,
        visitDate: DateTime.now(),
        gestationalAgeWeeks: gestationalAgeWeeks,
        systolicBp: systolic,
        diastolicBp: diastolic,
        temperatureC: temperatureC,
        bloodSugarMmolL: bloodSugarMmolL,
        headache: headache,
        dizziness: dizziness,
        blurredVision: blurredVision,
        swelling: swelling,
        bleeding: bleeding,
        abdominalPain: abdominalPain,
        feverSymptoms: feverSymptoms,
        convulsions: convulsions,
        vomiting: vomiting,
        reducedFetalMovement: reducedFetalMovement,
        riskLevel: prediction.riskLevel,
        confidence: prediction.confidence,
        recommendation: prediction.recommendation,
        possibleCauses: prediction.possibleCauses,
        possibleRisks: prediction.possibleRisks,
        actionMessage: prediction.actionMessage,
      );

      await LocalStorageService.saveHomeVisit(visit);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Risk Prediction: ${_formatRiskLevel(prediction.riskLevel)}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confidence: ${(prediction.confidence * 100).toStringAsFixed(2)}%',
                ),

                const SizedBox(height: 12),

                const Text(
                  'Possible reason:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                ...prediction.possibleCauses.map(
                      (cause) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $cause'),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Possible concern:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                ...prediction.possibleRisks.map(
                      (risk) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $risk'),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Action:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(prediction.actionMessage),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save home visit: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  String? requiredNumberValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    final number = double.tryParse(value.trim());
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number < 0) {
      return 'Value cannot be negative';
    }

    return null;
  }

  String? gestationalAgeValidator(String? value) {
    final basicValidation = requiredNumberValidator(value);
    if (basicValidation != null) return basicValidation;

    final weeks = int.parse(value!.trim());
    if (weeks < 1 || weeks > 45) {
      return 'Enter gestational age between 1 and 45 weeks';
    }

    return null;
  }

  String _formatRiskLevel(String riskLevel) {
    return riskLevel.replaceAll('_', ' ');
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    String? suffixText,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: validator ?? requiredNumberValidator,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffixText,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget symptomSwitch(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.mother.fullName,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Age: ${widget.mother.maternalAge} years | Gravidity: ${widget.mother.gravidity} | Parity: ${widget.mother.parity}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              inputField(
                label: 'Gestational Age',
                controller: gestationalAgeController,
                suffixText: 'weeks',
                validator: gestationalAgeValidator,
              ),
              const SizedBox(height: 12),

              inputField(
                label: 'Systolic Blood Pressure',
                controller: systolicController,
                suffixText: 'mmHg',
              ),
              const SizedBox(height: 12),

              inputField(
                label: 'Diastolic Blood Pressure',
                controller: diastolicController,
                suffixText: 'mmHg',
              ),
              const SizedBox(height: 12),

              inputField(
                label: 'Body Temperature',
                controller: temperatureController,
                suffixText: '°C',
              ),
              const SizedBox(height: 12),

              inputField(
                label: 'Blood Sugar Level',
                controller: bloodSugarController,
                suffixText: 'mmol/L',
              ),
              const SizedBox(height: 12),


              const Text(
                'Reported Symptoms',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              symptomSwitch('Headache?', headache, (value) {
                setState(() => headache = value);
              }),
              symptomSwitch('Dizziness?', dizziness, (value) {
                setState(() => dizziness = value);
              }),
              symptomSwitch('Blurred Vision?', blurredVision, (value) {
                setState(() => blurredVision = value);
              }),
              symptomSwitch('Swelling of Face/Hands?', swelling, (value) {
                setState(() => swelling = value);
              }),
              symptomSwitch('Bleeding?', bleeding, (value) {
                setState(() => bleeding = value);
              }),
              symptomSwitch('Abdominal Pain?', abdominalPain, (value) {
                setState(() => abdominalPain = value);
              }),
              symptomSwitch('Fever Symptoms?', feverSymptoms, (value) {
                setState(() => feverSymptoms = value);
              }),
              symptomSwitch('Convulsions?', convulsions, (value) {
                setState(() => convulsions = value);
              }),
              symptomSwitch('Vomiting?', vomiting, (value) {
                setState(() => vomiting = value);
              }),
              symptomSwitch('Reduced Fetal Movement?', reducedFetalMovement, (value) {
                setState(() => reducedFetalMovement = value);
              }),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                icon: isSaving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.save),
                label: Text(isSaving ? 'Saving...' : 'Save Visit & Predict Risk'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: isSaving ? null : saveVisit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
