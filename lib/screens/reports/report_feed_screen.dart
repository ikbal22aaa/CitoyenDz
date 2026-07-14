import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/report_provider.dart';

import '../../config/constants.dart';
import '../../widgets/report_card.dart';
import '../../widgets/loading_widget.dart';
import 'report_detail_screen.dart';

class ReportFeedScreen extends StatefulWidget {
  const ReportFeedScreen({super.key});

  @override
  State<ReportFeedScreen> createState() => _ReportFeedScreenState();
}

class _ReportFeedScreenState extends State<ReportFeedScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Citizen Fix'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (v) {
              if (v == 'all') {
                context.read<ReportProvider>().setStatusFilter('all');
              } else {
                context.read<ReportProvider>().setStatusFilter(v);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'all', child: Text('Tous')),
              const PopupMenuItem(value: 'pending', child: Text('🟡 Fix Pending')),
              const PopupMenuItem(value: 'in_progress', child: Text('🔵 In Progress')),
              const PopupMenuItem(value: 'resolved', child: Text('🟢 Resolved')),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.category),
            onSelected: (v) {
              context.read<ReportProvider>().setCategoryFilter(v == 'all' ? null : v);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'all', child: Text('Toutes catégories')),
              ...AppConstants.reportCategories.map((c) => PopupMenuItem(value: c, child: Text(c))),
            ],
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading && provider.reports.isEmpty) {
            return const LoadingWidget(message: 'Chargement des signalements...');
          }

          if (provider.reports.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.inbox_outlined,
              title: 'Aucun signalement',
              subtitle: 'Soyez le premier à signaler un problème !',
            );
          }

          final reports = provider.filteredReports;
          if (reports.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.filter_alt_outlined,
              title: 'Aucun résultat',
              subtitle: 'Essayez de modifier vos filtres',
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadReports(),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: reports.length,
              itemBuilder: (_, i) => ReportCard(
                report: reports[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReportDetailScreen(reportId: reports[i].id),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
