// lib/screens/statistics_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/patient_model.dart';

class StatisticsScreen extends StatelessWidget {
  final List<Patient> patients;

  const StatisticsScreen({super.key, required this.patients});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detailed Statistics'),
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
                        Expanded(child: _buildSurvivalChart(context, isDesktop)),
                        const SizedBox(width: 24),
                        Expanded(child: _buildGenderDistribution(context, isDesktop)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildConditionsChart(context, isDesktop)),
                        const SizedBox(width: 24),
                        Expanded(child: _buildAgeDistribution(context, isDesktop)),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                _buildSurvivalChart(context, isDesktop),
                const SizedBox(height: 24),
                _buildGenderDistribution(context, isDesktop),
                const SizedBox(height: 24),
                _buildConditionsChart(context, isDesktop),
                const SizedBox(height: 24),
                _buildAgeDistribution(context, isDesktop),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSurvivalChart(BuildContext context, bool isDesktop) {
    int survivors = patients.where((p) => !p.deathEvent).length;
    int deceased = patients.where((p) => p.deathEvent).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Survival Outcome',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: isDesktop ? 250 : 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: survivors.toDouble(),
                      title: 'Survived\n$survivors',
                      color: Colors.green,
                      radius: 80,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      value: deceased.toDouble(),
                      title: 'Deceased\n$deceased',
                      color: Colors.red,
                      radius: 80,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderDistribution(BuildContext context, bool isDesktop) {
    int males = patients.where((p) => p.sex).length;
    int females = patients.where((p) => !p.sex).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gender Distribution',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SizedBox(
                height: isDesktop ? 250 : 220,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: males > females ? males.toDouble() + 20 : females.toDouble() + 20,
                    barGroups: [
                      BarChartGroupData(
                        x: 0,
                        barRods: [
                          BarChartRodData(
                            toY: males.toDouble(),
                            color: Colors.blue,
                            width: 40,
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 1,
                        barRods: [
                          BarChartRodData(
                            toY: females.toDouble(),
                            color: Colors.pink,
                            width: 40,
                          ),
                        ],
                      ),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            if (value == 0) return const Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: Text('Male', style: TextStyle(fontSize: 10)),
                            );
                            if (value == 1) return const Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: Text('Female', style: TextStyle(fontSize: 10)),
                            );
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: true),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionsChart(BuildContext context, bool isDesktop) {
    int diabetes = patients.where((p) => p.diabetes).length;
    int smoking = patients.where((p) => p.smoking).length;
    int anaemia = patients.where((p) => p.anaemia).length;
    int hbp = patients.where((p) => p.highBloodPressure).length;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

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
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SizedBox(
                height: isDesktop ? 300 : 280,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: [diabetes, smoking, anaemia, hbp].reduce((a, b) => a > b ? a : b).toDouble() + 20,
                    barGroups: [
                      BarChartGroupData(
                        x: 0,
                        barRods: [
                          BarChartRodData(
                            toY: diabetes.toDouble(),
                            color: Colors.orange,
                            width: 30,
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 1,
                        barRods: [
                          BarChartRodData(
                            toY: smoking.toDouble(),
                            color: Colors.grey,
                            width: 30,
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 2,
                        barRods: [
                          BarChartRodData(
                            toY: anaemia.toDouble(),
                            color: Colors.purple,
                            width: 30,
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 3,
                        barRods: [
                          BarChartRodData(
                            toY: hbp.toDouble(),
                            color: Colors.red,
                            width: 30,
                          ),
                        ],
                      ),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          getTitlesWidget: (value, meta) {
                            switch (value.toInt()) {
                              case 0:
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Transform.rotate(
                                    angle: isMobile ? -0.3 : 0,
                                    child: const Text('Diabetes', style: TextStyle(fontSize: 10)),
                                  ),
                                );
                              case 1:
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Transform.rotate(
                                    angle: isMobile ? -0.3 : 0,
                                    child: const Text('Smoking', style: TextStyle(fontSize: 10)),
                                  ),
                                );
                              case 2:
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Transform.rotate(
                                    angle: isMobile ? -0.3 : 0,
                                    child: const Text('Anaemia', style: TextStyle(fontSize: 10)),
                                  ),
                                );
                              case 3:
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Transform.rotate(
                                    angle: isMobile ? -0.3 : 0,
                                    child: const Text('HBP', style: TextStyle(fontSize: 10)),
                                  ),
                                );
                              default:
                                return const Text('');
                            }
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: true),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgeDistribution(BuildContext context, bool isDesktop) {
    Map<String, int> ageGroups = {
      '40-49': 0,
      '50-59': 0,
      '60-69': 0,
      '70-79': 0,
      '80+': 0,
    };

    for (var patient in patients) {
      if (patient.age < 50) {
        ageGroups['40-49'] = ageGroups['40-49']! + 1;
      } else if (patient.age < 60) {
        ageGroups['50-59'] = ageGroups['50-59']! + 1;
      } else if (patient.age < 70) {
        ageGroups['60-69'] = ageGroups['60-69']! + 1;
      } else if (patient.age < 80) {
        ageGroups['70-79'] = ageGroups['70-79']! + 1;
      } else {
        ageGroups['80+'] = ageGroups['80+']! + 1;
      }
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Age Distribution',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SizedBox(
                height: isDesktop ? 300 : 280,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: ageGroups.values.reduce((a, b) => a > b ? a : b).toDouble() + 10,
                    barGroups: ageGroups.entries.toList().asMap().entries.map((entry) {
                      return BarChartGroupData(
                        x: entry.key,
                        barRods: [
                          BarChartRodData(
                            toY: entry.value.value.toDouble(),
                            color: Colors.teal,
                            width: 30,
                          ),
                        ],
                      );
                    }).toList(),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          getTitlesWidget: (value, meta) {
                            List<String> labels = ageGroups.keys.toList();
                            if (value.toInt() < labels.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Transform.rotate(
                                  angle: isMobile ? -0.3 : 0,
                                  child: Text(labels[value.toInt()], style: const TextStyle(fontSize: 10)),
                                ),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: true),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}