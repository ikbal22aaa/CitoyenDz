import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/report_model.dart';

import '../../config/theme.dart';
import '../../widgets/status_badge.dart';

class ReportDetailScreen extends StatefulWidget {
  final String reportId;

  const ReportDetailScreen({super.key, required this.reportId});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().loadReport(widget.reportId);
    });
  }

  void _openInMaps(Report report) {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${report.latitude},${report.longitude}',
    );
    launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy à HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Détail du signalement')),
      body: Consumer<ReportProvider>(
        builder: (_, provider, __) {
          final report = provider.selectedReport;
          if (provider.isLoading && report == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (report == null) {
            return const Center(child: Text('Signalement introuvable'));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (report.photoUrl != null)
                  CachedNetworkImage(
                    imageUrl: report.photoUrl!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 250, color: Colors.grey.shade200,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 250, color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image, size: 48),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              report.title,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                          ),
                          StatusBadge(status: report.status, fontSize: 13),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundImage: report.userPhotoUrl != null
                                ? CachedNetworkImageProvider(report.userPhotoUrl!)
                                : null,
                            child: report.userPhotoUrl == null
                                ? Text(report.userName[0].toUpperCase())
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Text(report.userName, style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(width: 16),
                          Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(dateFormat.format(report.createdAt),
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(report.category,
                                style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w500)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(report.municipalityService,
                                style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () => _openInMaps(report),
                        child: Row(
                          children: [
                            Icon(Icons.location_on, color: AppTheme.primaryColor, size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                report.address,
                                style: TextStyle(color: AppTheme.primaryColor, decoration: TextDecoration.underline),
                              ),
                            ),
                            const Icon(Icons.open_in_new, size: 16, color: AppTheme.primaryColor),
                          ],
                        ),
                      ),
                      if (report.description.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(report.description, style: const TextStyle(fontSize: 15, height: 1.5)),
                      ],
                      if (report.resolvedAt != null) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green, size: 20),
                            const SizedBox(width: 8),
                            Text('Résolu le ${dateFormat.format(report.resolvedAt!)}',
                                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w500)),
                          ],
                        ),
                        if (report.resolutionNotes != null) ...[
                          const SizedBox(height: 8),
                          Text(report.resolutionNotes!,
                              style: TextStyle(color: Colors.grey.shade700)),
                        ],
                      ],
                      const SizedBox(height: 16),
                      const Divider(),
                      Row(
                        children: [
                          Consumer<AuthProvider>(
                            builder: (_, auth, __) => IconButton(
                              icon: Icon(
                                report.upvoterIds.contains(auth.userId)
                                    ? Icons.thumb_up
                                    : Icons.thumb_up_outlined,
                                color: report.upvoterIds.contains(auth.userId)
                                    ? AppTheme.primaryColor : null,
                              ),
                              onPressed: () {
                                if (auth.userId != null) {
                                  provider.toggleUpvote(report.id, auth.userId!);
                                }
                              },
                            ),
                          ),
                          Text('${report.upvotes}', style: const TextStyle(fontSize: 16)),
                          const Spacer(),
                          Icon(Icons.build_outlined, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(report.municipalityService,
                              style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
