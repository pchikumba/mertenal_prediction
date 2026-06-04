import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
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
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Registered Mothers',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: mothers.isEmpty
          ? emptyMothersView()
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: mothers.length,
        itemBuilder: (context, index) {
          final mother = mothers[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            color: AppColors.card,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MotherDashboardScreen(mother: mother),
                  ),
                ).then((_) => loadMothers());
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.pregnant_woman,
                        color: AppColors.primary,
                        size: 34,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mother.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            'Age: ${mother.maternalAge} years',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              motherInfoChip(
                                label: 'Gravidity',
                                value: '${mother.gravidity}',
                              ),
                              motherInfoChip(
                                label: 'Parity',
                                value: '${mother.parity}',
                              ),
                              motherInfoChip(
                                label: 'Miscarriages',
                                value:
                                '${mother.numberOfMiscarriages}',
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          complicationBadge(
                            hasComplication:
                            mother.previousPregnancyComplications,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.primary,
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

  Widget emptyMothersView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          color: AppColors.card,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(
                    Icons.pregnant_woman,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),

                SizedBox(height: 18),

                Text(
                  'No mothers registered yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Add a new mother from the home page to begin recording home visits.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget motherInfoChip({
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget complicationBadge({
    required bool hasComplication,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: hasComplication
            ? AppColors.highRiskBg
            : AppColors.lowRiskBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasComplication
              ? AppColors.highRisk.withOpacity(0.25)
              : AppColors.lowRisk.withOpacity(0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasComplication ? Icons.warning_amber : Icons.check_circle,
            size: 15,
            color: hasComplication
                ? AppColors.highRisk
                : AppColors.lowRisk,
          ),

          const SizedBox(width: 5),

          Text(
            hasComplication
                ? 'Previous complications: Yes'
                : 'Previous complications: No',
            style: TextStyle(
              color: hasComplication
                  ? AppColors.highRisk
                  : AppColors.lowRisk,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}