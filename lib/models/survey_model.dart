import 'package:cloud_firestore/cloud_firestore.dart';

enum QuestionType { rating, multipleChoice, text }

class SurveyModel {
  final String id;
  final String title;
  final String description;
  final List<SurveyQuestion> questions;
  final String category;
  final String status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int totalResponses;
  final bool isActive;
  final String? authorId;
  final String? authorName;
  final List<String> tags;

  SurveyModel({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.totalResponses = 0,
    required this.isActive,
    this.authorId,
    this.authorName,
    this.tags = const [],
  });

  factory SurveyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return SurveyModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      questions: (data['questions'] as List<dynamic>?)
          ?.map((q) => SurveyQuestion.fromFirestore(q))
          .toList() ?? [],
      category: data['category'] ?? '',
      status: data['status'] ?? 'Draft',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      totalResponses: data['totalResponses'] ?? 0,
      isActive: data['isActive'] ?? true,
      authorId: data['authorId'],
      authorName: data['authorName'],
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'questions': questions.map((q) => q.toFirestore()).toList(),
      'category': category,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'totalResponses': totalResponses,
      'isActive': isActive,
      'authorId': authorId,
      'authorName': authorName,
      'tags': tags,
    };
  }

  SurveyModel copyWith({
    String? id,
    String? title,
    String? description,
    List<SurveyQuestion>? questions,
    String? category,
    String? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    int? totalResponses,
    bool? isActive,
    String? authorId,
    String? authorName,
    List<String>? tags,
  }) {
    return SurveyModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      questions: questions ?? this.questions,
      category: category ?? this.category,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      totalResponses: totalResponses ?? this.totalResponses,
      isActive: isActive ?? this.isActive,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      tags: tags ?? this.tags,
    );
  }
}

class SurveyQuestion {
  final String id;
  final String question;
  final QuestionType type;
  final List<String> options;
  final bool isRequired;
  final String? helpText;

  SurveyQuestion({
    required this.id,
    required this.question,
    required this.type,
    this.options = const [],
    this.isRequired = true,
    this.helpText,
  });

  factory SurveyQuestion.fromFirestore(Map<String, dynamic> data) {
    return SurveyQuestion(
      id: data['id'] ?? '',
      question: data['question'] ?? '',
      type: QuestionType.values.firstWhere(
        (e) => e.toString() == 'QuestionType.${data['type']}',
        orElse: () => QuestionType.text,
      ),
      options: List<String>.from(data['options'] ?? []),
      isRequired: data['isRequired'] ?? true,
      helpText: data['helpText'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'question': question,
      'type': type.toString().split('.').last,
      'options': options,
      'isRequired': isRequired,
      'helpText': helpText,
    };
  }

  SurveyQuestion copyWith({
    String? id,
    String? question,
    QuestionType? type,
    List<String>? options,
    bool? isRequired,
    String? helpText,
  }) {
    return SurveyQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      type: type ?? this.type,
      options: options ?? this.options,
      isRequired: isRequired ?? this.isRequired,
      helpText: helpText ?? this.helpText,
    );
  }
}
