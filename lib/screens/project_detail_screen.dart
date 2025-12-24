import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

import '../services/google_sheets_service.dart';
import '../models/project_model.dart';
import '../widgets/status_chip.dart';
import '../screens/logs_screen.dart';
import '../utils/constants.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Project project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  late Project _project;
  List<Map<String, dynamic>> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
    _loadProjectLogs();
  }

  Future<void> _loadProjectLogs() async {
    final sheetsService = context.read<GoogleSheetsService>();
    final logs = await sheetsService.fetchLogs(projectId: _project.id);

    setState(() {
      _logs = logs.map((log) {
        return {
          'date': DateFormat('MMM dd, yyyy').format(log.logDate),
          'type': log.logType,
          'description': log.description,
          'developer': log.developer,
          'hours': log.hoursSpent,
        };
      }).toList();
      _isLoading = false;
    });
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            getStatusColor(_project.status).withOpacity(0.2),
            getStatusColor(_project.status).withOpacity(0.05),
          ],
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: getStatusColor(_project.status),
            child: Text(
              _project.name.substring(0, 1),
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
                  _project.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'By ${_project.developer}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          StatusChip(status: _project.status),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Progress',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_project.progress}% Complete',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: _project.progress / 100,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _project.progress >= 80
                              ? Colors.green
                              : _project.progress >= 50
                                  ? Colors.blue
                                  : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  children: [
                    Text(
                      'Health',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: getHealthColor(_project.healthScore),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_project.healthScore}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Project Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Priority', _project.priority),
            _buildInfoRow('Start Date', dateFormat.format(_project.startDate)),
            _buildInfoRow(
                'Last Update', dateFormat.format(_project.lastUpdate)),
            if (_project.dueDate != null)
              _buildInfoRow('Due Date', dateFormat.format(_project.dueDate!)),
            _buildInfoRow(
                'Days Since Update', '${_project.daysSinceUpdate} days'),
            _buildInfoRow('Current Version', _project.currentVersion),
            _buildInfoRow('Target Version', _project.targetVersion),
            _buildInfoRow('Branch Status', _project.branchStatus),
            if (_project.dependencies.isNotEmpty)
              _buildInfoRow('Dependencies', _project.dependencies),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinksSection() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Links & Files',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (_project.githubLink.isNotEmpty)
              _buildLinkButton(
                'GitHub Repository',
                Icons.code,
                _project.githubLink,
              ),
            if (_project.ccLink.isNotEmpty)
              _buildLinkButton(
                'CC Link',
                Icons.link,
                _project.ccLink,
              ),
            if (_project.apkFile.isNotEmpty)
              _buildLinkButton(
                'APK File',
                Icons.android,
                _project.apkFile,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkButton(String text, IconData icon, String url) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: OutlinedButton.icon(
        onPressed: () async {
          if (await canLaunchUrl(Uri.parse(url))) {
            await launchUrl(Uri.parse(url));
          }
        },
        icon: Icon(icon),
        label: Text(text),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          minimumSize: const Size(double.infinity, 48),
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    if (_project.notes.isEmpty) {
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
              'Notes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _project.notes,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitySection() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            LogsScreen(projectId: _project.id),
                      ),
                    );
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_logs.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No activity logs yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              Column(
                children: _logs.take(3).map((log) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue[50],
                      child: Icon(
                        _getLogIcon(log['type']),
                        color: Colors.blue,
                        size: 20,
                      ),
                    ),
                    title: Text(log['type']),
                    subtitle: Text(log['description']),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          log['date'],
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (log['hours'] > 0)
                          Text(
                            '${log['hours']}h',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green[700],
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getLogIcon(String logType) {
    switch (logType.toLowerCase()) {
      case 'status update':
        return Icons.update;
      case 'development':
        return Icons.code;
      case 'bug fix':
        return Icons.bug_report;
      case 'feature':
        return Icons.add_circle;
      case 'meeting':
        return Icons.people;
      default:
        return Icons.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_project.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Edit project
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProjectLogs,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressSection(),
            _buildInfoCard(),
            _buildLinksSection(),
            _buildNotesSection(),
            _buildActivitySection(),
            const SizedBox(height: 20),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LogsScreen(projectId: _project.id),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
