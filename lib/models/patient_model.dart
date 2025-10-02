// lib/models/patient_model.dart

class Patient {
  final double age;
  final bool anaemia;
  final int creatininePhosphokinase;
  final bool diabetes;
  final int ejectionFraction;
  final bool highBloodPressure;
  final int platelets;
  final double serumCreatinine;
  final double serumSodium;
  final bool sex; // 1 for male, 0 for female
  final bool smoking;
  final int time;
  final bool deathEvent;

  Patient({
    required this.age,
    required this.anaemia,
    required this.creatininePhosphokinase,
    required this.diabetes,
    required this.ejectionFraction,
    required this.highBloodPressure,
    required this.platelets,
    required this.serumCreatinine,
    required this.serumSodium,
    required this.sex,
    required this.smoking,
    required this.time,
    required this.deathEvent,
  });

  factory Patient.fromCsv(List<dynamic> row) {
    return Patient(
      age: double.parse(row[0].toString()),
      anaemia: row[1].toString() == '1',
      creatininePhosphokinase: int.parse(row[2].toString()),
      diabetes: row[3].toString() == '1',
      ejectionFraction: int.parse(row[4].toString()),
      highBloodPressure: row[5].toString() == '1',
      platelets: double.parse(row[6].toString()).round(),
      serumCreatinine: double.parse(row[7].toString()),
      serumSodium: double.parse(row[8].toString()),
      sex: row[9].toString() == '1',
      smoking: row[10].toString() == '1',
      time: int.parse(row[11].toString()),
      deathEvent: row[12].toString() == '1',
    );
  }

  String get sexString => sex ? 'Male' : 'Female';
  String get survivalStatus => deathEvent ? 'Deceased' : 'Survived';
}