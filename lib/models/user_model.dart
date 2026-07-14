import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String? email;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final int points;
  final List<String> badgeIds;
  final int reportsCount;
  final int resolvedCount;

  AppUser({
    required this.uid,
    this.email,
    required this.displayName,
    this.photoUrl,
    DateTime? createdAt,
    this.points = 0,
    this.badgeIds = const [],
    this.reportsCount = 0,
    this.resolvedCount = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'createdAt': Timestamp.fromDate(createdAt),
    'points': points,
    'badgeIds': badgeIds,
    'reportsCount': reportsCount,
    'resolvedCount': resolvedCount,
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    uid: map['uid'] ?? '',
    email: map['email'],
    displayName: map['displayName'] ?? '',
    photoUrl: map['photoUrl'],
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    points: map['points'] ?? 0,
    badgeIds: List<String>.from(map['badgeIds'] ?? []),
    reportsCount: map['reportsCount'] ?? 0,
    resolvedCount: map['resolvedCount'] ?? 0,
  );

  AppUser copyWith({
    String? displayName,
    String? photoUrl,
    int? points,
    List<String>? badgeIds,
    int? reportsCount,
    int? resolvedCount,
  }) => AppUser(
    uid: uid,
    email: email,
    displayName: displayName ?? this.displayName,
    photoUrl: photoUrl ?? this.photoUrl,
    createdAt: createdAt,
    points: points ?? this.points,
    badgeIds: badgeIds ?? this.badgeIds,
    reportsCount: reportsCount ?? this.reportsCount,
    resolvedCount: resolvedCount ?? this.resolvedCount,
  );
}
