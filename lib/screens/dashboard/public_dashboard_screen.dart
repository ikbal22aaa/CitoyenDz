import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/report_provider.dart';

import '../../config/theme.dart';

class PublicDashboardScreen extends StatelessWidget {
  const PublicDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard public')),
      body: Consumer<ReportProvider>(
        builder: (_, provider, __) {
          if (provider.reports.isEmpty) {
            return const Center(child: Text('Aucune donnée disponible'));
          }

          final counts = provider.statusCounts;
          final total = provider.reports.length;
          final resolved = counts['resolved'] ?? 0;
          final inProgress = counts['in_progress'] ?? 0;
          final pending = counts['pending'] ?? 0;

          final resolutionRate = total > 0 ? (resolved / total * 100).toStringAsFixed(1) : '0';

          final categoryCounts = <String, int>{};
          for (final r in provider.reports) {
            categoryCounts[r.category] = (categoryCounts[r.category] ?? 0) + 1;
          }
          final sortedCategories = categoryCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Vue d\'ensemble', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _StatCard(title: 'Total', value: '$total', icon: Icons.report, color: AppTheme.primaryColor)),
                    const SizedBox(width: 8),
                    Expanded(child: _StatCard(title: 'Résolus', value: '$resolved', icon: Icons.check_circle, color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _StatCard(title: 'En cours', value: '$inProgress', icon: Icons.build, color: Colors.blue)),
                    const SizedBox(width: 8),
                    Expanded(child: _StatCard(title: 'Taux résolution', value: '$resolutionRate%', icon: Icons.trending_up, color: Colors.orange)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Statut des signalements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _StatusBar(label: 'Fix Pending', count: pending, total: total, color: const Color(0xFFFFC107)),
                        const SizedBox(height: 12),
                        _StatusBar(label: 'In Progress', count: inProgress, total: total, color: Colors.blue),
                        const SizedBox(height: 12),
                        _StatusBar(label: 'Resolved', count: resolved, total: total, color: Colors.green),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Catégories les plus signalées', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: sortedCategories.take(5).map((entry) {
                        final ratio = total > 0 ? entry.value / total : 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 120,
                                child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w500)),
                              ),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    backgroundColor: Colors.grey.shade200,
                                    color: AppTheme.primaryColor,
                                    minHeight: 8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(width: 30, child: Text('${entry.value}', textAlign: TextAlign.right)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Répartition par service municipal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildServiceChart(provider.reports),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceChart(List reports) {
    final serviceCounts = <String, int>{};
    for (final r in reports) {
      final s = (r as dynamic).municipalityService as String;
      serviceCounts[s] = (serviceCounts[s] ?? 0) + 1;
    }
    final sorted = serviceCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = reports.length;

    return Column(
      children: sorted.map((e) {
        final pct = total > 0 ? (e.value / total * 100).toStringAsFixed(0) : '0';
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(width: 140, child: Text(e.key, style: const TextStyle(fontSize: 13))),
              Text('$pct%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const Spacer(),
              Text('${e.value}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _StatusBar({required this.label, required this.count, required this.total, required this.color});

  @override
  Widget build(BuildContext context) {
    final ratio = total > 0 ? count / total : 0.0;
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              backgroundColor: Colors.grey.shade200,
              color: color,
              minHeight: 10,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(width: 40, child: Text('$count', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
      ],
    );
  }
}
