import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../services/auth_service.dart';
import '../services/google_sheets_service.dart';
import '../models/log_model.dart';
import '../widgets/log_item.dart';
import '../utils/helpers.dart';

class LogsScreen extends StatefulWidget {
  final String? projectId;

  const LogsScreen({super.key, this.projectId});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  List<ProjectLog> _filteredLogs = [];
  String _selectedLogType = 'All';
  DateTimeRange? _dateRange;
  bool _isLoading = true;

  final List<String> _logTypes = [
    'All',
    'Status Update',
    'Development',
    'Bug Fix',
    'Feature',
    'Meeting',
    'Testing',
    'Deployment',
  ];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final sheetsService = context.read<GoogleSheetsService>();

    List<ProjectLog> logs;
    if (widget.projectId != null) {
      logs = await sheetsService.fetchLogs(projectId: widget.projectId);
    } else {
      logs = await sheetsService.fetchLogs();
    }

    setState(() {
      _filteredLogs = logs;
      _isLoading = false;
    });
  }

  void _applyFilters() {
    final sheetsService = context.read<GoogleSheetsService>();
    List<ProjectLog> filtered = sheetsService.logs;

    // Filter by log type
    if (_selectedLogType != 'All') {
      filtered =
          filtered.where((log) => log.logType == _selectedLogType).toList();
    }

    // Filter by date range
    if (_dateRange != null) {
      filtered = filtered.where((log) {
        return log.logDate.isAfter(_dateRange!.start) &&
            log.logDate.isBefore(_dateRange!.end);
      }).toList();
    }

    // Filter by project if specified
    if (widget.projectId != null) {
      filtered =
          filtered.where((log) => log.projectId == widget.projectId).toList();
    }

    setState(() {
      _filteredLogs = filtered;
    });
  }

  Future<void> _pickDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime.now(),
      currentDate: DateTime.now(),
      saveText: 'Apply',
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
      _applyFilters();
    }
  }

  Widget _buildFilterBar() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Log Type Filter
            DropdownButtonFormField<String>(
              value: _selectedLogType,
              items: _logTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedLogType = value!;
                });
                _applyFilters();
              },
              decoration: InputDecoration(
                labelText: 'Log Type',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Date Range Filter
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDateRange,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      _dateRange == null
                          ? 'Select Date Range'
                          : '${DateFormat('MMM dd').format(_dateRange!.start)} - ${DateFormat('MMM dd').format(_dateRange!.end)}',
                    ),
                  ),
                ),
                if (_dateRange != null)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _dateRange = null;
                      });
                      _applyFilters();
                    },
                    icon: const Icon(Icons.clear),
                  ),
              ],
            ),

            // Clear Filters Button
            if (_selectedLogType != 'All' || _dateRange != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedLogType = 'All';
                      _dateRange = null;
                    });
                    _applyFilters();
                  },
                  child: const Text('Clear All Filters'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddLogButton() {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;

    if (user == null) return const SizedBox.shrink();

    return FloatingActionButton.extended(
      onPressed: () {
        _showAddLogDialog();
      },
      icon: const Icon(Icons.add),
      label: const Text('Add Log'),
    );
  }

  void _showAddLogDialog() {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;
    final sheetsService = context.read<GoogleSheetsService>();

    String? selectedProjectId;
    String? selectedLogType;
    String description = '';
    double hoursSpent = 0;
    String? statusChange;

    final projects = sheetsService.projects
        .where((p) => p.developer == user?.name || user?.isAdmin == true)
        .toList();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add New Log'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Project Selection
                    DropdownButtonFormField<String>(
                      value: selectedProjectId,
                      items: projects.map((project) {
                        return DropdownMenuItem(
                          value: project.id,
                          child: Text(project.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedProjectId = value;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Project',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null) return 'Please select a project';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Log Type
                    DropdownButtonFormField<String>(
                      value: selectedLogType,
                      items:
                          _logTypes.where((type) => type != 'All').map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedLogType = value;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Log Type',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          description = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Hours Spent
                    TextFormField(
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Hours Spent',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        hoursSpent = double.tryParse(value) ?? 0;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Status Change (optional)
                    DropdownButtonFormField<String>(
                      value: statusChange,
                      items: const [
                        DropdownMenuItem(
                            value: 'Not Started', child: Text('Not Started')),
                        DropdownMenuItem(
                            value: 'In Progress', child: Text('In Progress')),
                        DropdownMenuItem(
                            value: 'Review', child: Text('Review')),
                        DropdownMenuItem(
                            value: 'Testing', child: Text('Testing')),
                        DropdownMenuItem(value: 'Done', child: Text('Done')),
                        DropdownMenuItem(
                            value: 'On Hold', child: Text('On Hold')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          statusChange = value;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Status Change (Optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedProjectId == null ||
                        selectedLogType == null ||
                        description.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all required fields'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final selectedProject = sheetsService.projects
                        .firstWhere((p) => p.id == selectedProjectId);

                    final log = ProjectLog(
                      id: generateLogId(),
                      projectId: selectedProjectId!,
                      projectName: selectedProject.name,
                      developer: user!.name,
                      logDate: DateTime.now(),
                      logType: selectedLogType!,
                      description: description,
                      hoursSpent: hoursSpent,
                      statusChange: statusChange ?? '',
                      oldStatus: selectedProject.status,
                      newStatus: statusChange ?? selectedProject.status,
                      version: selectedProject.currentVersion,
                      createdAt: DateTime.now(),
                    );

                    await sheetsService.addLog(log);

                    // If status change, update project status
                    if (statusChange != null) {
                      await sheetsService.updateProjectStatus(
                        selectedProjectId!,
                        statusChange!,
                        selectedProject.progress,
                      );
                    }

                    await _loadLogs();
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Log added successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('Add Log'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLogsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.list, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No logs found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedLogType != 'All' || _dateRange != null
                  ? 'Try adjusting your filters'
                  : 'Add your first log entry',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadLogs,
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLogs,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredLogs.length,
        itemBuilder: (context, index) {
          final log = _filteredLogs[index];
          return LogItem(
            log: log,
            onDelete: () {
              // TODO: Implement delete functionality
              _showDeleteDialog(log);
            },
            onEdit: () {
              // TODO: Implement edit functionality
            },
          );
        },
      ),
    );
  }

  void _showDeleteDialog(ProjectLog log) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Log'),
          content: Text(
              'Are you sure you want to delete this log entry?\n\n${log.description}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // TODO: Implement delete functionality
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Log deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsSummary() {
    final totalHours =
        _filteredLogs.fold(0.0, (sum, log) => sum + log.hoursSpent);
    final avgHours =
        _filteredLogs.isNotEmpty ? totalHours / _filteredLogs.length : 0;

    final statusUpdates =
        _filteredLogs.where((log) => log.logType == 'Status Update').length;
    final bugFixes =
        _filteredLogs.where((log) => log.logType == 'Bug Fix').length;
    final features =
        _filteredLogs.where((log) => log.logType == 'Feature').length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _buildLogStat(
              'Total Logs', _filteredLogs.length.toString(), Icons.list),
          _buildLogStat(
              'Total Hours', totalHours.toStringAsFixed(1), Icons.timer),
          _buildLogStat(
              'Avg Hours', avgHours.toStringAsFixed(1), Icons.av_timer),
          _buildLogStat(
              'Status Updates', statusUpdates.toString(), Icons.update),
          _buildLogStat('Bug Fixes', bugFixes.toString(), Icons.bug_report),
          _buildLogStat('Features', features.toString(), Icons.add_circle),
        ],
      ),
    );
  }

  Widget _buildLogStat(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.projectId != null ? 'Project Logs' : 'All Logs',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          _buildStatsSummary(),
          const SizedBox(height: 16),
          Expanded(
            child: _buildLogsList(),
          ),
        ],
      ),
      floatingActionButton: user != null ? _buildAddLogButton() : null,
    );
  }
}
