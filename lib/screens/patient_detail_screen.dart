// lib/screens/patient_detail_screen.dart

import 'package:flutter/material.dart';
import '../models/patient_model.dart';

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;
  final int patientIndex;

  const PatientDetailScreen({
    super.key,
    required this.patient,
    required this.patientIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Patient #$patientIndex Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildStatusCard(context),
          const SizedBox(height: 16),
          _buildBasicInfoCard(context),
          const SizedBox(height: 16),
          _buildMedicalConditionsCard(context),
          const SizedBox(height: 16),
          _buildLabResultsCard(context),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    return Card(
      color: patient.deathEvent ? Colors.red.shade50 : Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(
              patient.deathEvent ? Icons.heart_broken : Icons.favorite,
              size: 60,
              color: patient.deathEvent ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 12),
            Text(
              patient.survivalStatus,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: patient.deathEvent ? Colors.red : Colors.green,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Follow-up Period: ${patient.time} days',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Basic Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _buildInfoRow('Age', '${patient.age.toInt()} years', Icons.calendar_today),
            _buildInfoRow('Gender', patient.sexString, 
                patient.sex ? Icons.male : Icons.female),
            _buildInfoRow('Ejection Fraction', '${patient.ejectionFraction}%', Icons.water_drop),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalConditionsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Medical Conditions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _buildConditionRow('Anaemia', patient.anaemia),
            _buildConditionRow('Diabetes', patient.diabetes),
            _buildConditionRow('High Blood Pressure', patient.highBloodPressure),
            _buildConditionRow('Smoking', patient.smoking),
          ],
        ),
      ),
    );
  }

  Widget _buildLabResultsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laboratory Results',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _buildInfoRow(
              'Creatinine Phosphokinase',
              '${patient.creatininePhosphokinase} mcg/L',
              Icons.science,
            ),
            _buildInfoRow(
              'Serum Creatinine',
              '${patient.serumCreatinine} mg/dL',
              Icons.local_hospital,
            ),
            _buildInfoRow(
              'Serum Sodium',
              '${patient.serumSodium} mEq/L',
              Icons.opacity,
            ),
            _buildInfoRow(
              'Platelets',
              '${patient.platelets} kiloplatelets/mL',
              Icons.bloodtype,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 24, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionRow(String condition, bool hasCondition) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            hasCondition ? Icons.check_circle : Icons.cancel,
            color: hasCondition ? Colors.orange : Colors.green,
            size: 24,
          ),
          const SizedBox(width: 12),
          Text(
            condition,
            style: const TextStyle(fontSize: 16),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: hasCondition ? Colors.orange.shade100 : Colors.green.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              hasCondition ? 'Yes' : 'No',
              style: TextStyle(
                color: hasCondition ? Colors.orange.shade900 : Colors.green.shade900,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}