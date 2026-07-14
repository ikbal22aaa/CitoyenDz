import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/badge_model.dart';
import '../models/user_model.dart';

class BadgeProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Badge> _allBadges = [];
  List<Badge> _userBadges = [];
  bool _isLoading = false;

  List<Badge> get allBadges => _allBadges;
  List<Badge> get userBadges => _userBadges;
  bool get isLoading => _isLoading;
  int get totalPoints => _userBadges.fold(0, (sum, b) => sum + b.points);

  Future<void> loadAllBadges() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snap = await _firestore.collection('badges').get();
      if (snap.docs.isEmpty) {
        _allBadges = Badge.defaultBadges();
        for (final badge in _allBadges) {
          await _firestore.collection('badges').doc(badge.id).set(badge.toMap());
        }
      } else {
        _allBadges = snap.docs
            .map((d) => Badge.fromMap(d.data(), d.id))
            .toList();
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> checkAndAwardBadges(AppUser user) async {
    if (_allBadges.isEmpty) await loadAllBadges();
    _isLoading = true;
    notifyListeners();

    final newBadgeIds = <String>[];
    for (final badge in _allBadges) {
      if (user.badgeIds.contains(badge.id)) continue;
      if (user.reportsCount >= badge.criteriaReports &&
          user.resolvedCount >= badge.criteriaResolved) {
        newBadgeIds.add(badge.id);
        await _firestore.collection('users').doc(user.uid).update({
          'badgeIds': FieldValue.arrayUnion([badge.id]),
          'points': FieldValue.increment(badge.points),
        });
      }
    }

    if (newBadgeIds.isNotEmpty) {
      final allIds = [...user.badgeIds, ...newBadgeIds];
      _userBadges = _allBadges.where((b) => allIds.contains(b.id)).toList();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUserBadges(List<String> badgeIds) async {
    if (_allBadges.isEmpty) await loadAllBadges();
    _userBadges = _allBadges.where((b) => badgeIds.contains(b.id)).toList();
    notifyListeners();
  }
}
