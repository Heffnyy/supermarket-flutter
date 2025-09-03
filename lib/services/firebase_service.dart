import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:oscar_supermarkets/models/user_model.dart';
import 'package:oscar_supermarkets/models/announcement_model.dart';
import 'package:oscar_supermarkets/models/survey_model.dart';
import 'package:oscar_supermarkets/models/conversation_model.dart';
import 'package:oscar_supermarkets/models/message_model.dart';
import 'package:oscar_supermarkets/models/advertisement_model.dart';
import 'package:oscar_supermarkets/models/contact_model.dart';
import 'package:oscar_supermarkets/services/fcm_notification_service.dart';
import 'dart:io';
import 'dart:async';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collections
  CollectionReference get _announcements => _firestore.collection('announcements');
  CollectionReference get _surveys => _firestore.collection('surveys');
  CollectionReference get _messages => _firestore.collection('messages');
  CollectionReference get _conversations => _firestore.collection('conversations');
  CollectionReference get _advertisements => _firestore.collection('advertisements');
  CollectionReference get _users => _firestore.collection('users');
  CollectionReference get _surveyResponses => _firestore.collection('survey_responses');
  CollectionReference get _contacts => _firestore.collection('contacts');
  CollectionReference get _problemReports => _firestore.collection('problem_reports');

  // Current user
  User? get currentUser => _auth.currentUser;

  // ANNOUNCEMENTS
  Future<List<AnnouncementModel>> getAnnouncements() async {
    try {
      final QuerySnapshot snapshot = await _announcements
          .where('isActive', isEqualTo: true)
          .get(); // Removed orderBy to avoid index requirement

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return AnnouncementModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting announcements: $e');
      return [];
    }
  }

  Future<String> createAnnouncement(AnnouncementModel announcement) async {
    try {
      final docRef = await _announcements.add(announcement.toFirestore());
      return docRef.id;
    } catch (e) {
      print('Error creating announcement: $e');
      throw Exception('Failed to create announcement');
    }
  }

  Future<void> updateAnnouncement(String id, Map<String, dynamic> data) async {
    try {
      await _announcements.doc(id).update(data);
    } catch (e) {
      print('Error updating announcement: $e');
      throw Exception('Failed to update announcement');
    }
  }

  // Add comment to announcement
  Future<void> addCommentToAnnouncement(String announcementId, Map<String, dynamic> commentData) async {
    try {
      print('Adding comment to announcement: $announcementId');
      print('Comment data: $commentData');
      
      // Get the current announcement
      final announcementDoc = await _announcements.doc(announcementId).get();
      if (!announcementDoc.exists) {
        throw Exception('Announcement not found');
      }
      
      final announcementData = announcementDoc.data() as Map<String, dynamic>;
      List<Map<String, dynamic>> currentComments = [];
      
      // Parse existing comments
      if (announcementData['comments'] != null) {
        currentComments = List<Map<String, dynamic>>.from(announcementData['comments']);
      }
      
      // Add new comment
      currentComments.add(commentData);
      
      // Update the announcement with the new comment
      await _announcements.doc(announcementId).update({
        'comments': currentComments,
        'updatedAt': Timestamp.now(),
      });
      
      print('Comment added successfully to announcement: $announcementId');
    } catch (e) {
      print('Error adding comment to announcement: $e');
      throw Exception('Failed to add comment: $e');
    }
  }

  // Get comments for a specific announcement
  Future<List<Map<String, dynamic>>> getAnnouncementComments(String announcementId) async {
    try {
      final announcementDoc = await _announcements.doc(announcementId).get();
      if (!announcementDoc.exists) {
        return [];
      }
      
      final announcementData = announcementDoc.data() as Map<String, dynamic>;
      List<Map<String, dynamic>> comments = [];
      
      if (announcementData['comments'] != null) {
        comments = List<Map<String, dynamic>>.from(announcementData['comments']);
      }
      
      return comments;
    } catch (e) {
      print('Error getting announcement comments: $e');
      return [];
    }
  }

  Future<void> deleteAnnouncement(String id) async {
    try {
      await _announcements.doc(id).delete();
    } catch (e) {
      print('Error deleting announcement: $e');
      throw Exception('Failed to delete announcement');
    }
  }

  // SURVEYS
  Future<List<SurveyModel>> getSurveys() async {
    try {
      final QuerySnapshot snapshot = await _surveys
          .where('isActive', isEqualTo: true)
          .get(); // Removed orderBy and expiresAt filter to avoid index requirement

      return snapshot.docs.map((doc) {
        return SurveyModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting surveys: $e');
      return [];
    }
  }

  Future<String> createSurvey(SurveyModel survey) async {
    try {
      final docRef = await _surveys.add(survey.toFirestore());
      return docRef.id;
    } catch (e) {
      print('Error creating survey: $e');
      throw Exception('Failed to create survey');
    }
  }

  Future<void> submitSurveyResponse(String surveyId, Map<String, dynamic> responses) async {
    try {
      final userId = currentUser?.uid;
      if (userId == null) throw Exception('User not authenticated');

      print('Submitting survey response - Survey ID: $surveyId, User ID: $userId, Responses: $responses'); // Debug log

      // Check if user has already answered this survey
      final existingResponse = await _surveyResponses
          .where('surveyId', isEqualTo: surveyId)
          .where('userId', isEqualTo: userId)
          .get();
      
      if (existingResponse.docs.isNotEmpty) {
        throw Exception('You have already answered this survey');
      }

      final responseData = {
        'surveyId': surveyId,
        'userId': userId,
        'responses': responses,
        'submittedAt': Timestamp.now(),
      };
      
      print('Storing response data: $responseData'); // Debug log
      await _surveyResponses.add(responseData);

      // Update survey response count
      await _surveys.doc(surveyId).update({
        'totalResponses': FieldValue.increment(1),
      });
      
      print('Survey response submitted successfully'); // Debug log
    } catch (e) {
      print('Error submitting survey response: $e');
      throw Exception('Failed to submit survey response');
    }
  }

  // Check if user has already answered a survey
  Future<bool> hasUserAnsweredSurvey(String surveyId) async {
    try {
      final userId = currentUser?.uid;
      if (userId == null) return false;

      final existingResponse = await _surveyResponses
          .where('surveyId', isEqualTo: surveyId)
          .where('userId', isEqualTo: userId)
          .get();
      
      return existingResponse.docs.isNotEmpty;
    } catch (e) {
      print('Error checking if user answered survey: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getSurveyResponses(String surveyId) async {
    try {
      print('Fetching survey responses for survey: $surveyId'); // Debug log
      final QuerySnapshot snapshot = await _surveyResponses
          .where('surveyId', isEqualTo: surveyId)
          .get(); // Removed orderBy to avoid index requirement

      print('Found ${snapshot.docs.length} response documents'); // Debug log
      
      final responses = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        print('Response data: $data'); // Debug log
        return {
          'id': doc.id,
          'surveyId': data['surveyId'],
          'userId': data['userId'],
          'responses': data['responses'],
          'submittedAt': data['submittedAt'] is Timestamp 
              ? (data['submittedAt'] as Timestamp).toDate().toIso8601String()
              : data['submittedAt'].toString(),
        };
      }).toList();
      
      print('Processed responses: $responses'); // Debug log
      return responses;
    } catch (e) {
      print('Error getting survey responses: $e');
      return [];
    }
  }

  Future<void> deleteSurvey(String id) async {
    try {
      await _surveys.doc(id).delete();
    } catch (e) {
      print('Error deleting survey: $e');
      throw Exception('Failed to delete survey');
    }
  }

  Future<void> updateSurvey(String id, Map<String, dynamic> data) async {
    try {
      await _surveys.doc(id).update(data);
    } catch (e) {
      print('Error updating survey: $e');
      throw Exception('Failed to update survey');
    }
  }

  // MESSAGES & CONVERSATIONS
  Future<List<ConversationModel>> getConversations(String userId) async {
    try {
      final QuerySnapshot snapshot = await _conversations
          .where('participantIds', arrayContains: userId)
          .orderBy('updatedAt', descending: true)
          .get();

      final List<ConversationModel> conversations = [];
      
      for (final doc in snapshot.docs) {
        final conversation = ConversationModel.fromFirestore(doc);
        conversations.add(conversation);
      }

      return conversations;
    } catch (e) {
      print('Error getting conversations: $e');
      return [];
    }
  }

  Future<ConversationModel> createConversation(List<String> participantIds) async {
    try {
      final conversationData = {
        'participantIds': participantIds,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'unreadCount': 0,
      };

      final docRef = await _conversations.add(conversationData);
      
      // Populate participants for the new conversation
      final List<UserModel> participants = [];
      for (final participantId in participantIds) {
        final user = await getUser(participantId);
        if (user != null) {
          participants.add(user);
        }
      }
      
      // Create a conversation model with populated participants
      final conversation = ConversationModel(
        id: docRef.id,
        participantIds: participantIds,
        createdAt: DateTime.now(),
        lastMessageTime: DateTime.now(),
        isActive: true,
        status: 'active',
        unreadCount: 0,
        participants: participants,
      );
      
      return conversation;
    } catch (e) {
      print('Error creating conversation: $e');
      rethrow;
    }
  }

  Future<String> sendMessage(String conversationId, MessageModel message) async {
    try {
      // Add message to messages collection
      final messageRef = await _messages.add(message.toFirestore());
      
      // Update conversation
      await _conversations.doc(conversationId).update({
        'lastMessage': message.toFirestore(),
        'updatedAt': Timestamp.now(),
        'unreadCount': FieldValue.increment(1),
      });

      return messageRef.id;
    } catch (e) {
      print('Error sending message: $e');
      throw Exception('Failed to send message');
    }
  }

  Future<List<MessageModel>> getMessages(String conversationId) async {
    try {
      final QuerySnapshot snapshot = await _messages
          .where('conversationId', isEqualTo: conversationId)
          .orderBy('timestamp', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        return MessageModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting messages: $e');
      return [];
    }
  }

  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _messages.doc(messageId).update({
        'isRead': true,
      });
    } catch (e) {
      print('Error marking message as read: $e');
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    try {
      // Delete all messages in the conversation first
      final messagesSnapshot = await _messages
          .where('conversationId', isEqualTo: conversationId)
          .get();
      
      for (final doc in messagesSnapshot.docs) {
        await doc.reference.delete();
      }
      
      // Then delete the conversation
      await _conversations.doc(conversationId).delete();
    } catch (e) {
      print('Error deleting conversation: $e');
      throw Exception('Failed to delete conversation');
    }
  }

  // Clear all messages in a conversation without deleting the conversation
  Future<void> clearChatMessages(String conversationId) async {
    try {
      // Get all messages in the conversation
      final messagesSnapshot = await _messages
          .where('conversationId', isEqualTo: conversationId)
          .get();
      
      // Delete all messages
      for (final doc in messagesSnapshot.docs) {
        await doc.reference.delete();
      }
      
      // Update conversation to reset last message and unread count
      await _conversations.doc(conversationId).update({
        'lastMessage': null,
        'unreadCount': 0,
        'updatedAt': Timestamp.now(),
      });
      
      print('Chat messages cleared for conversation: $conversationId');
    } catch (e) {
      print('Error clearing chat messages: $e');
      throw Exception('Failed to clear chat messages');
    }
  }

  // ADVERTISEMENTS
  Future<List<AdvertisementModel>> getAdvertisements({String? advertiserId}) async {
    try {
      Query query = _advertisements;
      
      if (advertiserId != null) {
        query = query.where('advertiserId', isEqualTo: advertiserId);
      }
      
      final QuerySnapshot snapshot = await query
          .orderBy('submittedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return AdvertisementModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting advertisements: $e');
      return [];
    }
  }

  Future<String> createAdvertisement(AdvertisementModel advertisement) async {
    try {
      final docRef = await _advertisements.add(advertisement.toFirestore());
      
      // Send notification to all users about new advertisement
      await _sendAdvertisementNotification(advertisement);
      
      return docRef.id;
    } catch (e) {
      print('Error creating advertisement: $e');
      throw Exception('Failed to create advertisement');
    }
  }

  // Send notification to all users about new advertisement
  Future<void> _sendAdvertisementNotification(AdvertisementModel advertisement) async {
    try {
      // Get all users to send notifications to
      final usersSnapshot = await _users.get();
      final users = usersSnapshot.docs;
      
      // Create notification data
      final notificationData = {
        'title': '🎉 New Special Offer!',
        'body': '${advertisement.title} - ${advertisement.description}',
        'type': 'advertisement',
        'advertisementId': advertisement.id,
        'timestamp': Timestamp.now(),
        'data': {
          'type': 'advertisement',
          'advertisementId': advertisement.id,
          'title': advertisement.title,
          'description': advertisement.description,
        }
      };

      // Send to each user (in a real app, you'd use FCM to send to all users at once)
      for (final userDoc in users) {
        final userData = userDoc.data() as Map<String, dynamic>;
        final fcmToken = userData['fcmToken'];
        
        if (fcmToken != null && fcmToken.isNotEmpty) {
          // In a real implementation, you'd send this via FCM
          // For now, we'll store it in a notifications collection
          await _firestore.collection('notifications').add({
            'userId': userDoc.id,
            'fcmToken': fcmToken,
            'notification': notificationData,
            'isRead': false,
            'createdAt': Timestamp.now(),
          });
        }
      }
      
      print('Advertisement notification sent to ${users.length} users');
    } catch (e) {
      print('Error sending advertisement notification: $e');
      // Don't throw here as we don't want to fail the advertisement creation
    }
  }

  Future<void> updateAdvertisement(AdvertisementModel advertisement) async {
    try {
      await _advertisements.doc(advertisement.id).update(advertisement.toFirestore());
    } catch (e) {
      print('Error updating advertisement: $e');
      throw Exception('Failed to update advertisement');
    }
  }

  Future<void> updateAdvertisementFields(String id, Map<String, dynamic> fields) async {
    try {
      await _advertisements.doc(id).update(fields);
    } catch (e) {
      print('Error updating advertisement fields: $e');
      throw Exception('Failed to update advertisement fields');
    }
  }

  Future<void> deleteAdvertisement(String id) async {
    try {
      await _advertisements.doc(id).delete();
    } catch (e) {
      print('Error deleting advertisement: $e');
      throw Exception('Failed to delete advertisement');
    }
  }

  Future<void> incrementAdvertisementViews(String id) async {
    try {
      await _advertisements.doc(id).update({
        'views': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing views: $e');
    }
  }

  Future<void> incrementAdvertisementClicks(String id) async {
    try {
      await _advertisements.doc(id).update({
        'clicks': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing clicks: $e');
    }
  }

  // CONTACTS
  Future<List<ContactModel>> getContacts() async {
    try {
      final QuerySnapshot snapshot = await _contacts
          .where('isActive', isEqualTo: true)
          .orderBy('category')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ContactModel.fromMap({
          'id': doc.id,
          ...data,
        });
      }).toList();
    } catch (e) {
      print('Error getting contacts: $e');
      return [];
    }
  }

  Future<List<ContactModel>> getOfficialContacts() async {
    try {
      final QuerySnapshot snapshot = await _contacts
          .where('isActive', isEqualTo: true)
          .where('isOfficial', isEqualTo: true)
          .orderBy('category')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ContactModel.fromMap({
          'id': doc.id,
          ...data,
        });
      }).toList();
    } catch (e) {
      print('Error getting official contacts: $e');
      return [];
    }
  }

  // APPROVED ADVERTISEMENTS
  Future<List<AdvertisementModel>> getApprovedAdvertisements() async {
    try {
      final QuerySnapshot snapshot = await _advertisements
          .where('status', isEqualTo: 'Approved')
          .where('isActive', isEqualTo: true)
          .orderBy('approvedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return AdvertisementModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting approved advertisements: $e');
      return [];
    }
  }

  // FILE UPLOAD
  Future<String> uploadImage(File image, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(image);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      throw Exception('Failed to upload image');
    }
  }

  Future<String> uploadFile(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading file: $e');
      throw Exception('Failed to upload file');
    }
  }

  // USERS
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _users.doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  Future<List<UserModel>> getAdminUsers() async {
    try {
      final QuerySnapshot snapshot = await _users
          .where('userType', isEqualTo: 'admin')
          .get();

      return snapshot.docs.map((doc) {
        return UserModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting admin users: $e');
      return [];
    }
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _users.doc(userId).update(data);
    } catch (e) {
      print('Error updating user: $e');
      throw Exception('Failed to update user');
    }
  }

  // REAL-TIME UPDATES
  Stream<List<AnnouncementModel>> announcementsStream() {
    return _announcements
        .orderBy('createdAt', descending: true)
        .limit(50) // Limit to avoid performance issues
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AnnouncementModel.fromFirestore(doc);
      }).toList();
    });
  }

  Stream<List<SurveyModel>> surveysStream() {
    return _surveys
        .orderBy('createdAt', descending: true)
        .limit(50) // Limit to avoid performance issues
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return SurveyModel.fromFirestore(doc);
      }).toList();
    });
  }

  Stream<List<ConversationModel>> conversationsStream(String userId) {
    return _conversations
        .where('participantIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ConversationModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<MessageModel>> messagesStream(String conversationId) {
    return _messages
        .where('conversationId', isEqualTo: conversationId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MessageModel.fromFirestore(doc);
      }).toList();
    });
  }

  Stream<List<AdvertisementModel>> advertisementsStream({String? advertiserId}) {
    Query query = _advertisements;
    
    if (advertiserId != null) {
      query = query.where('advertiserId', isEqualTo: advertiserId);
    }
    
    return query
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AdvertisementModel.fromFirestore(doc);
      }).toList();
    });
  }

  // Simple method for advertiser dashboard that avoids index requirements
  Stream<List<AdvertisementModel>> advertiserAdvertisementsStream(String advertiserId) {
    return _advertisements
        .where('advertiserId', isEqualTo: advertiserId)
        .snapshots()
        .map((snapshot) {
      final ads = snapshot.docs.map((doc) {
        return AdvertisementModel.fromFirestore(doc);
      }).toList();
      
      // Sort in memory to avoid Firestore index requirements
      ads.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      
      return ads;
    });
  }

  // ADMIN MESSAGES
  Stream<List<ConversationModel>> adminConversationsStream() {
    return _conversations
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ConversationModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<UserModel>> usersStream() {
    return _users
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return UserModel.fromMap(data);
            })
            .toList());
  }

  Future<ConversationModel?> findExistingConversation(List<String> participantIds) async {
    try {
      // Sort participant IDs to ensure consistent matching
      final sortedParticipantIds = List<String>.from(participantIds)..sort();
      
      final query = _conversations
          .where('participantIds', arrayContains: sortedParticipantIds[0]);
      
      final snapshot = await query.get();
      
      for (final doc in snapshot.docs) {
        final conversation = ConversationModel.fromFirestore(doc);
        
        // Check if all participants match (order doesn't matter)
        if (conversation.participantIds.length == sortedParticipantIds.length &&
            conversation.participantIds.every((id) => sortedParticipantIds.contains(id))) {
          return conversation;
        }
      }
      
      return null;
    } catch (e) {
      print('Error finding existing conversation: $e');
      return null;
    }
  }

  // PROBLEM REPORTS
  Future<String> createProblemReport(Map<String, dynamic> reportData) async {
    try {
      final docRef = await _problemReports.add(reportData);
      return docRef.id;
    } catch (e) {
      print('Error creating problem report: $e');
      throw Exception('Failed to create problem report');
    }
  }

  Future<void> updateProblemReportStatus(String reportId, String newStatus, {String? adminResponse}) async {
    try {
      final updateData = {
        'status': newStatus,
        'updatedAt': Timestamp.now(),
      };
      
      if (adminResponse != null) {
        updateData['adminResponse'] = adminResponse;
        updateData['adminResponseAt'] = Timestamp.now();
      }
      
      if (newStatus == 'Resolved') {
        updateData['resolvedAt'] = Timestamp.now();
      }
      
      await _problemReports.doc(reportId).update(updateData);
    } catch (e) {
      print('Error updating problem report status: $e');
      throw Exception('Failed to update problem report status');
    }
  }

  Stream<QuerySnapshot> problemReportsStream() {
    return _problemReports
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<Map<String, dynamic>?> getProblemReport(String reportId) async {
    try {
      final doc = await _problemReports.doc(reportId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      print('Error getting problem report: $e');
      return null;
    }
  }
}
