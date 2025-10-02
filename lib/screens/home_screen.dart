// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import '../services/data_service.dart';
import 'statistics_screen.dart';
import 'patient_list_screen.dart';
import 'risk_prediction_screen.dart';
import 'patient_comparison_screen.dart';
import 'survival_timeline_screen.dart';
import 'correlation_analysis_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Patient> patients = [];
  Map<String, dynamic> statistics = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final loadedPatients = await DataService.loadPatients();
    final stats = DataService.getStatistics(loadedPatients);
    
    setState(() {
      patients = loadedPatients;
      statistics = stats;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Heart Failure Analysis'),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(isDesktop ? 24.0 : 16.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isDesktop ? 1200 : double.infinity),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSummaryCard(),
                      const SizedBox(height: 16),
                      _buildQuickStats(isTablet),
                      const SizedBox(height: 24),
                      _buildActionButtons(context, isTablet),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.favorite, size: 50, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Total Patients',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${statistics['totalPatients']}',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem('Survived', '${statistics['survivors']}', Colors.green),
                _buildStatItem('Deceased', '${statistics['deaths']}', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildQuickStats(bool isTablet) {
    final stats = [
      {'title': 'Average Age', 'value': '${statistics['avgAge']} years', 'icon': Icons.calendar_today},
      {'title': 'Survival Rate', 'value': '${statistics['survivalRate']}%', 'icon': Icons.trending_up},
      {'title': 'Male', 'value': '${statistics['maleCount']}', 'icon': Icons.male},
      {'title': 'Female', 'value': '${statistics['femaleCount']}', 'icon': Icons.female},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Statistics',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        isTablet
            ? Row(
                children: stats.map((stat) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: _buildInfoCard(stat['title'] as String, stat['value'] as String, stat['icon'] as IconData),
                  ),
                )).toList(),
              )
            : Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildInfoCard(stats[0]['title'] as String, stats[0]['value'] as String, stats[0]['icon'] as IconData)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInfoCard(stats[1]['title'] as String, stats[1]['value'] as String, stats[1]['icon'] as IconData)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildInfoCard(stats[2]['title'] as String, stats[2]['value'] as String, stats[2]['icon'] as IconData)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInfoCard(stats[3]['title'] as String, stats[3]['value'] as String, stats[3]['icon'] as IconData)),
                    ],
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 30, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isTablet) {
    return Column(
      children: [
        if (isTablet)
          Row(
            children: [
              Expanded(child: _buildNavButton(context, Icons.bar_chart, 'Statistics', () => StatisticsScreen(patients: patients))),
              const SizedBox(width: 12),
              Expanded(child: _buildNavButton(context, Icons.list, 'Patient Records', () => PatientListScreen(patients: patients), outlined: true)),
            ],
          )
        else ...[
          _buildNavButton(context, Icons.bar_chart, 'View Detailed Statistics', () => StatisticsScreen(patients: patients)),
          const SizedBox(height: 12),
          _buildNavButton(context, Icons.list, 'View Patient Records', () => PatientListScreen(patients: patients), outlined: true),
        ],
        const SizedBox(height: 12),
        if (isTablet)
          Row(
            children: [
              Expanded(child: _buildNavButton(context, Icons.analytics, 'Risk Analysis', () => RiskPredictionScreen(patients: patients), color: Colors.teal.shade600)),
              const SizedBox(width: 12),
              Expanded(child: _buildNavButton(context, Icons.compare, 'Compare Patients', () => PatientComparisonScreen(patients: patients), color: Colors.teal.shade600)),
            ],
          )
        else ...[
          _buildNavButton(context, Icons.analytics, 'Risk Prediction Analysis', () => RiskPredictionScreen(patients: patients), color: Colors.teal.shade600),
          const SizedBox(height: 12),
          _buildNavButton(context, Icons.compare, 'Patient Comparison', () => PatientComparisonScreen(patients: patients), color: Colors.teal.shade600),
        ],
        const SizedBox(height: 12),
        if (isTablet)
          Row(
            children: [
              Expanded(child: _buildNavButton(context, Icons.timeline, 'Survival Timeline', () => SurvivalTimelineScreen(patients: patients), color: Colors.teal.shade600)),
              const SizedBox(width: 12),
              Expanded(child: _buildNavButton(context, Icons.scatter_plot, 'Correlations', () => CorrelationAnalysisScreen(patients: patients), color: Colors.teal.shade600)),
            ],
          )
        else ...[
          _buildNavButton(context, Icons.timeline, 'Survival Timeline', () => SurvivalTimelineScreen(patients: patients), color: Colors.teal.shade600),
          const SizedBox(height: 12),
          _buildNavButton(context, Icons.scatter_plot, 'Correlation Analysis', () => CorrelationAnalysisScreen(patients: patients), color: Colors.teal.shade600),
        ],
      ],
    );
  }

  Widget _buildNavButton(BuildContext context, IconData icon, String label, Widget Function() screen, {bool outlined = false, Color? color}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    if (outlined) {
      return OutlinedButton.icon(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => screen()));
        },
        icon: Icon(icon, size: isMobile ? 18 : 20),
        label: Text(label, style: TextStyle(fontSize: isMobile ? 12 : 14), overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          minimumSize: Size.fromHeight(isMobile ? 45 : 50),
        ),
      );
    }
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => screen()));
      },
      icon: Icon(icon, size: isMobile ? 18 : 20),
      label: Text(label, style: TextStyle(fontSize: isMobile ? 12 : 14), overflow: TextOverflow.ellipsis),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        minimumSize: Size.fromHeight(isMobile ? 45 : 50),
        backgroundColor: color,
        foregroundColor: color != null ? Colors.white : null,
      ),
    );
  }
}