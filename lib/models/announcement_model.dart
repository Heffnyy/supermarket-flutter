import 'package:cloud_firestore/cloud_firestore.dart';

class AnnouncementModel {
  final String id;
  final String title;
  final String content;
  final String author;
  final String category;
  final String priority;
  final DateTime createdAt;
  final bool isActive;
  final String? imageUrl;
  final String? fileUrl;
  final String? authorId;
  final List<String> tags;
  final int views;
  final int likes;
  final List<CommentModel> comments;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.category,
    required this.priority,
    required this.createdAt,
    required this.isActive,
    this.imageUrl,
    this.fileUrl,
    this.authorId,
    this.tags = const [],
    this.views = 0,
    this.likes = 0,
    this.comments = const [],
  });

  factory AnnouncementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Parse comments if they exist
    List<CommentModel> comments = [];
    if (data['comments'] != null) {
      comments = (data['comments'] as List)
          .map((commentData) => CommentModel.fromMap(commentData))
          .toList();
    }
    
    return AnnouncementModel(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      author: data['author'] ?? '',
      category: data['category'] ?? '',
      priority: data['priority'] ?? 'Medium',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
      imageUrl: data['imageUrl'],
      fileUrl: data['fileUrl'],
      authorId: data['authorId'],
      tags: List<String>.from(data['tags'] ?? []),
      views: data['views'] ?? 0,
      likes: data['likes'] ?? 0,
      comments: comments,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'content': content,
      'author': author,
      'category': category,
      'priority': priority,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
      'imageUrl': imageUrl,
      'fileUrl': fileUrl,
      'authorId': authorId,
      'tags': tags,
      'views': views,
      'likes': likes,
      'comments': comments.map((comment) => comment.toMap()).toList(),
    };
  }

  AnnouncementModel copyWith({
    String? id,
    String? title,
    String? content,
    String? author,
    String? category,
    String? priority,
    DateTime? createdAt,
    bool? isActive,
    String? imageUrl,
    String? fileUrl,
    String? authorId,
    List<String>? tags,
    int? views,
    int? likes,
    List<CommentModel>? comments,
  }) {
    return AnnouncementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      imageUrl: imageUrl ?? this.imageUrl,
      fileUrl: fileUrl ?? this.fileUrl,
      authorId: authorId ?? this.authorId,
      tags: tags ?? this.tags,
      views: views ?? this.views,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
    );
  }
}

class CommentModel {
  final String id;
  final String userId;
  final String userName;
  final String content;
  final bool isAnonymous;
  final DateTime createdAt;
  final List<String> likes;
  final List<String> dislikes;

  CommentModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.content,
    this.isAnonymous = false,
    required this.createdAt,
    this.likes = const [],
    this.dislikes = const [],
  });

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      content: map['content'] ?? '',
      isAnonymous: map['isAnonymous'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      likes: List<String>.from(map['likes'] ?? []),
      dislikes: List<String>.from(map['dislikes'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'content': content,
      'isAnonymous': isAnonymous,
      'createdAt': Timestamp.fromDate(createdAt),
      'likes': likes,
      'dislikes': dislikes,
    };
  }

  CommentModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? content,
    bool? isAnonymous,
    DateTime? createdAt,
    List<String>? likes,
    List<String>? dislikes,
  }) {
    return CommentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      content: content ?? this.content,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
    );
  }
}
