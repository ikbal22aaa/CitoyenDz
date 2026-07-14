import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = Uuid();

  Stream<QuerySnapshot> getReportsStream({
    String? category,
    String? status,
    String? userId,
  }) {
    Query query = _firestore.collection('reports').orderBy('createdAt', descending: true);
    if (category != null) query = query.where('category', isEqualTo: category);
    if (status != null) query = query.where('status', isEqualTo: status);
    if (userId != null) query = query.where('userId', isEqualTo: userId);
    return query.snapshots();
  }

  Future<List<Report>> getAllReports({String? statusFilter}) async {
    Query query = _firestore.collection('reports').orderBy('createdAt', descending: true);
    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }
    final snap = await query.get();
    return snap.docs.map((d) => Report.fromMap(d.data() as Map<String, dynamic>, d.id)).toList();
  }

  Future<Report?> getReport(String id) async {
    final doc = await _firestore.collection('reports').doc(id).get();
    if (!doc.exists) return null;
    return Report.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<String> createReport({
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
    final reportId = _uuid.v4();
    String? photoUrl;

    if (imagePath != null) {
      photoUrl = await uploadImage(imagePath, reportId);
    }

    final report = Report(
      id: reportId,
      userId: userId,
      userName: userName,
      userPhotoUrl: userPhotoUrl,
      title: title,
      description: description,
      category: category,
      latitude: latitude,
      longitude: longitude,
      address: address,
      photoUrl: photoUrl,
    );

    await _firestore.collection('reports').doc(reportId).set(report.toMap());

    await _firestore.collection('users').doc(userId).update({
      'reportsCount': FieldValue.increment(1),
    });

    return reportId;
  }

  Future<void> updateReportStatus({
    required String reportId,
    required String status,
    String? resolutionNotes,
  }) async {
    final data = <String, dynamic>{
      'status': status,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
    if (status == 'resolved') {
      data['resolvedAt'] = Timestamp.fromDate(DateTime.now());
      if (resolutionNotes != null) data['resolutionNotes'] = resolutionNotes;
    }
    await _firestore.collection('reports').doc(reportId).update(data);

    if (status == 'resolved') {
      final report = await getReport(reportId);
      if (report != null) {
        await _firestore.collection('users').doc(report.userId).update({
          'resolvedCount': FieldValue.increment(1),
        });
      }
    }
  }

  Future<void> toggleUpvote(String reportId, String userId) async {
    final docRef = _firestore.collection('reports').doc(reportId);
    await _firestore.runTransaction((tx) async {
      final doc = await tx.get(docRef);
      if (!doc.exists) return;
      final data = doc.data() as Map<String, dynamic>;
      final upvoterIds = List<String>.from(data['upvoterIds'] ?? []);
      if (upvoterIds.contains(userId)) {
        upvoterIds.remove(userId);
      } else {
        upvoterIds.add(userId);
      }
      tx.update(docRef, {
        'upvotes': upvoterIds.length,
        'upvoterIds': upvoterIds,
      });
    });
  }

  Future<String> uploadImage(String imagePath, String reportId) async {
    final ref = _storage.ref().child('reports/$reportId.jpg');
      await ref.putFile(File(imagePath));
    return await ref.getDownloadURL();
  }

  Stream<QuerySnapshot> getReportsInBounds(
    double swLat, double swLng, double neLat, double neLng,
  ) {
    return _firestore
        .collection('reports')
        .where('latitude', isGreaterThanOrEqualTo: swLat)
        .where('latitude', isLessThanOrEqualTo: neLat)
        .orderBy('latitude')
        .snapshots();
  }
}
