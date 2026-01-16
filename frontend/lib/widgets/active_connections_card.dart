import 'package:flutter/material.dart';
import '../models/dashboard_data.dart';
import '../theme/cyberpunk_theme.dart';

class ActiveConnectionsCard extends StatelessWidget {
  final List<NetworkConnection> connections;
  final List<SuspiciousConnection> suspiciousConnections;

  const ActiveConnectionsCard({
    super.key,
    required this.connections,
    required this.suspiciousConnections,
  });

  @override
  Widget build(BuildContext context) {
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
                  'NETWORK CONNECTIONS',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (suspiciousConnections.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: cyberpunkPink.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: cyberpunkPink),
                    ),
                    child: Text(
                      '${suspiciousConnections.length} SUSPICIOUS',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: cyberpunkPink,
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: connections.isEmpty
                  ? Center(
                      child: Text(
                        'No active connections',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : ListView.builder(
                      itemCount: connections.take(20).length,
                      itemBuilder: (context, index) {
                        final conn = connections[index];
                        // Check if connection is suspicious (from backend or network scan)
                        final isSuspicious = conn.isSuspicious || 
                            suspiciousConnections.any(
                              (s) => conn.raddr != 'N/A' && 
                                    s.dstIp == conn.raddr.split(':').first,
                            );

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSuspicious
                                ? cyberpunkPink.withOpacity(0.1)
                                : cyberpunkGray,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSuspicious
                                  ? cyberpunkPink
                                  : cyberpunkGreen.withOpacity(0.3),
                              width: isSuspicious ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSuspicious ? Icons.warning : Icons.check_circle,
                                color: isSuspicious ? cyberpunkPink : cyberpunkGreen,
                                size: 16,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      conn.laddr,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    Text(
                                      '→ ${conn.raddr}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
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
                                  conn.status,
                                  style: Theme.of(context).textTheme.bodySmall,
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
