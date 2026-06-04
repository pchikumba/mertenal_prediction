import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/mother.dart';
import '../services/local_storage_service.dart';
import 'add_mother_screen.dart';
import 'mother_list_screen.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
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

  int get totalMothers => mothers.length;

  int get totalVillages {
    final villages = mothers.map((mother) => mother.village).toSet();
    return villages.length;
  }

  int get mothersNeedingAttention {
    return mothers.where((mother) {
      return mother.previousPregnancyComplications ||
          mother.previousPreeclampsia ||
          mother.previousGestationalDiabetes ||
          mother.previousStillbirth ||
          mother.previousPretermBirth ||
          mother.previousCSection ||
          mother.gravidity >= 5 ||
          mother.maternalAge < 18 ||
          mother.maternalAge > 35;
    }).length;
  }

  Map<Village, int> get mothersByVillage {
    final Map<Village, int> villageCounts = {};

    for (final mother in mothers) {
      villageCounts[mother.village] = (villageCounts[mother.village] ?? 0) + 1;
    }

    return villageCounts;
  }

  List<MapEntry<Village, int>> get topVillageEntries {
    final entries = mothersByVillage.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries.take(4).toList();
  }

  Future<void> openAddMotherScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddMotherScreen(),
      ),
    );

    loadMothers();
  }

  Future<void> openMotherListScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MotherListScreen(),
      ),
    );

    loadMothers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Maternal Health Assistant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            loadMothers();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                headerCard(),

                const SizedBox(height: 18),

                attentionCard(),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: summaryCard(
                        icon: Icons.pregnant_woman,
                        title: 'Mothers',
                        value: totalMothers.toString(),
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: summaryCard(
                        icon: Icons.warning,
                        title: 'Check',
                        value: mothersNeedingAttention.toString(),
                        color: AppColors.highRisk,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: summaryCard(
                        icon: Icons.place,
                        title: 'Villages',
                        value: totalVillages.toString(),
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: summaryCard(
                        icon: Icons.people,
                        title: 'Records',
                        value: totalMothers.toString(),
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                actionButton(
                  icon: Icons.person_add,
                  label: 'Add Mother',
                  backgroundColor: AppColors.primary,
                  textColor: Colors.white,
                  onPressed: openAddMotherScreen,
                ),

                const SizedBox(height: 14),

                actionButton(
                  icon: Icons.list,
                  label: 'View Mothers',
                  backgroundColor: AppColors.card,
                  textColor: AppColors.primary,
                  borderColor: AppColors.primary,
                  onPressed: openMotherListScreen,
                ),

                const SizedBox(height: 22),

                villageSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withOpacity(0.28),
              ),
            ),
            child: const Icon(
              Icons.pregnant_woman,
              size: 58,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Village Health Worker Portal',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Use this page to add mothers, check records, and see villages quickly.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget attentionCard() {
    final hasAttention = mothersNeedingAttention > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasAttention ? AppColors.highRiskBg : AppColors.lowRiskBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasAttention ? AppColors.highRisk : AppColors.lowRisk,
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: hasAttention
                ? AppColors.highRisk.withOpacity(0.12)
                : AppColors.lowRisk.withOpacity(0.12),
            child: Icon(
              hasAttention ? Icons.warning : Icons.check_circle,
              color: hasAttention ? AppColors.highRisk : AppColors.lowRisk,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasAttention
                      ? '$mothersNeedingAttention mother(s) need checking'
                      : 'No urgent checks now',
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasAttention
                      ? 'Open the mothers list and check these mothers first.'
                      : 'Continue adding and updating mother records.',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: color.withOpacity(0.12),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionButton({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback onPressed,
    Color? borderColor,
  }) {
    return SizedBox(
      height: 58,
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 26),
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: borderColor == null ? 3 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: borderColor == null
                ? BorderSide.none
                : BorderSide(color: borderColor, width: 1.4),
          ),
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget villageSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.place,
                color: AppColors.primary,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'Mothers by Village',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (topVillageEntries.isEmpty)
            const Text(
              'No village records yet. Add a mother to see village totals here.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                height: 1.3,
              ),
            )
          else
            Column(
              children: topVillageEntries.map((entry) {
                return villageRow(
                  villageName: entry.key.label,
                  count: entry.value,
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget villageRow({
    required String villageName,
    required int count,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryLight,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              villageName,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
