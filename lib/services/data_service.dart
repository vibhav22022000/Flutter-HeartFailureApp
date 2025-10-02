// lib/services/data_service.dart

import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../models/patient_model.dart';

class DataService {
  static Future<List<Patient>> loadPatients() async {
    try {
      print('Attempting to load CSV file...');
      final csvString = await rootBundle.loadString('assets/heart_failure_clinical_records_dataset.csv');
      print('CSV file loaded successfully. Length: ${csvString.length}');

      // Try manual parsing with split
      final lines = csvString.split('\n').where((line) => line.trim().isNotEmpty).toList();
      print('Manual line count: ${lines.length}');

      if (lines.isEmpty) {
        print('No lines found!');
        return [];
      }

      // Parse manually
      List<List<dynamic>> csvTable = [];
      for (var line in lines) {
        final values = line.split(',');
        csvTable.add(values);
      }

      print('CSV parsed. Rows: ${csvTable.length}');
      
      // Remove header row
      if (csvTable.isNotEmpty) {
        csvTable.removeAt(0);
        print('Header removed. Data rows: ${csvTable.length}');
      }
      
      final patients = csvTable.map((row) => Patient.fromCsv(row)).toList();
      print('Patients created: ${patients.length}');
      
      return patients;
    } catch (e, stackTrace) {
      print('Error loading CSV: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }

  static Map<String, dynamic> getStatistics(List<Patient> patients) {
    if (patients.isEmpty) return {};

    int totalPatients = patients.length;
    int deaths = patients.where((p) => p.deathEvent).length;
    int survivors = totalPatients - deaths;
    
    double avgAge = patients.map((p) => p.age).reduce((a, b) => a + b) / totalPatients;
    
    int maleCount = patients.where((p) => p.sex).length;
    int femaleCount = totalPatients - maleCount;
    
    int diabetesCount = patients.where((p) => p.diabetes).length;
    int smokingCount = patients.where((p) => p.smoking).length;
    int anaemiaCount = patients.where((p) => p.anaemia).length;
    int hbpCount = patients.where((p) => p.highBloodPressure).length;

    return {
      'totalPatients': totalPatients,
      'deaths': deaths,
      'survivors': survivors,
      'survivalRate': (survivors / totalPatients * 100).toStringAsFixed(1),
      'avgAge': avgAge.toStringAsFixed(1),
      'maleCount': maleCount,
      'femaleCount': femaleCount,
      'diabetesCount': diabetesCount,
      'smokingCount': smokingCount,
      'anaemiaCount': anaemiaCount,
      'hbpCount': hbpCount,
    };
  }
}