import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../models/mother.dart';
import '../models/home_visit.dart';
import '../services/local_storage_service.dart';
import '../services/maternal_health_ai_service.dart';
import '../util/home_visit_validators.dart';
import '../constants//app_colors.dart';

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
      final gestationalAgeWeeks =
      int.parse(gestationalAgeController.text.trim());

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

      await showRiskDialog(prediction);

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save home visit: $e'),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Future<void> showRiskDialog(dynamic prediction) async {
    final riskColor = getRiskColor(prediction.riskLevel);
    final riskBgColor = getRiskBgColor(prediction.riskLevel);

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
        actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: riskBgColor,
              child: Icon(
                Icons.health_and_safety,
                color: riskColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Risk Prediction',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: riskBgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: riskColor.withOpacity(0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatRiskLevel(prediction.riskLevel),
                      style: TextStyle(
                        color: riskColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Confidence: ${(prediction.confidence * 100).toStringAsFixed(2)}%',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              dialogSection(
                title: 'Possible reason',
                items: prediction.possibleCauses,
              ),

              const SizedBox(height: 12),

              dialogSection(
                title: 'Possible concern',
                items: prediction.possibleRisks,
              ),

              const SizedBox(height: 12),

              const Text(
                'Action',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                prediction.actionMessage,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget dialogSection({
    required String title,
    required List<String> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        ...items.map(
              (item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• ',
                  style: TextStyle(color: AppColors.primary),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatRiskLevel(String riskLevel) {
    return riskLevel.replaceAll('_', ' ').toUpperCase();
  }

  Color getRiskColor(String riskLevel) {
    final risk = riskLevel.toLowerCase();

    if (risk.contains('low')) {
      return AppColors.lowRisk;
    }

    if (risk.contains('medium')) {
      return AppColors.mediumRisk;
    }

    if (risk.contains('high')) {
      return AppColors.highRisk;
    }

    return AppColors.unknownRisk;
  }

  Color getRiskBgColor(String riskLevel) {
    final risk = riskLevel.toLowerCase();

    if (risk.contains('low')) {
      return AppColors.lowRiskBg;
    }

    if (risk.contains('medium')) {
      return AppColors.mediumRiskBg;
    }

    if (risk.contains('high')) {
      return AppColors.highRiskBg;
    }

    return AppColors.unknownRiskBg;
  }

  InputDecoration inputDecoration({
    required String label,
    String? suffixText,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      suffixText: suffixText,
      labelStyle: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 13,
      ),
      suffixStyle: const TextStyle(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w500,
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.highRisk,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.highRisk,
          width: 1.5,
        ),
      ),
    );
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    String? suffixText,
    IconData? icon,
    String? Function(String?)? validator,
    bool allowDecimal = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          allowDecimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
        ),
      ],
      validator: validator ?? HomeVisitValidators.requiredNumber,
      decoration: inputDecoration(
        label: label,
        suffixText: suffixText,
        icon: icon,
      ),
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

  Widget symptomChip({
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

  Widget motherSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.secondary.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white.withOpacity(0.18),
            child: const Icon(
              Icons.pregnant_woman,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.mother.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Age: ${widget.mother.maternalAge} years',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    summaryBadge('G: ${widget.mother.gravidity}'),
                    summaryBadge('P: ${widget.mother.parity}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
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
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Add Home Visit'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              motherSummaryCard(),

              sectionCard(
                title: 'Visit Information',
                icon: Icons.event_note,
                children: [
                  inputField(
                    label: 'Gestational Age',
                    controller: gestationalAgeController,
                    suffixText: 'weeks',
                    icon: Icons.calendar_today,
                    validator: HomeVisitValidators.gestationalAge,
                    allowDecimal: false,
                  ),
                ],
              ),

              sectionCard(
                title: 'Vital Signs',
                icon: Icons.monitor_heart,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: inputField(
                          label: 'Systolic BP',
                          controller: systolicController,
                          suffixText: 'mmHg',
                          icon: Icons.favorite,
                          validator: HomeVisitValidators.systolicBp,
                          allowDecimal: false,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: inputField(
                          label: 'Diastolic BP',
                          controller: diastolicController,
                          suffixText: 'mmHg',
                          icon: Icons.favorite_border,
                          validator: (value) =>
                              HomeVisitValidators.diastolicBp(
                                value: value,
                                systolicValue: systolicController.text,
                              ),
                          allowDecimal: false,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: inputField(
                          label: 'Temperature',
                          controller: temperatureController,
                          suffixText: '°C',
                          icon: Icons.thermostat,
                          validator: HomeVisitValidators.temperature,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: inputField(
                          label: 'Blood Sugar',
                          controller: bloodSugarController,
                          suffixText: 'mmol/L',
                          icon: Icons.bloodtype,
                          validator: HomeVisitValidators.bloodSugar,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              sectionCard(
                title: 'Reported Symptoms',
                icon: Icons.sick,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        symptomChip(
                          label: 'Headache',
                          selected: headache,
                          onSelected: (value) {
                            setState(() => headache = value);
                          },
                        ),
                        symptomChip(
                          label: 'Dizziness',
                          selected: dizziness,
                          onSelected: (value) {
                            setState(() => dizziness = value);
                          },
                        ),
                        symptomChip(
                          label: 'Blurred Vision',
                          selected: blurredVision,
                          onSelected: (value) {
                            setState(() => blurredVision = value);
                          },
                        ),
                        symptomChip(
                          label: 'Swelling',
                          selected: swelling,
                          onSelected: (value) {
                            setState(() => swelling = value);
                          },
                        ),
                        symptomChip(
                          label: 'Bleeding',
                          selected: bleeding,
                          onSelected: (value) {
                            setState(() => bleeding = value);
                          },
                        ),
                        symptomChip(
                          label: 'Abdominal Pain',
                          selected: abdominalPain,
                          onSelected: (value) {
                            setState(() => abdominalPain = value);
                          },
                        ),
                        symptomChip(
                          label: 'Fever Symptoms',
                          selected: feverSymptoms,
                          onSelected: (value) {
                            setState(() => feverSymptoms = value);
                          },
                        ),
                        symptomChip(
                          label: 'Convulsions',
                          selected: convulsions,
                          onSelected: (value) {
                            setState(() => convulsions = value);
                          },
                        ),
                        symptomChip(
                          label: 'Vomiting',
                          selected: vomiting,
                          onSelected: (value) {
                            setState(() => vomiting = value);
                          },
                        ),
                        symptomChip(
                          label: 'Reduced Fetal Movement',
                          selected: reducedFetalMovement,
                          onSelected: (value) {
                            setState(() => reducedFetalMovement = value);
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
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.background,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: ElevatedButton.icon(
            icon: isSaving
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(Icons.save),
            label: Text(
              isSaving ? 'Saving...' : 'Save Visit & Predict Risk',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.primary.withOpacity(0.55),
              disabledForegroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 2,
            ),
            onPressed: isSaving ? null : saveVisit,
          ),
        ),
      ),
    );
  }
}