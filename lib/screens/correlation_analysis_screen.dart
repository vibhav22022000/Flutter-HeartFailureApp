// lib/screens/correlation_analysis_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/patient_model.dart';

class CorrelationAnalysisScreen extends StatefulWidget {
  final List<Patient> patients;

  const CorrelationAnalysisScreen({super.key, required this.patients});

  @override
  State<CorrelationAnalysisScreen> createState() => _CorrelationAnalysisScreenState();
}

class _CorrelationAnalysisScreenState extends State<CorrelationAnalysisScreen> {
  String selectedAnalysis = 'Age vs Ejection Fraction';

  final List<String> analysisOptions = [
    'Age vs Ejection Fraction',
    'Age vs Survival',
    'Ejection Fraction vs Survival',
    'Serum Creatinine vs Survival',
    'Serum Sodium vs Survival',
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;

    if (widget.patients.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Correlation Analysis')),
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
        title: const Text('Correlation Analysis'),
      ),
      body: ListView(
        padding: EdgeInsets.all(isDesktop ? 24.0 : 16.0),
        children: [
          _buildAnalysisSelector(),
          const SizedBox(height: 24),
          _buildScatterPlot(isDesktop),
          const SizedBox(height: 24),
          _buildInsights(),
        ],
      ),
    );
  }

  Widget _buildAnalysisSelector() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Analysis',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 16 : null,
                  ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Analysis Type',
              ),
              value: selectedAnalysis,
              isExpanded: true,
              items: analysisOptions.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(
                    option,
                    style: TextStyle(fontSize: isMobile ? 13 : 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedAnalysis = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScatterPlot(bool isDesktop) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12.0 : 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              selectedAnalysis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 14 : null,
                  ),
              overflow: TextOverflow.visible,
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SizedBox(
                height: isDesktop ? 400 : (isMobile ? 280 : 330),
                child: _buildChart(),
              ),
            ),
            if (_isScatterPlot())
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegendItem('Survived', Colors.green.shade600),
                    const SizedBox(width: 24),
                    _buildLegendItem('Deceased', Colors.red.shade600),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isScatterPlot() {
    return selectedAnalysis == 'Age vs Ejection Fraction' ||
        selectedAnalysis == 'Serum Creatinine vs Survival' ||
        selectedAnalysis == 'Serum Sodium vs Survival';
  }

  Widget _buildChart() {
    switch (selectedAnalysis) {
      case 'Age vs Ejection Fraction':
        return _buildAgeVsEF();
      case 'Age vs Survival':
        return _buildAgeVsSurvival();
      case 'Ejection Fraction vs Survival':
        return _buildEFVsSurvival();
      case 'Serum Creatinine vs Survival':
        return _buildCreatinineVsSurvival();
      case 'Serum Sodium vs Survival':
        return _buildSodiumVsSurvival();
      default:
        return _buildAgeVsEF();
    }
  }

  Widget _buildAgeVsEF() {
    return ScatterChart(
      ScatterChartData(
        scatterSpots: widget.patients.asMap().entries.map((entry) {
          return ScatterSpot(
            entry.value.age,
            entry.value.ejectionFraction.toDouble(),
            dotPainter: FlDotCirclePainter(
              radius: 4,
              color: entry.value.deathEvent ? Colors.red.shade400 : Colors.green.shade400,
              strokeWidth: 1,
              strokeColor: Colors.white,
            ),
          );
        }).toList(),
        scatterTouchData: ScatterTouchData(
          enabled: true,
          touchTooltipData: ScatterTouchTooltipData(
            getTooltipItems: (spot) {
              final patient = widget.patients.firstWhere(
                (p) => p.age == spot.x && p.ejectionFraction == spot.y.toInt(),
              );
              return ScatterTooltipItem(
                'Age: ${spot.x.toInt()}\nEF: ${spot.y.toInt()}%\n${patient.survivalStatus}',
                textStyle: TextStyle(
                  color: patient.deathEvent ? Colors.red.shade900 : Colors.green.shade900,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        minX: 0,
        maxX: 100,
        minY: 0,
        maxY: 80,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text('Age (years)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Text('Ejection Fraction (%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        gridData: const FlGridData(show: true),
      ),
    );
  }

  Widget _buildAgeVsSurvival() {
    Map<int, Map<String, int>> ageGroups = {};

    for (var patient in widget.patients) {
      final ageGroup = (patient.age ~/ 10) * 10;
      ageGroups.putIfAbsent(ageGroup, () => {'survived': 0, 'deceased': 0});
      if (patient.deathEvent) {
        ageGroups[ageGroup]!['deceased'] = ageGroups[ageGroup]!['deceased']! + 1;
      } else {
        ageGroups[ageGroup]!['survived'] = ageGroups[ageGroup]!['survived']! + 1;
      }
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barGroups: ageGroups.entries.toList().asMap().entries.map((entry) {
          final index = entry.key;
          final ageGroup = entry.value;
          final survived = ageGroup.value['survived']!;
          final deceased = ageGroup.value['deceased']!;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: survived.toDouble(),
                color: Colors.green.shade600,
                width: 16,
              ),
              BarChartRodData(
                toY: deceased.toDouble(),
                color: Colors.red.shade600,
                width: 16,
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
                final ages = ageGroups.keys.toList()..sort();
                if (value.toInt() < ages.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text('${ages[value.toInt()]}s', style: const TextStyle(fontSize: 10)),
                  );
                }
                return const Text('');
              },
            ),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text('Age Group', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Text('Count', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true),
      ),
    );
  }

  Widget _buildEFVsSurvival() {
    Map<String, Map<String, int>> efGroups = {
      '<30%': {'survived': 0, 'deceased': 0},
      '30-40%': {'survived': 0, 'deceased': 0},
      '40-50%': {'survived': 0, 'deceased': 0},
      '50%+': {'survived': 0, 'deceased': 0},
    };

    for (var patient in widget.patients) {
      String group;
      if (patient.ejectionFraction < 30) {
        group = '<30%';
      } else if (patient.ejectionFraction < 40) {
        group = '30-40%';
      } else if (patient.ejectionFraction < 50) {
        group = '40-50%';
      } else {
        group = '50%+';
      }

      if (patient.deathEvent) {
        efGroups[group]!['deceased'] = efGroups[group]!['deceased']! + 1;
      } else {
        efGroups[group]!['survived'] = efGroups[group]!['survived']! + 1;
      }
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barGroups: efGroups.entries.toList().asMap().entries.map((entry) {
          final index = entry.key;
          final group = entry.value;
          final survived = group.value['survived']!;
          final deceased = group.value['deceased']!;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: survived.toDouble(),
                color: Colors.green.shade600,
                width: 20,
              ),
              BarChartRodData(
                toY: deceased.toDouble(),
                color: Colors.red.shade600,
                width: 20,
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
                final labels = efGroups.keys.toList();
                if (value.toInt() < labels.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(labels[value.toInt()], style: const TextStyle(fontSize: 10)),
                  );
                }
                return const Text('');
              },
            ),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text('Ejection Fraction', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Text('Count', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true),
      ),
    );
  }

  Widget _buildCreatinineVsSurvival() {
    return ScatterChart(
      ScatterChartData(
        scatterSpots: widget.patients.map((p) {
          return ScatterSpot(
            p.serumCreatinine,
            p.time.toDouble(),
            dotPainter: FlDotCirclePainter(
              radius: 4,
              color: p.deathEvent ? Colors.red.shade400 : Colors.green.shade400,
              strokeWidth: 1,
              strokeColor: Colors.white,
            ),
          );
        }).toList(),
        scatterTouchData: ScatterTouchData(
          enabled: true,
          touchTooltipData: ScatterTouchTooltipData(
            getTooltipItems: (spot) {
              final patient = widget.patients.firstWhere(
                (p) => p.serumCreatinine == spot.x && p.time == spot.y.toInt(),
              );
              return ScatterTooltipItem(
                'Creatinine: ${spot.x.toStringAsFixed(1)}\nTime: ${spot.y.toInt()} days\n${patient.survivalStatus}',
                textStyle: TextStyle(
                  color: patient.deathEvent ? Colors.red.shade900 : Colors.green.shade900,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        minX: 0,
        maxX: 10,
        minY: 0,
        maxY: 300,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text('Serum Creatinine (mg/dL)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Text('Follow-up Time (days)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        gridData: const FlGridData(show: true),
      ),
    );
  }

  Widget _buildSodiumVsSurvival() {
    return ScatterChart(
      ScatterChartData(
        scatterSpots: widget.patients.map((p) {
          return ScatterSpot(
            p.serumSodium,
            p.time.toDouble(),
            dotPainter: FlDotCirclePainter(
              radius: 4,
              color: p.deathEvent ? Colors.red.shade400 : Colors.green.shade400,
              strokeWidth: 1,
              strokeColor: Colors.white,
            ),
          );
        }).toList(),
        scatterTouchData: ScatterTouchData(
          enabled: true,
          touchTooltipData: ScatterTouchTooltipData(
            getTooltipItems: (spot) {
              final patient = widget.patients.firstWhere(
                (p) => p.serumSodium == spot.x && p.time == spot.y.toInt(),
              );
              return ScatterTooltipItem(
                'Sodium: ${spot.x.toInt()}\nTime: ${spot.y.toInt()} days\n${patient.survivalStatus}',
                textStyle: TextStyle(
                  color: patient.deathEvent ? Colors.red.shade900 : Colors.green.shade900,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        minX: 110,
        maxX: 150,
        minY: 0,
        maxY: 300,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text('Serum Sodium (mEq/L)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            axisNameWidget: const Padding(
              padding: EdgeInsets.only(right: 8.0),
              child: Text('Follow-up Time (days)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        gridData: const FlGridData(show: true),
      ),
    );
  }

  Widget _buildInsights() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.amber.shade700),
                const SizedBox(width: 12),
                Text(
                  'Insights',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._getInsights().map((insight) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.arrow_right, color: Colors.blue.shade600, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(insight, style: const TextStyle(fontSize: 14)),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildLegendItem('Survived', Colors.green.shade600),
                const SizedBox(width: 16),
                _buildLegendItem('Deceased', Colors.red.shade600),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getInsights() {
    switch (selectedAnalysis) {
      case 'Age vs Ejection Fraction':
        return [
          'Green dots represent patients who survived, red dots represent deceased patients.',
          'Lower ejection fraction (EF) values generally indicate worse heart function.',
          'The scatter plot helps identify if age correlates with heart function.',
          'Hover over any dot to see detailed patient information.',
        ];
      case 'Age vs Survival':
        return [
          'Shows survival outcomes across different age groups.',
          'Older age groups may show different survival patterns.',
          'Green bars show survived patients, red bars show deceased patients.',
        ];
      case 'Ejection Fraction vs Survival':
        return [
          'Lower EF (<40%) is typically associated with reduced heart function.',
          'This chart shows how survival varies across different EF ranges.',
          'Green bars indicate survived patients, red bars indicate deceased.',
        ];
      case 'Serum Creatinine vs Survival':
        return [
          'Green dots represent survivors, red dots represent deceased patients.',
          'Higher serum creatinine levels may indicate impaired kidney function.',
          'Y-axis shows how long patients were followed up (follow-up time in days).',
          'Hover over any dot to see detailed patient information.',
        ];
      case 'Serum Sodium vs Survival':
        return [
          'Green dots represent survivors, red dots represent deceased patients.',
          'Low sodium levels (<135 mEq/L) can indicate worse prognosis.',
          'The scatter shows relationship between sodium levels and follow-up time.',
          'Hover over any dot to see detailed patient information.',
        ];
      default:
        return [];
    }
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
