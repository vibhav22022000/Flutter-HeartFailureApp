// lib/screens/risk_prediction_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/patient_model.dart';
import '../services/risk_calculator.dart';

class RiskPredictionScreen extends StatelessWidget {
  final List<Patient> patients;

  const RiskPredictionScreen({super.key, required this.patients});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;

    // Handle empty patient list
    if (patients.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Risk Prediction Analysis'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'No Patient Data Available',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Please load patient data first',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Calculate risk scores for all patients
    final patientRisks = patients.map((p) {
      return {
        'patient': p,
        'score': RiskCalculator.calculateRiskScore(p),
        'category': RiskCalculator.getRiskCategory(RiskCalculator.calculateRiskScore(p)),
      };
    }).toList();

    // Sort by risk score descending
    patientRisks.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));

    // Calculate distribution
    Map<String, int> riskDistribution = {
      'Very High Risk': 0,
      'High Risk': 0,
      'Moderate Risk': 0,
      'Low-Moderate Risk': 0,
      'Low Risk': 0,
    };

    for (var pr in patientRisks) {
      riskDistribution[pr['category'] as String] = riskDistribution[pr['category'] as String]! + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Risk Prediction Analysis'),
      ),
      body: ListView(
        padding: EdgeInsets.all(isDesktop ? 24.0 : 16.0),
        children: [
          if (isDesktop)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildOverviewCard(context, patientRisks)),
                        const SizedBox(width: 24),
                        Expanded(child: _buildRiskDistributionChart(context, riskDistribution)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildHighRiskPatients(context, patientRisks),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                _buildOverviewCard(context, patientRisks),
                const SizedBox(height: 16),
                _buildRiskDistributionChart(context, riskDistribution),
                const SizedBox(height: 24),
                _buildHighRiskPatients(context, patientRisks),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, List<Map<String, dynamic>> patientRisks) {
    final avgRisk = patientRisks.map((pr) => pr['score'] as double).reduce((a, b) => a + b) / patientRisks.length;
    final highRiskCount = patientRisks.where((pr) => (pr['score'] as double) >= 60).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 32, color: Colors.orange.shade700),
                const SizedBox(width: 12),
                Text(
                  'Risk Overview',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildStatRow('Total Patients', '${patientRisks.length}', Icons.people),
            const Divider(height: 24),
            _buildStatRow('Average Risk Score', avgRisk.toStringAsFixed(1), Icons.analytics),
            const Divider(height: 24),
            _buildStatRow('High Risk Patients', '$highRiskCount', Icons.error_outline,
                color: highRiskCount > 0 ? Colors.red : Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: color ?? Colors.grey),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildRiskDistributionChart(BuildContext context, Map<String, int> distribution) {
    final colors = {
      'Very High Risk': Colors.red.shade700,
      'High Risk': Colors.orange.shade700,
      'Moderate Risk': Colors.amber.shade700,
      'Low-Moderate Risk': Colors.lightGreen.shade700,
      'Low Risk': Colors.green.shade700,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Risk Distribution',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            ...distribution.entries.map((entry) {
              if (entry.value == 0) return const SizedBox.shrink();
              final percentage = (entry.value / patients.length * 100);
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: colors[entry.key],
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: colors[entry.key],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        minHeight: 24,
                        backgroundColor: colors[entry.key]?.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(colors[entry.key] ?? Colors.grey),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHighRiskPatients(BuildContext context, List<Map<String, dynamic>> patientRisks) {
    final highRiskPatients = patientRisks.where((pr) => (pr['score'] as double) >= 60).take(10).toList();

    if (highRiskPatients.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(Icons.check_circle, size: 64, color: Colors.green.shade400),
              const SizedBox(height: 16),
              Text(
                'No High-Risk Patients',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'All patients have moderate or low risk scores.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'High Risk Patients',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${highRiskPatients.length} patients',
                    style: TextStyle(
                      color: Colors.red.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...highRiskPatients.asMap().entries.map((entry) {
              final index = entry.key;
              final pr = entry.value;
              final patient = pr['patient'] as Patient;
              final score = pr['score'] as double;
              final riskFactors = RiskCalculator.getRiskFactors(patient);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => _showPatientRiskDetails(context, patient, score),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _getRiskColor(score).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Center(
                            child: Text(
                              '#${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _getRiskColor(score),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Patient #${patients.indexOf(patient) + 1}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: patient.deathEvent ? Colors.red.shade100 : Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      patient.survivalStatus,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: patient.deathEvent ? Colors.red.shade900 : Colors.green.shade900,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Age: ${patient.age.toInt()} | ${patient.sexString} | EF: ${patient.ejectionFraction}%',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.warning_amber, size: 16, color: Colors.orange.shade700),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${riskFactors['totalCount']} risk factors',
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              score.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _getRiskColor(score),
                              ),
                            ),
                            Text(
                              pr['category'] as String,
                              style: TextStyle(
                                fontSize: 10,
                                color: _getRiskColor(score),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _getRiskColor(double score) {
    if (score >= 75) return Colors.red.shade700;
    if (score >= 60) return Colors.orange.shade700;
    if (score >= 40) return Colors.amber.shade700;
    if (score >= 25) return Colors.lightGreen.shade700;
    return Colors.green.shade700;
  }

  void _showPatientRiskDetails(BuildContext context, Patient patient, double score) {
    final riskFactors = RiskCalculator.getRiskFactors(patient);
    final category = RiskCalculator.getRiskCategory(score);
    final description = RiskCalculator.getRiskDescription(score);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _getRiskColor(score).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text(
                        score.toStringAsFixed(0),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _getRiskColor(score),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Patient #${patients.indexOf(patient) + 1}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          category,
                          style: TextStyle(
                            color: _getRiskColor(score),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        description,
                        style: TextStyle(color: Colors.blue.shade900),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Patient Details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _buildDetailRow('Age', '${patient.age.toInt()} years'),
              _buildDetailRow('Gender', patient.sexString),
              _buildDetailRow('Ejection Fraction', '${patient.ejectionFraction}%'),
              _buildDetailRow('Serum Creatinine', '${patient.serumCreatinine} mg/dL'),
              _buildDetailRow('Serum Sodium', '${patient.serumSodium.toInt()} mEq/L'),
              _buildDetailRow('CPK', '${patient.creatininePhosphokinase} mcg/L'),
              _buildDetailRow('Platelets', '${patient.platelets}'),
              _buildDetailRow('Status', patient.survivalStatus),
              const SizedBox(height: 24),
              Text(
                'Risk Factors (${riskFactors['totalCount']})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              if ((riskFactors['factors'] as List).isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No significant risk factors identified',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...(riskFactors['factors'] as List<Map<String, dynamic>>).map((factor) {
                  final isHighSeverity = factor['severity'] == 'high';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isHighSeverity ? Colors.red.shade50 : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isHighSeverity ? Colors.red.shade200 : Colors.orange.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isHighSeverity ? Icons.error : Icons.warning_amber,
                          color: isHighSeverity ? Colors.red.shade700 : Colors.orange.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                factor['factor'] as String,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                factor['value'] as String,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isHighSeverity ? Colors.red.shade700 : Colors.orange.shade700,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isHighSeverity ? 'HIGH' : 'MOD',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
