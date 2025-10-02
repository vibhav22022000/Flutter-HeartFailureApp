// lib/screens/survival_timeline_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/patient_model.dart';

class SurvivalTimelineScreen extends StatelessWidget {
  final List<Patient> patients;

  const SurvivalTimelineScreen({super.key, required this.patients});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;

    if (patients.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Survival Timeline')),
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

    // Group patients by time ranges
    Map<String, List<Patient>> timeGroups = {
      '0-50 days': [],
      '51-100 days': [],
      '101-150 days': [],
      '151-200 days': [],
      '201-250 days': [],
      '250+ days': [],
    };

    for (var patient in patients) {
      if (patient.time <= 50) {
        timeGroups['0-50 days']!.add(patient);
      } else if (patient.time <= 100) {
        timeGroups['51-100 days']!.add(patient);
      } else if (patient.time <= 150) {
        timeGroups['101-150 days']!.add(patient);
      } else if (patient.time <= 200) {
        timeGroups['151-200 days']!.add(patient);
      } else if (patient.time <= 250) {
        timeGroups['201-250 days']!.add(patient);
      } else {
        timeGroups['250+ days']!.add(patient);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Survival Timeline'),
      ),
      body: ListView(
        padding: EdgeInsets.all(isDesktop ? 24.0 : 16.0),
        children: [
          _buildSummaryCard(context),
          const SizedBox(height: 24),
          _buildTimelineChart(context, timeGroups),
          const SizedBox(height: 24),
          _buildSurvivalByTime(context, isDesktop),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final avgTime = patients.map((p) => p.time).reduce((a, b) => a + b) / patients.length;
    final maxTime = patients.map((p) => p.time).reduce((a, b) => a > b ? a : b);
    final minTime = patients.map((p) => p.time).reduce((a, b) => a < b ? a : b);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline, size: isMobile ? 24 : 32, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Follow-up Summary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 16 : null,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.spaceAround,
              children: [
                _buildStatColumn('Average', '${avgTime.toStringAsFixed(0)} days', Colors.blue),
                _buildStatColumn('Minimum', '$minTime days', Colors.orange),
                _buildStatColumn('Maximum', '$maxTime days', Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildTimelineChart(BuildContext context, Map<String, List<Patient>> timeGroups) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12.0 : 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Distribution Over Time',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 14 : null,
                  ),
            ),
            const SizedBox(height: 24),
            SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SizedBox(
                height: isMobile ? 320 : 340,
                child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: timeGroups.values.map((list) => list.length).reduce((a, b) => a > b ? a : b).toDouble() + 10,
                  barGroups: timeGroups.entries.toList().asMap().entries.map((entry) {
                    final index = entry.key;
                    final timeGroup = entry.value;
                    final survived = timeGroup.value.where((p) => !p.deathEvent).length;
                    final deceased = timeGroup.value.where((p) => p.deathEvent).length;

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: survived.toDouble(),
                          color: Colors.green.shade600,
                          width: isMobile ? 15 : 20,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                        BarChartRodData(
                          toY: deceased.toDouble(),
                          color: Colors.red.shade600,
                          width: isMobile ? 15 : 20,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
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
                          final labels = timeGroups.keys.toList();
                          if (value.toInt() < labels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Transform.rotate(
                                angle: isMobile ? -0.5 : 0,
                                child: Text(
                                  labels[value.toInt()],
                                  style: TextStyle(fontSize: isMobile ? 8 : 10),
                                  textAlign: TextAlign.center,
                                ),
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
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final label = rodIndex == 0 ? 'Survived' : 'Deceased';
                        return BarTooltipItem(
                          '$label\n${rod.toY.toInt()}',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Survived', Colors.green.shade600),
                const SizedBox(width: 24),
                _buildLegendItem('Deceased', Colors.red.shade600),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildSurvivalByTime(BuildContext context, bool isDesktop) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    // Calculate survival rate by time periods
    List<Map<String, dynamic>> survivalData = [];

    for (int time = 0; time <= 300; time += 50) {
      final patientsInRange = patients.where((p) => p.time >= time).toList();
      if (patientsInRange.isNotEmpty) {
        final survived = patientsInRange.where((p) => !p.deathEvent).length;
        final rate = (survived / patientsInRange.length * 100);
        survivalData.add({
          'time': time,
          'rate': rate,
          'count': patientsInRange.length,
        });
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cumulative Survival Rate',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Percentage of patients surviving past each time point',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 24),
            SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SizedBox(
                height: isMobile ? 280 : 300,
                child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              '${value.toInt()}',
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                      axisNameWidget: const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text('Days', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}%', style: const TextStyle(fontSize: 10));
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: survivalData.map((data) {
                        return FlSpot(data['time'].toDouble(), data['rate']);
                      }).toList(),
                      isCurved: true,
                      color: Colors.green.shade600,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: Colors.green.shade600,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.shade600.withOpacity(0.2),
                      ),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            'Day ${spot.x.toInt()}\n${spot.y.toStringAsFixed(1)}% survival',
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        }).toList();
                      },
                    ),
                  ),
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
