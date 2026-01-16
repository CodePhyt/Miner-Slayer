import 'package:flutter/material.dart';
import '../theme/cyberpunk_theme.dart';

class ThreatScoreCard extends StatelessWidget {
  final int score;

  const ThreatScoreCard({super.key, required this.score});

  Color _getThreatColor() {
    if (score >= 70) return cyberpunkPink;
    if (score >= 50) return cyberpunkOrange;
    if (score >= 30) return cyberpunkYellow;
    return cyberpunkGreen;
  }

  String _getThreatLevel() {
    if (score >= 70) return 'CRITICAL';
    if (score >= 50) return 'HIGH';
    if (score >= 30) return 'MODERATE';
    return 'LOW';
  }

  @override
  Widget build(BuildContext context) {
    final threatColor = _getThreatColor();
    final threatLevel = _getThreatLevel();

    return Card(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: threatColor, width: 2),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              threatColor.withOpacity(0.1),
              threatColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THREAT SCORE',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  threatLevel,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: threatColor,
                      ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 12,
                        backgroundColor: cyberpunkGray,
                        valueColor: AlwaysStoppedAnimation<Color>(threatColor),
                      ),
                    ),
                    Text(
                      '$score',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: threatColor,
                            fontSize: 48,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'out of 100',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
