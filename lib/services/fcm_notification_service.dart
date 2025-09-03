import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oscar_supermarkets/models/advertisement_model.dart';

class FCMNotificationService {
  static final FCMNotificationService _instance = FCMNotificationService._internal();
  factory FCMNotificationService() => _instance;
  FCMNotificationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Send notification to all users about new advertisement
  Future<void> sendAdvertisementNotification(AdvertisementModel advertisement) async {
    try {
      // Get all users
      final usersSnapshot = await _firestore.collection('users').get();
      final users = usersSnapshot.docs;
      
      // Create notification data
      final notificationData = {
        'title': '🎉 New Special Offer at Oscar Supermarkets!',
        'body': '${advertisement.title} - ${advertisement.description}',
        'type': 'advertisement',
        'advertisementId': advertisement.id,
        'timestamp': Timestamp.now(),
        'data': {
          'type': 'advertisement',
          'advertisementId': advertisement.id,
          'title': advertisement.title,
          'description': advertisement.description,
          'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        }
      };

      // Store notification in Firestore for each user
      final batch = _firestore.batch();
      
      for (final userDoc in users) {
        final userData = userDoc.data() as Map<String, dynamic>;
        final fcmToken = userData['fcmToken'];
        
        if (fcmToken != null && fcmToken.isNotEmpty) {
          // Add to notifications collection
          final notificationRef = _firestore.collection('notifications').doc();
          batch.set(notificationRef, {
            'userId': userDoc.id,
            'fcmToken': fcmToken,
            'notification': notificationData,
            'isRead': false,
            'createdAt': Timestamp.now(),
            'advertisementId': advertisement.id,
          });
        }
      }
      
      // Commit the batch
      await batch.commit();
      
      print('Advertisement notification stored for ${users.length} users');
      
      // In a production app, you would also send via FCM here
      // await _sendFCMNotification(users, notificationData);
      
    } catch (e) {
      print('Error sending advertisement notification: $e');
    }
  }

  // Send FCM notification to multiple users (for production use)
  Future<void> _sendFCMNotification(List<QueryDocumentSnapshot> users, Map<String, dynamic> notificationData) async {
    try {
      // This would typically be done via a Cloud Function or your backend
      // For now, we'll just log that we would send it
      print('Would send FCM notification: $notificationData');
      
      // In production, you would:
      // 1. Call your backend API or Cloud Function
      // 2. Send the notification data
      // 3. Handle delivery receipts
      
    } catch (e) {
      print('Error sending FCM notification: $e');
    }
  }

  // Get user's FCM token
  Future<String?> getUserFCMToken() async {
    try {
      final token = await _messaging.getToken();
      return token;
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  // Save user's FCM token to Firestore
  Future<void> saveUserFCMToken(String userId, String? fcmToken) async {
    try {
      if (fcmToken != null && fcmToken.isNotEmpty) {
        await _firestore.collection('users').doc(userId).update({
          'fcmToken': fcmToken,
          'lastTokenUpdate': Timestamp.now(),
        });
        print('FCM token saved for user: $userId');
      }
    } catch (e) {
      print('Error saving FCM token: $e');
    }
  }

  // Request notification permissions
  Future<void> requestNotificationPermissions() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      
      print('User granted permission: ${settings.authorizationStatus}');
    } catch (e) {
      print('Error requesting notification permissions: $e');
    }
  }

  // Subscribe to topics (useful for sending to specific user groups)
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      print('Subscribed to topic: $topic');
    } catch (e) {
      print('Error subscribing to topic: $e');
    }
  }

  // Unsubscribe from topics
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      print('Unsubscribed from topic: $topic');
    } catch (e) {
      print('Error unsubscribing from topic: $e');
    }
  }
}
