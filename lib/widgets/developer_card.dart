import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

import '../models/developer_model.dart';

class DeveloperCard extends StatelessWidget {
  final Developer developer;
  final VoidCallback onTap;
  final VoidCallback onViewProjects;
  final bool showDetails;

  const DeveloperCard({
    super.key,
    required this.developer,
    required this.onTap,
    required this.onViewProjects,
    this.showDetails = true,
  });

  Color _getPerformanceColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getPerformanceText(double score) {
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Good';
    if (score >= 40) return 'Average';
    return 'Needs Improvement';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with name and team
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile avatar
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: _getTeamColor(developer.team),
                    child: Text(
                      developer.name.substring(0, 1),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Name and team
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          developer.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getTeamColor(developer.team)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                developer.team,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _getTeamColor(developer.team),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: developer.status == 'Active'
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    developer.status == 'Active'
                                        ? Icons.circle
                                        : Icons.circle_outlined,
                                    size: 8,
                                    color: developer.status == 'Active'
                                        ? Colors.green
                                        : Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    developer.status,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: developer.status == 'Active'
                                          ? Colors.green
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.email,
                                size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                developer.email,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Performance gauge
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      children: [
                        SfRadialGauge(
                          axes: <RadialAxis>[
                            RadialAxis(
                              minimum: 0,
                              maximum: 100,
                              showLabels: false,
                              showTicks: false,
                              axisLineStyle: const AxisLineStyle(
                                thickness: 0.1,
                                color: Colors.grey,
                                thicknessUnit: GaugeSizeUnit.factor,
                              ),
                              pointers: <GaugePointer>[
                                RangePointer(
                                  value: developer.avgHealthScore,
                                  width: 0.2,
                                  sizeUnit: GaugeSizeUnit.factor,
                                  color: _getPerformanceColor(
                                      developer.avgHealthScore),
                                ),
                              ],
                              annotations: <GaugeAnnotation>[
                                GaugeAnnotation(
                                  positionFactor: 0.1,
                                  widget: Text(
                                    '${developer.avgHealthScore.toInt()}%',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: _getPerformanceColor(
                                          developer.avgHealthScore),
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
                ],
              ),

              const SizedBox(height: 16),

              // Project stats
              if (showDetails)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatColumn('Total',
                          developer.totalProjects.toString(), Icons.folder),
                      _buildStatColumn('Active',
                          developer.activeProjects.toString(), Icons.refresh),
                      _buildStatColumn(
                          'Done',
                          developer.completedProjects.toString(),
                          Icons.check_circle),
                      _buildStatColumn(
                          'Rate',
                          '${developer.completionRate.toInt()}%',
                          Icons.trending_up),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              // Performance indicator
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Performance: ${_getPerformanceText(developer.avgHealthScore)}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color:
                                _getPerformanceColor(developer.avgHealthScore),
                          ),
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: developer.avgHealthScore / 100,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getPerformanceColor(developer.avgHealthScore),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onViewProjects,
                      icon: const Icon(Icons.folder_open, size: 16),
                      label: const Text('View Projects'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: onTap,
                    icon: const Icon(Icons.info_outline),
                    tooltip: 'View Details',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Colors.blue),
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
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Color _getTeamColor(String team) {
    switch (team) {
      case 'Team Blue':
        return Colors.blue;
      case 'Team Green':
        return Colors.green;
      case 'Team Orange':
        return Colors.orange;
      case 'Team Purple':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
