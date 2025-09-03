import 'package:cloud_firestore/cloud_firestore.dart';

class AdvertisementModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String category;
  final String status;
  final DateTime submittedAt;
  final String location;
  final String contactPhone;
  final String? website;
  final int views;
  final int clicks;
  final String advertiserId;
  final String? advertiserName;
  final bool isActive;
  final DateTime? approvedAt;
  final String? approvedBy;
  final DateTime? rejectedAt;
  final String? rejectedBy;
  final String? rejectionReason;
  final List<String> tags;
  final Map<String, dynamic>? metadata;

  AdvertisementModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.category,
    required this.status,
    required this.submittedAt,
    required this.location,
    required this.contactPhone,
    this.website,
    this.views = 0,
    this.clicks = 0,
    required this.advertiserId,
    this.advertiserName,
    this.isActive = true,
    this.approvedAt,
    this.approvedBy,
    this.rejectedAt,
    this.rejectedBy,
    this.rejectionReason,
    this.tags = const [],
    this.metadata,
  });

  factory AdvertisementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Helper function to parse timestamp
    DateTime? parseTimestamp(dynamic timestamp) {
      if (timestamp == null) return null;
      if (timestamp is Timestamp) return timestamp.toDate();
      if (timestamp is String) {
        try {
          return DateTime.parse(timestamp);
        } catch (e) {
          print('Error parsing timestamp string: $timestamp');
          return null;
        }
      }
      return null;
    }
    
    return AdvertisementModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      category: data['category'] ?? '',
      status: data['status'] ?? 'Pending',
      submittedAt: parseTimestamp(data['submittedAt']) ?? DateTime.now(),
      location: data['location'] ?? '',
      contactPhone: data['contactPhone'] ?? '',
      website: data['website'],
      views: data['views'] ?? 0,
      clicks: data['clicks'] ?? 0,
      advertiserId: data['advertiserId'] ?? '',
      advertiserName: data['advertiserName'],
      isActive: data['isActive'] ?? true,
      approvedAt: parseTimestamp(data['approvedAt']),
      approvedBy: data['approvedBy'],
      rejectedAt: parseTimestamp(data['rejectedAt']),
      rejectedBy: data['rejectedBy'],
      rejectionReason: data['rejectionReason'],
      tags: List<String>.from(data['tags'] ?? []),
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'status': status,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'location': location,
      'contactPhone': contactPhone,
      'website': website,
      'views': views,
      'clicks': clicks,
      'advertiserId': advertiserId,
      'advertiserName': advertiserName,
      'isActive': isActive,
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'approvedBy': approvedBy,
      'rejectedAt': rejectedAt != null ? Timestamp.fromDate(rejectedAt!) : null,
      'rejectedBy': rejectedBy,
      'rejectionReason': rejectionReason,
      'tags': tags,
      'metadata': metadata,
    };
  }

  AdvertisementModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? category,
    String? status,
    DateTime? submittedAt,
    String? location,
    String? contactPhone,
    String? website,
    int? views,
    int? clicks,
    String? advertiserId,
    String? advertiserName,
    bool? isActive,
    DateTime? approvedAt,
    String? approvedBy,
    DateTime? rejectedAt,
    String? rejectedBy,
    String? rejectionReason,
    List<String>? tags,
    Map<String, dynamic>? metadata,
  }) {
    return AdvertisementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      location: location ?? this.location,
      contactPhone: contactPhone ?? this.contactPhone,
      website: website ?? this.website,
      views: views ?? this.views,
      clicks: clicks ?? this.clicks,
      advertiserId: advertiserId ?? this.advertiserId,
      advertiserName: advertiserName ?? this.advertiserName,
      isActive: isActive ?? this.isActive,
      approvedAt: approvedAt ?? this.approvedAt,
      approvedBy: approvedBy ?? this.approvedBy,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      rejectedBy: rejectedBy ?? this.rejectedBy,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      tags: tags ?? this.tags,
      metadata: metadata ?? this.metadata,
    );
  }

  double get ctr => views > 0 ? (clicks / views) * 100 : 0.0;
}
