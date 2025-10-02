// lib/screens/patient_list_screen.dart

import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import 'patient_detail_screen.dart';

class PatientListScreen extends StatefulWidget {
  final List<Patient> patients;

  const PatientListScreen({super.key, required this.patients});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  List<Patient> filteredPatients = [];
  String searchQuery = '';
  String filterType = 'All';

  @override
  void initState() {
    super.initState();
    filteredPatients = widget.patients;
  }

  void _filterPatients() {
    setState(() {
      filteredPatients = widget.patients.where((patient) {
        bool matchesFilter = true;
        
        if (filterType == 'Survived') {
          matchesFilter = !patient.deathEvent;
        } else if (filterType == 'Deceased') {
          matchesFilter = patient.deathEvent;
        } else if (filterType == 'Male') {
          matchesFilter = patient.sex;
        } else if (filterType == 'Female') {
          matchesFilter = !patient.sex;
        } else if (filterType == 'Diabetes') {
          matchesFilter = patient.diabetes;
        } else if (filterType == 'Smoking') {
          matchesFilter = patient.smoking;
        }
        
        return matchesFilter;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 900;
    final crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Records'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search patients...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    _buildFilterChip('Survived'),
                    _buildFilterChip('Deceased'),
                    _buildFilterChip('Male'),
                    _buildFilterChip('Female'),
                    _buildFilterChip('Diabetes'),
                    _buildFilterChip('Smoking'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Showing ${filteredPatients.length} of ${widget.patients.length} patients',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: (isTablet || isDesktop)
                ? GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filteredPatients.length,
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24.0 : 16.0),
                    itemBuilder: (context, index) {
                      final patient = filteredPatients[index];
                      return _buildPatientCard(patient, index);
                    },
                  )
                : ListView.builder(
                    itemCount: filteredPatients.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemBuilder: (context, index) {
                      final patient = filteredPatients[index];
                      return _buildPatientCard(patient, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: filterType == label,
        onSelected: (selected) {
          setState(() {
            filterType = label;
            _filterPatients();
          });
        },
        selectedColor: Theme.of(context).primaryColor.withOpacity(0.3),
      ),
    );
  }

  Widget _buildPatientCard(Patient patient, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: patient.deathEvent ? Colors.red : Colors.green,
          child: Text(
            '${index + 1}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          'Patient #${index + 1}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Age: ${patient.age.toInt()} | ${patient.sexString}'),
            Text(
              'Status: ${patient.survivalStatus}',
              style: TextStyle(
                color: patient.deathEvent ? Colors.red : Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PatientDetailScreen(
                patient: patient,
                patientIndex: index + 1,
              ),
            ),
          );
        },
      ),
    );
  }
}