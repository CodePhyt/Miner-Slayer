import 'package:flutter/material.dart';
import '../theme/cyberpunk_theme.dart';

class SystemStatsCard extends StatelessWidget {
  final double cpuPercent;
  final double memoryPercent;
  final int totalProcesses;

  const SystemStatsCard({
    super.key,
    required this.cpuPercent,
    required this.memoryPercent,
    required this.totalProcesses,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SYSTEM',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            _buildStatItem(
              context,
              'CPU',
              cpuPercent,
              cyberpunkCyan,
            ),
            const SizedBox(height: 16),
            _buildStatItem(
              context,
              'MEMORY',
              memoryPercent,
              cyberpunkPurple,
            ),
            const SizedBox(height: 16),
            _buildProcessCount(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    double percent,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '${percent.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 8,
            backgroundColor: cyberpunkDark,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessCount(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cyberpunkGray,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cyberpunkGreen.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'PROCESSES',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            '$totalProcesses',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: cyberpunkGreen,
                ),
          ),
        ],
      ),
    );
  }
}
