import 'package:cloud_firestore/cloud_firestore.dart';

class Report {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String title;
  final String description;
  final String category;
  final String status;
  final double latitude;
  final double longitude;
  final String address;
  final String? photoUrl;
  final String municipalityService;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;
  final String? resolutionNotes;
  final int upvotes;
  final List<String> upvoterIds;

  Report({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.title,
    required this.description,
    required this.category,
    this.status = 'pending',
    required this.latitude,
    required this.longitude,
    required this.address,
    this.photoUrl,
    String? municipalityService,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.resolvedAt,
    this.resolutionNotes,
    this.upvotes = 0,
    this.upvoterIds = const [],
  })  : municipalityService = municipalityService ?? category,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'userName': userName,
    'userPhotoUrl': userPhotoUrl,
    'title': title,
    'description': description,
    'category': category,
    'status': status,
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'photoUrl': photoUrl,
    'municipalityService': municipalityService,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
    'resolutionNotes': resolutionNotes,
    'upvotes': upvotes,
    'upvoterIds': upvoterIds,
  };

  factory Report.fromMap(Map<String, dynamic> map, String docId) => Report(
    id: docId,
    userId: map['userId'] ?? '',
    userName: map['userName'] ?? '',
    userPhotoUrl: map['userPhotoUrl'],
    title: map['title'] ?? '',
    description: map['description'] ?? '',
    category: map['category'] ?? 'Autre',
    status: map['status'] ?? 'pending',
    latitude: (map['latitude'] ?? 0.0).toDouble(),
    longitude: (map['longitude'] ?? 0.0).toDouble(),
    address: map['address'] ?? '',
    photoUrl: map['photoUrl'],
    municipalityService: map['municipalityService'],
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    resolvedAt: (map['resolvedAt'] as Timestamp?)?.toDate(),
    resolutionNotes: map['resolutionNotes'],
    upvotes: map['upvotes'] ?? 0,
    upvoterIds: List<String>.from(map['upvoterIds'] ?? []),
  );

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Fix Pending';
      case 'in_progress': return 'In Progress';
      case 'resolved': return 'Resolved';
      default: return status;
    }
  }

  Report copyWith({
    String? status,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    String? resolutionNotes,
    int? upvotes,
    List<String>? upvoterIds,
  }) => Report(
    id: id,
    userId: userId,
    userName: userName,
    userPhotoUrl: userPhotoUrl,
    title: title,
    description: description,
    category: category,
    status: status ?? this.status,
    latitude: latitude,
    longitude: longitude,
    address: address,
    photoUrl: photoUrl,
    municipalityService: municipalityService,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    resolvedAt: resolvedAt ?? this.resolvedAt,
    resolutionNotes: resolutionNotes ?? this.resolutionNotes,
    upvotes: upvotes ?? this.upvotes,
    upvoterIds: upvoterIds ?? this.upvoterIds,
  );
}
