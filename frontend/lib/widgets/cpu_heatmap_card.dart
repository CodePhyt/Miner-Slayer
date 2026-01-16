import 'package:flutter/material.dart';
import '../models/dashboard_data.dart';
import '../theme/cyberpunk_theme.dart';

class CpuHeatmapCard extends StatelessWidget {
  final List<ProcessInfo> processes;
  final double cpuPercent;

  const CpuHeatmapCard({
    super.key,
    required this.processes,
    required this.cpuPercent,
  });

  Color _getCpuColor(double cpu) {
    if (cpu >= 70) return cyberpunkPink;
    if (cpu >= 40) return cyberpunkOrange;
    if (cpu >= 20) return cyberpunkYellow;
    if (cpu >= 10) return cyberpunkCyan;
    return cyberpunkGreen;
  }

  @override
  Widget build(BuildContext context) {
    // Get top CPU processes
    final topProcesses = List<ProcessInfo>.from(processes)
      ..sort((a, b) => b.cpu.compareTo(a.cpu));
    final top10 = topProcesses.take(10).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CPU HEATMAP',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cyberpunkGray,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: cyberpunkGreen),
                  ),
                  child: Text(
                    '${cpuPercent.toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: cyberpunkGreen,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: ListView.builder(
                itemCount: top10.length,
                itemBuilder: (context, index) {
                  final process = top10[index];
                  final color = _getCpuColor(process.cpu);
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cyberpunkGray,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: color.withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // CPU bar
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                process.name,
                                style: Theme.of(context).textTheme.bodyLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: process.cpu / 100,
                                  minHeight: 6,
                                  backgroundColor: cyberpunkDark,
                                  valueColor: AlwaysStoppedAnimation<Color>(color),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${process.cpu.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
