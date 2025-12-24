import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../services/auth_service.dart';
import '../services/google_sheets_service.dart';
import '../widgets/developer_card.dart';
import '../models/developer_model.dart';
import '../screens/projects_screen.dart';

class DevelopersScreen extends StatefulWidget {
  const DevelopersScreen({super.key});

  @override
  State<DevelopersScreen> createState() => _DevelopersScreenState();
}

class _DevelopersScreenState extends State<DevelopersScreen> {
  List<Developer> _filteredDevelopers = [];
  String _selectedTeam = 'All';
  bool _isLoading = true;

  final List<String> _teams = [
    'All',
    'Team Blue',
    'Team Green',
    'Team Orange',
    'Team Purple',
  ];

  @override
  void initState() {
    super.initState();
    _loadDevelopers();
  }

  Future<void> _loadDevelopers() async {
    final sheetsService = context.read<GoogleSheetsService>();
    await sheetsService.fetchDevelopers();
    setState(() {
      _filteredDevelopers = sheetsService.developers;
      _isLoading = false;
    });
  }

  void _applyFilters() {
    final sheetsService = context.read<GoogleSheetsService>();
    List<Developer> filtered = sheetsService.developers;

    if (_selectedTeam != 'All') {
      filtered = filtered.where((dev) => dev.team == _selectedTeam).toList();
    }

    setState(() {
      _filteredDevelopers = filtered;
    });
  }

  Widget _buildFilterBar() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedTeam,
                items: _teams.map((team) {
                  return DropdownMenuItem(
                    value: team,
                    child: Text(team),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedTeam = value!;
                  });
                  _applyFilters();
                },
                decoration: InputDecoration(
                  labelText: 'Filter by Team',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: _loadDevelopers,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSummary() {
    final totalDevelopers = _filteredDevelopers.length;
    final activeDevelopers =
        _filteredDevelopers.where((dev) => dev.status == 'Active').length;
    final totalProjects =
        _filteredDevelopers.fold(0, (sum, dev) => sum + dev.totalProjects);
    final avgHealthScore = totalDevelopers > 0
        ? _filteredDevelopers
                .map((dev) => dev.avgHealthScore)
                .reduce((a, b) => a + b) /
            totalDevelopers
        : 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.spaceAround,
        children: [
          _buildStatCard(
            'Developers',
            totalDevelopers.toString(),
            Icons.people,
            Colors.blue,
          ),
          _buildStatCard(
            'Active',
            activeDevelopers.toString(),
            Icons.check_circle,
            Colors.green,
          ),
          _buildStatCard(
            'Total Projects',
            totalProjects.toString(),
            Icons.folder,
            Colors.orange,
          ),
          _buildStatCard(
            'Avg Health',
            '${avgHealthScore.toStringAsFixed(1)}%',
            Icons.health_and_safety,
            Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceChart() {
    if (_filteredDevelopers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Developer Performance',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(),
                series: <CartesianSeries>[
                  ColumnSeries<Map<String, dynamic>, String>(
                    dataSource: _filteredDevelopers.map((dev) {
                      return {
                        'name': dev.name,
                        'health': dev.avgHealthScore,
                        'completion': dev.completionRate,
                      };
                    }).toList(),
                    xValueMapper: (data, _) => data['name'],
                    yValueMapper: (data, _) => data['health'],
                    name: 'Health Score',
                    color: Colors.blue,
                  ),
                  ColumnSeries<Map<String, dynamic>, String>(
                    dataSource: _filteredDevelopers.map((dev) {
                      return {
                        'name': dev.name,
                        'health': dev.avgHealthScore,
                        'completion': dev.completionRate,
                      };
                    }).toList(),
                    xValueMapper: (data, _) => data['name'],
                    yValueMapper: (data, _) => data['completion'],
                    name: 'Completion Rate',
                    color: Colors.green,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDevelopersList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredDevelopers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No developers found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadDevelopers,
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDevelopers,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredDevelopers.length,
        itemBuilder: (context, index) {
          final developer = _filteredDevelopers[index];
          return DeveloperCard(
            developer: developer,
            onTap: () {
              _showDeveloperDetails(developer);
            },
            onViewProjects: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProjectsScreen(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showDeveloperDetails(Developer developer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blue,
                    child: Text(
                      developer.name.substring(0, 1),
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          developer.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          developer.team,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          developer.email,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Stats Grid
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _buildDetailStat('Total Projects',
                      developer.totalProjects.toString(), Icons.folder),
                  _buildDetailStat(
                      'Completed',
                      developer.completedProjects.toString(),
                      Icons.check_circle),
                  _buildDetailStat('Active',
                      developer.activeProjects.toString(), Icons.refresh),
                  _buildDetailStat(
                      'Health Score',
                      '${developer.avgHealthScore.toStringAsFixed(1)}%',
                      Icons.health_and_safety),
                ],
              ),

              const SizedBox(height: 20),

              // Performance
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Performance',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: developer.avgHealthScore / 100,
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                developer.avgHealthScore >= 80
                                    ? Colors.green
                                    : developer.avgHealthScore >= 60
                                        ? Colors.orange
                                        : Colors.red,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            developer.performanceLevel,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: developer.avgHealthScore >= 80
                                  ? Colors.green
                                  : developer.avgHealthScore >= 60
                                      ? Colors.orange
                                      : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // TODO: Show developer's projects
                      },
                      child: const Text('View Projects'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailStat(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDevelopers,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          _buildStatsSummary(),
          _buildPerformanceChart(),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Developer List',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildDevelopersList(),
          ),
        ],
      ),
    );
  }
}
