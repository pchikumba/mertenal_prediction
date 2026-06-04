import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/mother.dart';
import '../models/home_visit.dart';
import '../services/local_storage_service.dart';
import 'add_home_visit_screen.dart';
import '../constants/app_colors.dart';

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
    final loadedVisits = List<HomeVisit>.from(
      LocalStorageService.getVisitsByMother(widget.mother.id),
    );

    loadedVisits.sort((a, b) => b.visitDate.compareTo(a.visitDate));

    setState(() {
      visits = loadedVisits;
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

  HomeVisit? get latestVisit {
    if (visits.isEmpty) return null;
    return visits.first;
  }

  String normalizeRisk(String risk) {
    return risk.trim().toUpperCase().replaceAll(' ', '_');
  }

  Color riskColor(String risk) {
    final normalizedRisk = normalizeRisk(risk);

    if (normalizedRisk == 'HIGH_RISK') return AppColors.highRisk;
    if (normalizedRisk == 'MEDIUM_RISK') return AppColors.mediumRisk;
    if (normalizedRisk == 'LOW_RISK') return AppColors.lowRisk;

    return AppColors.unknownRisk;
  }

  Color riskBackground(String risk) {
    final normalizedRisk = normalizeRisk(risk);

    if (normalizedRisk == 'HIGH_RISK') return AppColors.highRiskBg;
    if (normalizedRisk == 'MEDIUM_RISK') return AppColors.mediumRiskBg;
    if (normalizedRisk == 'LOW_RISK') return AppColors.lowRiskBg;

    return AppColors.unknownRiskBg;
  }

  String formatRiskLevel(String risk) {
    if (risk.trim().isEmpty) return 'UNKNOWN';
    return risk.replaceAll('_', ' ');
  }

  int get pregnancyRiskFactorCount {
    return [
      widget.mother.previousPregnancyComplications,
      widget.mother.previousPreeclampsia,
      widget.mother.previousGestationalDiabetes,
      widget.mother.previousStillbirth,
      widget.mother.previousPretermBirth,
      widget.mother.previousCSection,
    ].where((value) => value).length;
  }

  @override
  Widget build(BuildContext context) {
    final dob = DateFormat('dd/MM/yyyy').format(widget.mother.dob);

    final latest = latestVisit;
    final latestVisitDate = latest == null
        ? 'No visit yet'
        : DateFormat('dd/MM/yyyy').format(latest.visitDate);

    final latestRisk = latest == null
        ? 'UNKNOWN'
        : formatRiskLevel(latest.riskLevel);

    final latestRiskColor = latest == null
        ? Colors.grey
        : riskColor(latest.riskLevel);

    return Scaffold(
        backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mother Dashboard'),
          backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          dashboardHeaderCard(
                            dob: dob,
                            latestVisitDate: latestVisitDate,
                            latestRisk: latestRisk,
                            latestRiskColor: latestRiskColor,
                          ),

                          const SizedBox(height: 10),

                          dashboardMetricGrid(),

                        ],
                      ),
                    ),
                  ),

                 // const SizedBox(height: 10),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Add Home Visit',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: openAddHomeVisit,
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: homeVisitsPanel(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget dashboardHeaderCard({
    required String dob,
    required String latestVisitDate,
    required String latestRisk,
    required Color latestRiskColor,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.secondary,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.pregnant_woman,
                    color: Colors.white,
                    size: 42,
                  ),
                ),

                const SizedBox(width: 14),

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
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          headerInfoChip(
                            icon: Icons.cake,
                            text: 'DOB: $dob',
                          ),
                          headerInfoChip(
                            icon: Icons.person,
                            text: 'Age: ${widget.mother.maternalAge} years',
                          ),
                          headerInfoChip(
                            icon: Icons.location_on,
                            text: widget.mother.village.label,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: latestRiskColor.withOpacity(0.95),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: latestRiskColor.withOpacity(0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_available,
                    color: Colors.white,
                    size: 20,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Latest Visit',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          latestVisitDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      latestRisk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: latestRiskColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget headerInfoChip({
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget dashboardMetricGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 3.1,
      children: [
        dashboardMetricCard(
          title: 'Gravidity',
          value: '${widget.mother.gravidity}',
          icon: Icons.family_restroom,
        ),
        dashboardMetricCard(
          title: 'Parity',
          value: '${widget.mother.parity}',
          icon: Icons.child_care,
        ),
        dashboardMetricCard(
          title: 'Miscarriages',
          value: '${widget.mother.numberOfMiscarriages}',
          icon: Icons.medical_information,
        ),
        dashboardMetricCard(
          title: 'C-Section',
          value: widget.mother.previousCSection ? 'Yes' : 'No',
          icon: Icons.local_hospital,
        ),
      ],
    );
  }

  Widget dashboardMetricCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: AppColors.primaryLight,
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget pregnancyHistoryCompactCard() {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          leading: CircleAvatar(
            backgroundColor: pregnancyRiskFactorCount > 0
                ? AppColors.highRiskBg
                : AppColors.lowRiskBg,
            child: Icon(
              Icons.history,
              color: pregnancyRiskFactorCount > 0
                  ? AppColors.highRisk
                  : AppColors.lowRisk,
            ),
          ),
          title: const Text(
            'Pregnancy History',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          children: [
            historyRow(
              'Previous pregnancy complications',
              widget.mother.previousPregnancyComplications,
            ),
            historyRow(
              'Previous preeclampsia',
              widget.mother.previousPreeclampsia,
            ),
            historyRow(
              'Previous gestational diabetes',
              widget.mother.previousGestationalDiabetes,
            ),
            historyRow(
              'Previous stillbirth',
              widget.mother.previousStillbirth,
            ),
            historyRow(
              'Previous preterm birth',
              widget.mother.previousPretermBirth,
            ),
            historyRow(
              'Previous C-Section',
              widget.mother.previousCSection,
            ),
          ],
        ),
      ),
    );
  }

  Widget homeVisitsPanel() {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Home Visits',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${visits.length} visit(s)',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Expanded(
              child: visits.isEmpty
                  ? emptyVisitsCard()
                  : ListView.separated(
                padding: const EdgeInsets.only(bottom: 40),
                itemCount: visits.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(height: 10);
                },
                itemBuilder: (context, index) {
                  return compactVisitTile(visits[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget compactVisitTile(HomeVisit visit) {
    final visitDate = DateFormat('dd/MM/yyyy').format(visit.visitDate);
    final color = riskColor(visit.riskLevel);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: riskBackground(visit.riskLevel),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.45),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: color,
            child: const Icon(
              Icons.medical_services,
              color: Colors.white,
              size: 20,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Visit Date: $visitDate',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    riskPill(visit.riskLevel),
                  ],
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    visitMetricChip(
                      icon: Icons.favorite,
                      label: 'BP',
                      value:
                      '${visit.systolicBp}/${visit.diastolicBp} mmHg',
                    ),
                    visitMetricChip(
                      icon: Icons.thermostat,
                      label: 'Temp',
                      value: '${visit.temperatureC}°C',
                    ),
                    visitMetricChip(
                      icon: Icons.science,
                      label: 'Sugar',
                      value: '${visit.bloodSugarMmolL} mmol/L',
                    ),
                    visitMetricChip(
                      icon: Icons.calendar_today,
                      label: 'GA',
                      value: '${visit.gestationalAgeWeeks} weeks',
                    ),
                    visitMetricChip(
                      icon: Icons.insights,
                      label: 'Conf',
                      value:
                      '${(visit.confidence * 100).toStringAsFixed(1)}%',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget riskPill(String risk) {
    final color = riskColor(risk);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        formatRiskLevel(risk),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget visitMetricChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppColors.primary,
          ),
          const SizedBox(width: 4),
          Text(
            '$label: $value',
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget historyRow(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            value ? Icons.check_circle : Icons.cancel,
            color: value ? AppColors.highRisk : AppColors.unknownRisk,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Text(
            value ? 'Yes' : 'No',
            style: TextStyle(
              color: value ? AppColors.highRisk : AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyVisitsCard() {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.unknownRiskBg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.home_filled,
              size: 48,
              color: AppColors.unknownRisk,
            ),
            SizedBox(height: 10),
            Text(
              'No home visits recorded yet.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              'Tap Add Home Visit to record the first screening.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}