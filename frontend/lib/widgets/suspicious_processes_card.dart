import 'package:flutter/material.dart';
import '../models/dashboard_data.dart';
import '../theme/cyberpunk_theme.dart';

class SuspiciousProcessesCard extends StatelessWidget {
  final List<SuspiciousProcess> processes;

  const SuspiciousProcessesCard({super.key, required this.processes});

  @override
  Widget build(BuildContext context) {
    if (processes.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.shield,
                  color: cyberpunkGreen,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Suspicious Processes Detected',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Your system appears to be clean',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning,
                  color: cyberpunkPink,
                ),
                const SizedBox(width: 8),
                Text(
                  'SUSPICIOUS PROCESSES (${processes.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: cyberpunkPink,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: processes.length,
              itemBuilder: (context, index) {
                final process = processes[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cyberpunkPink.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: cyberpunkPink, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              process.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: cyberpunkPink,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: cyberpunkDark,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'PID: ${process.pid}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        process.reason,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: cyberpunkOrange,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildMetric(
                            context,
                            'CPU',
                            '${process.cpu.toStringAsFixed(1)}%',
                            cyberpunkOrange,
                          ),
                          const SizedBox(width: 16),
                          _buildMetric(
                            context,
                            'MEM',
                            '${process.memory.toStringAsFixed(1)}%',
                            cyberpunkPurple,
                          ),
                        ],
                      ),
                      if (process.hash != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Hash: ${process.hash!.substring(0, 16)}...',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
