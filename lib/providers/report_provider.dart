import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();
  List<Report> _reports = [];
  Report? _selectedReport;
  bool _isLoading = false;
  String? _error;
  String _statusFilter = 'all';
  String? _categoryFilter;
  Stream<QuerySnapshot>? _reportsStream;

  List<Report> get reports => _reports;
  Report? get selectedReport => _selectedReport;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;
  String? get categoryFilter => _categoryFilter;

  List<Report> get filteredReports {
    var list = _reports;
    if (_statusFilter != 'all') {
      list = list.where((r) => r.status == _statusFilter).toList();
    }
    if (_categoryFilter != null) {
      list = list.where((r) => r.category == _categoryFilter).toList();
    }
    return list;
  }

  Map<String, int> get statusCounts {
    final counts = <String, int>{'pending': 0, 'in_progress': 0, 'resolved': 0};
    for (final r in _reports) {
      if (counts.containsKey(r.status)) counts[r.status] = counts[r.status]! + 1;
    }
    return counts;
  }

  void startListening({String? userId}) {
    _reportsStream = _reportService.getReportsStream(userId: userId);
    _reportsStream!.listen((snapshot) {
      _reports = snapshot.docs
          .map((d) => Report.fromMap(d.data() as Map<String, dynamic>, d.id))
          .toList();
      notifyListeners();
    });
  }

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  Future<void> loadReports() async {
    _isLoading = true;
    notifyListeners();
    try {
      _reports = await _reportService.getAllReports();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadReport(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      _selectedReport = await _reportService.getReport(id);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> createReport({
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String title,
    required String description,
    required String category,
    required double latitude,
    required double longitude,
    required String address,
    String? imagePath,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final id = await _reportService.createReport(
        userId: userId,
        userName: userName,
        userPhotoUrl: userPhotoUrl,
        title: title,
        description: description,
        category: category,
        latitude: latitude,
        longitude: longitude,
        address: address,
        imagePath: imagePath,
      );
      _isLoading = false;
      notifyListeners();
      return id;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> updateStatus(String reportId, String status, {String? notes}) async {
    try {
      await _reportService.updateReportStatus(
        reportId: reportId, status: status, resolutionNotes: notes,
      );
      await loadReport(reportId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleUpvote(String reportId, String userId) async {
    try {
      await _reportService.toggleUpvote(reportId, userId);
      await loadReport(reportId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
