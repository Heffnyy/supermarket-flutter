import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oscar_supermarkets/models/user_model.dart';
import 'package:oscar_supermarkets/models/message_model.dart';

class ConversationModel {
  final String id;
  final List<String> participantIds;
  final List<UserModel> participants;
  final MessageModel? lastMessage;
  final DateTime lastMessageTime;
  final bool isActive;
  final DateTime createdAt;
  final String? adminId;
  final String? userId;
  final String status; // 'active', 'ended', 'pending'
  final int unreadCount;

  ConversationModel({
    required this.id,
    required this.participantIds,
    required this.participants,
    this.lastMessage,
    required this.lastMessageTime,
    required this.isActive,
    required this.createdAt,
    this.adminId,
    this.userId,
    required this.status,
    this.unreadCount = 0,
  });

  factory ConversationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return ConversationModel(
      id: doc.id,
      participantIds: List<String>.from(data['participantIds'] ?? []),
      participants: [], // Will be populated separately
      lastMessage: data['lastMessage'] != null 
          ? MessageModel.fromMap(data['lastMessage'])
          : null,
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      adminId: data['adminId'],
      userId: data['userId'],
      status: data['status'] ?? 'active',
      unreadCount: data['unreadCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'participantIds': participantIds,
      'lastMessage': lastMessage?.toFirestore(),
      'lastMessageTime': Timestamp.fromDate(lastMessageTime),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'adminId': adminId,
      'userId': userId,
      'status': status,
      'unreadCount': unreadCount,
    };
  }

  ConversationModel copyWith({
    String? id,
    List<String>? participantIds,
    List<UserModel>? participants,
    MessageModel? lastMessage,
    DateTime? lastMessageTime,
    bool? isActive,
    DateTime? createdAt,
    String? adminId,
    String? userId,
    String? status,
    int? unreadCount,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      adminId: adminId ?? this.adminId,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
