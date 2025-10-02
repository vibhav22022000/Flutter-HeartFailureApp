// lib/screens/patient_comparison_screen.dart

import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import '../services/risk_calculator.dart';

class PatientComparisonScreen extends StatefulWidget {
  final List<Patient> patients;

  const PatientComparisonScreen({super.key, required this.patients});

  @override
  State<PatientComparisonScreen> createState() => _PatientComparisonScreenState();
}

class _PatientComparisonScreenState extends State<PatientComparisonScreen> {
  Patient? patient1;
  Patient? patient2;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;

    if (widget.patients.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Patient Comparison')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text('No Patient Data Available'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Comparison'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isDesktop ? 24.0 : 16.0),
        child: Column(
          children: [
            _buildPatientSelectors(),
            const SizedBox(height: 24),
            if (patient1 != null && patient2 != null)
              _buildComparison(isDesktop)
            else
              _buildPlaceholder(),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientSelectors() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Patients to Compare',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (isMobile)
              Column(
                children: [
                  _buildPatientDropdown(
                    'Patient 1',
                    patient1,
                    (value) => setState(() => patient1 = value),
                  ),
                  const SizedBox(height: 16),
                  _buildPatientDropdown(
                    'Patient 2',
                    patient2,
                    (value) => setState(() => patient2 = value),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _buildPatientDropdown(
                      'Patient 1',
                      patient1,
                      (value) => setState(() => patient1 = value),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildPatientDropdown(
                      'Patient 2',
                      patient2,
                      (value) => setState(() => patient2 = value),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientDropdown(String label, Patient? selected, Function(Patient?) onChanged) {
    return DropdownButtonFormField<Patient>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      value: selected,
      items: widget.patients.asMap().entries.map((entry) {
        final index = entry.key;
        final patient = entry.value;
        return DropdownMenuItem(
          value: patient,
          child: Text('Patient #${index + 1} - ${patient.sexString}, ${patient.age.toInt()}y'),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildPlaceholder() {
    return Card(
      child: Container(
        height: 300,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.compare_arrows, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'Select two patients to compare',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparison(bool isDesktop) {
    final risk1 = RiskCalculator.calculateRiskScore(patient1!);
    final risk2 = RiskCalculator.calculateRiskScore(patient2!);
    final index1 = widget.patients.indexOf(patient1!);
    final index2 = widget.patients.indexOf(patient2!);

    return Column(
      children: [
        // Risk Score Comparison
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Risk Score Comparison',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _buildRiskScoreCard(
                        'Patient #${index1 + 1}',
                        risk1,
                        patient1!.deathEvent,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildRiskScoreCard(
                        'Patient #${index2 + 1}',
                        risk2,
                        patient2!.deathEvent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Detailed Comparison
        _buildDetailedComparison(isDesktop),
      ],
    );
  }

  Widget _buildRiskScoreCard(String title, double score, bool deceased) {
    final color = _getRiskColor(score);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            score.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            RiskCalculator.getRiskCategory(score),
            style: TextStyle(color: color, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: deceased ? Colors.red.shade100 : Colors.green.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              deceased ? 'Deceased' : 'Survived',
              style: TextStyle(
                color: deceased ? Colors.red.shade900 : Colors.green.shade900,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedComparison(bool isDesktop) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detailed Comparison',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildComparisonRow('Age', '${patient1!.age.toInt()} years', '${patient2!.age.toInt()} years'),
            _buildComparisonRow('Gender', patient1!.sexString, patient2!.sexString),
            _buildComparisonRow('Ejection Fraction', '${patient1!.ejectionFraction}%', '${patient2!.ejectionFraction}%'),
            _buildComparisonRow('Serum Creatinine', '${patient1!.serumCreatinine} mg/dL', '${patient2!.serumCreatinine} mg/dL'),
            _buildComparisonRow('Serum Sodium', '${patient1!.serumSodium.toInt()} mEq/L', '${patient2!.serumSodium.toInt()} mEq/L'),
            _buildComparisonRow('CPK', '${patient1!.creatininePhosphokinase} mcg/L', '${patient2!.creatininePhosphokinase} mcg/L'),
            _buildComparisonRow('Platelets', '${patient1!.platelets}', '${patient2!.platelets}'),
            _buildComparisonRow('Follow-up Time', '${patient1!.time} days', '${patient2!.time} days'),
            const Divider(height: 32),
            Text(
              'Medical Conditions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildConditionComparison('Diabetes', patient1!.diabetes, patient2!.diabetes),
            _buildConditionComparison('Anaemia', patient1!.anaemia, patient2!.anaemia),
            _buildConditionComparison('High Blood Pressure', patient1!.highBloodPressure, patient2!.highBloodPressure),
            _buildConditionComparison('Smoking', patient1!.smoking, patient2!.smoking),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonRow(String label, String value1, String value2) {
    final isSame = value1 == value2;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    if (isMobile) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      value1,
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Icon(
                    isSame ? Icons.check_circle : Icons.compare_arrows,
                    color: isSame ? Colors.green : Colors.orange,
                    size: 16,
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      value2,
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value1,
                style: const TextStyle(fontSize: 13),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Icon(
              isSame ? Icons.check_circle : Icons.compare_arrows,
              color: isSame ? Colors.green : Colors.orange,
              size: 20,
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value2,
                style: const TextStyle(fontSize: 13),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionComparison(String condition, bool has1, bool has2) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(condition),
          ),
          Expanded(
            child: _buildConditionBadge(has1),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildConditionBadge(has2),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionBadge(bool hasCondition) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: hasCondition ? Colors.orange.shade100 : Colors.green.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasCondition ? Icons.check_circle : Icons.cancel,
            color: hasCondition ? Colors.orange.shade700 : Colors.green.shade700,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            hasCondition ? 'Yes' : 'No',
            style: TextStyle(
              color: hasCondition ? Colors.orange.shade900 : Colors.green.shade900,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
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
}
