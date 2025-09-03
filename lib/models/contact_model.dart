import 'package:cloud_firestore/cloud_firestore.dart';

class ContactModel {
  final String id;
  final String name;
  final String phoneNumber;
  final String category;
  final String description;
  final bool isOfficial;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? adminId;
  final String? adminName;

  ContactModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.category,
    this.description = '',
    this.isOfficial = false,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.adminId,
    this.adminName,
  });

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      isOfficial: map['isOfficial'] ?? false,
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
      adminId: map['adminId'],
      adminName: map['adminName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'category': category,
      'description': description,
      'isOfficial': isOfficial,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'adminId': adminId,
      'adminName': adminName,
    };
  }

  ContactModel copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? category,
    String? description,
    bool? isOfficial,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? adminId,
    String? adminName,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      category: category ?? this.category,
      description: description ?? this.description,
      isOfficial: isOfficial ?? this.isOfficial,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      adminId: adminId ?? this.adminId,
      adminName: adminName ?? this.adminName,
    );
  }

  String get formattedPhoneNumber {
    // Basic phone number formatting
    if (phoneNumber.length == 10) {
      return '(${phoneNumber.substring(0, 3)}) ${phoneNumber.substring(3, 6)}-${phoneNumber.substring(6)}';
    }
    return phoneNumber;
  }

  String get displayName {
    if (isOfficial) {
      return '$name (Official)';
    }
    return name;
  }
}
