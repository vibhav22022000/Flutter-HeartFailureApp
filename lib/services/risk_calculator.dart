// lib/services/risk_calculator.dart

import '../models/patient_model.dart';

class RiskCalculator {
  // Calculate risk score based on patient data (0-100 scale)
  static double calculateRiskScore(Patient patient) {
    double score = 0.0;

    // Age factor (0-25 points)
    if (patient.age >= 80) {
      score += 25;
    } else if (patient.age >= 70) {
      score += 20;
    } else if (patient.age >= 60) {
      score += 15;
    } else if (patient.age >= 50) {
      score += 10;
    } else {
      score += 5;
    }

    // Ejection Fraction (0-25 points) - lower EF = higher risk
    if (patient.ejectionFraction < 20) {
      score += 25;
    } else if (patient.ejectionFraction < 30) {
      score += 20;
    } else if (patient.ejectionFraction < 40) {
      score += 15;
    } else if (patient.ejectionFraction < 50) {
      score += 10;
    } else {
      score += 5;
    }

    // Serum Creatinine (0-15 points) - higher = worse kidney function
    if (patient.serumCreatinine >= 2.5) {
      score += 15;
    } else if (patient.serumCreatinine >= 2.0) {
      score += 12;
    } else if (patient.serumCreatinine >= 1.5) {
      score += 9;
    } else if (patient.serumCreatinine >= 1.2) {
      score += 6;
    } else {
      score += 3;
    }

    // Comorbidities (5 points each, max 20)
    if (patient.diabetes) score += 5;
    if (patient.anaemia) score += 5;
    if (patient.highBloodPressure) score += 5;
    if (patient.smoking) score += 5;

    // Serum Sodium (0-10 points) - low sodium = worse prognosis
    if (patient.serumSodium < 130) {
      score += 10;
    } else if (patient.serumSodium < 135) {
      score += 7;
    } else if (patient.serumSodium < 140) {
      score += 4;
    } else {
      score += 2;
    }

    // CPK levels (0-5 points)
    if (patient.creatininePhosphokinase > 500) {
      score += 5;
    } else if (patient.creatininePhosphokinase > 250) {
      score += 3;
    } else {
      score += 1;
    }

    return score.clamp(0, 100);
  }

  static String getRiskCategory(double score) {
    if (score >= 75) return 'Very High Risk';
    if (score >= 60) return 'High Risk';
    if (score >= 40) return 'Moderate Risk';
    if (score >= 25) return 'Low-Moderate Risk';
    return 'Low Risk';
  }

  static String getRiskDescription(double score) {
    if (score >= 75) {
      return 'Patient has multiple high-risk factors. Close monitoring and aggressive treatment recommended.';
    } else if (score >= 60) {
      return 'Patient shows significant risk factors. Regular monitoring and comprehensive care plan needed.';
    } else if (score >= 40) {
      return 'Patient has moderate risk. Regular follow-ups and lifestyle modifications recommended.';
    } else if (score >= 25) {
      return 'Patient shows some risk factors. Routine monitoring and preventive care advised.';
    } else {
      return 'Patient has relatively low risk. Continue regular check-ups and maintain healthy lifestyle.';
    }
  }

  static Map<String, dynamic> getRiskFactors(Patient patient) {
    List<Map<String, dynamic>> factors = [];

    // Age
    if (patient.age >= 70) {
      factors.add({
        'factor': 'Advanced Age',
        'value': '${patient.age.toInt()} years',
        'severity': patient.age >= 80 ? 'high' : 'moderate',
      });
    }

    // Ejection Fraction
    if (patient.ejectionFraction < 40) {
      factors.add({
        'factor': 'Low Ejection Fraction',
        'value': '${patient.ejectionFraction}%',
        'severity': patient.ejectionFraction < 30 ? 'high' : 'moderate',
      });
    }

    // Kidney Function
    if (patient.serumCreatinine >= 1.5) {
      factors.add({
        'factor': 'Impaired Kidney Function',
        'value': '${patient.serumCreatinine} mg/dL',
        'severity': patient.serumCreatinine >= 2.0 ? 'high' : 'moderate',
      });
    }

    // Comorbidities
    if (patient.diabetes) {
      factors.add({
        'factor': 'Diabetes',
        'value': 'Present',
        'severity': 'moderate',
      });
    }

    if (patient.anaemia) {
      factors.add({
        'factor': 'Anaemia',
        'value': 'Present',
        'severity': 'moderate',
      });
    }

    if (patient.highBloodPressure) {
      factors.add({
        'factor': 'High Blood Pressure',
        'value': 'Present',
        'severity': 'moderate',
      });
    }

    if (patient.smoking) {
      factors.add({
        'factor': 'Smoking',
        'value': 'Active Smoker',
        'severity': 'moderate',
      });
    }

    // Sodium
    if (patient.serumSodium < 135) {
      factors.add({
        'factor': 'Low Serum Sodium',
        'value': '${patient.serumSodium.toInt()} mEq/L',
        'severity': patient.serumSodium < 130 ? 'high' : 'moderate',
      });
    }

    return {
      'factors': factors,
      'totalCount': factors.length,
      'highSeverity': factors.where((f) => f['severity'] == 'high').length,
      'moderateSeverity': factors.where((f) => f['severity'] == 'moderate').length,
    };
  }
}
