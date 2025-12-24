import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/google_sheets_service.dart';
import '../widgets/project_card.dart';
import '../widgets/status_chip.dart';
import '../screens/project_detail_screen.dart';
import '../models/project_model.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<Project> _filteredProjects = [];
  String _selectedStatus = 'All';
  String _selectedPriority = 'All';
  String _searchQuery = '';
  bool _isLoading = true;

  final List<String> _statuses = [
    'All',
    'Not Started',
    'In Progress',
    'Review',
    'Testing',
    'Done',
    'On Hold',
  ];

  final List<String> _priorities = [
    'All',
    'High',
    'Medium',
    'Low',
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final sheetsService = context.read<GoogleSheetsService>();
    await sheetsService.fetchProjects();
    setState(() {
      _filteredProjects = sheetsService.projects;
      _isLoading = false;
    });
  }

  void _applyFilters() {
    final sheetsService = context.read<GoogleSheetsService>();
    List<Project> filtered = sheetsService.projects;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((project) =>
              project.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              project.developer
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              project.notes.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Apply status filter
    if (_selectedStatus != 'All') {
      filtered = filtered
          .where((project) => project.status == _selectedStatus)
          .toList();
    }

    // Apply priority filter
    if (_selectedPriority != 'All') {
      filtered = filtered
          .where((project) => project.priority == _selectedPriority)
          .toList();
    }

    setState(() {
      _filteredProjects = filtered;
    });
  }

  Widget _buildFilterBar() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Search projects...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
                _applyFilters();
              },
            ),
            const SizedBox(height: 12),

            // Filter chips
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    items: _statuses.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value!;
                      });
                      _applyFilters();
                    },
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedPriority,
                    items: _priorities.map((priority) {
                      return DropdownMenuItem(
                        value: priority,
                        child: Text(priority),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPriority = value!;
                      });
                      _applyFilters();
                    },
                    decoration: InputDecoration(
                      labelText: 'Priority',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSummary() {
    final totalProjects = _filteredProjects.length;
    final completed = _filteredProjects.where((p) => p.isCompleted).length;
    final active = _filteredProjects.where((p) => !p.isCompleted).length;
    final overdue = _filteredProjects.where((p) => p.isOverdue).length;
    final avgProgress = totalProjects > 0
        ? _filteredProjects.map((p) => p.progress).reduce((a, b) => a + b) ~/
            totalProjects
        : 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', totalProjects.toString(), Colors.blue),
          _buildStatItem('Active', active.toString(), Colors.orange),
          _buildStatItem('Done', completed.toString(), Colors.green),
          _buildStatItem('Overdue', overdue.toString(), Colors.red),
          _buildStatItem('Avg %', '$avgProgress%', Colors.purple),
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildProjectsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredProjects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.folder_open, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No projects found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Try adjusting your search or filters'
                  : 'Add a new project to get started',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProjects,
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProjects,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredProjects.length,
        itemBuilder: (context, index) {
          final project = _filteredProjects[index];
          return ProjectCard(
            project: project,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProjectDetailScreen(project: project),
                ),
              );
            },
            onUpdateStatus: () {
              _showUpdateStatusDialog(project);
            },
          );
        },
      ),
    );
  }

  void _showUpdateStatusDialog(Project project) {
    final sheetsService = context.read<GoogleSheetsService>();
    String? newStatus;
    int progress = project.progress;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Project Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: project.status,
                items:
                    _statuses.where((status) => status != 'All').map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (value) {
                  newStatus = value;
                },
                decoration: const InputDecoration(
                  labelText: 'Status',
                ),
              ),
              const SizedBox(height: 16),
              Slider(
                value: progress.toDouble(),
                min: 0,
                max: 100,
                divisions: 20,
                label: '$progress%',
                onChanged: (value) {
                  setState(() {
                    progress = value.round();
                  });
                },
              ),
              Text('Progress: $progress%'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (newStatus != null) {
                  await sheetsService.updateProjectStatus(
                    project.id,
                    newStatus!,
                    progress,
                  );
                  await _loadProjects();
                  Navigator.pop(context);

                  // Show success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${project.name} updated to $newStatus'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProjects,
          ),
          if (user?.isAdmin ?? false)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                // TODO: Add new project
              },
            ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          _buildStatsSummary(),
          const SizedBox(height: 16),
          Expanded(
            child: _buildProjectsList(),
          ),
        ],
      ),
    );
  }
}
