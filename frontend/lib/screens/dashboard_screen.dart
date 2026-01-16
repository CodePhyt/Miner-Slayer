import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/threat_score_card.dart';
import '../widgets/cpu_heatmap_card.dart';
import '../widgets/active_connections_card.dart';
import '../widgets/suspicious_processes_card.dart';
import '../widgets/system_stats_card.dart';
import '../theme/cyberpunk_theme.dart';
import '../services/notification_service.dart';
import '../models/dashboard_data.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  List<int> _notifiedProcesses = [];
  List<String> _notifiedConnections = [];
  int _lastThreatScore = 0;

  @override
  void initState() {
    super.initState();
    NotificationService.initialize();
  }

  void _checkAndNotify(DashboardData data) {
    // Notify on high threat score changes
    if (data.threatScore >= 70 && _lastThreatScore < 70) {
      NotificationService.showThreatAlert(
        title: '🚨 Critical Threat Level',
        body: 'Threat score has reached ${data.threatScore}!\n${data.suspiciousProcesses.length} suspicious processes detected.',
      );
    }
    _lastThreatScore = data.threatScore;

    // Notify on new suspicious processes
    for (final process in data.suspiciousProcesses) {
      if (!_notifiedProcesses.contains(process.pid)) {
        _notifiedProcesses.add(process.pid);
        
        // Check if CPU is very high (likely miner)
        if (process.cpu > 70) {
          NotificationService.showHighRiskThreat(
            processName: process.name,
            reason: process.reason,
          );
        } else {
          NotificationService.showThreatAlert(
            title: '⚠️ Suspicious Process Detected',
            body: '${process.name}\n${process.reason}',
            processName: process.name,
          );
        }
      }
    }

    // Notify on new suspicious connections
    for (final conn in data.suspiciousConnections) {
      final connKey = '${conn.dstIp}:${conn.dstPort}';
      if (!_notifiedConnections.contains(connKey)) {
        _notifiedConnections.add(connKey);
        NotificationService.showSuspiciousConnection(
          destination: '${conn.dstIp}:${conn.dstPort}',
          reason: conn.reason,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardStreamProvider);

    // Check for new threats and notify
    dashboardAsync.whenData((data) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndNotify(data);
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('MINERSLAYER'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(dashboardStreamProvider);
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: dashboardAsync.when(
        data: (data) => _buildDashboard(context, data),
        loading: () => const Center(
          child: CircularProgressIndicator(color: cyberpunkGreen),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: cyberpunkPink,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Connection Error',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Cannot connect to backend API',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(dashboardStreamProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bento Grid Layout
          _buildBentoGrid(context, data),
          const SizedBox(height: 24),
          // Suspicious Processes List
          SuspiciousProcessesCard(processes: data.suspiciousProcesses),
        ],
      ),
    );
  }

  Widget _buildBentoGrid(BuildContext context, data) {
    return Column(
      children: [
        // First Row: Threat Score (full width)
        ThreatScoreCard(score: data.threatScore),
        const SizedBox(height: 16),
        // Second Row: CPU Heatmap and System Stats (side by side)
        Row(
          children: [
            Expanded(
              flex: 2,
              child: CpuHeatmapCard(
                processes: data.processes,
                cpuPercent: data.cpuPercent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: SystemStatsCard(
                cpuPercent: data.cpuPercent,
                memoryPercent: data.memoryPercent,
                totalProcesses: data.totalProcesses,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Third Row: Active Connections
        ActiveConnectionsCard(
          connections: data.activeConnections,
          suspiciousConnections: data.suspiciousConnections,
        ),
      ],
    );
  }
}
