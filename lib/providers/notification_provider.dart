import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oscar_supermarkets/providers/auth_provider.dart';

class NotificationProvider extends ChangeNotifier {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  String? _fcmToken;
  bool _isInitialized = false;
  List<NotificationModel> _notifications = [];
  bool _permissionGranted = false;

  String? get fcmToken => _fcmToken;
  bool get isInitialized => _isInitialized;
  bool get permissionGranted => _permissionGranted;
  List<NotificationModel> get notifications => _notifications;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      debugPrint('Initializing notifications...');
      
      // Request permission for notifications
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      _permissionGranted = settings.authorizationStatus == AuthorizationStatus.authorized;
      
      if (_permissionGranted) {
        debugPrint('Notification permission granted');
        
        // Get FCM token
        _fcmToken = await _messaging.getToken();
        debugPrint('FCM Token: $_fcmToken');
        
        // Listen for token refresh
        _messaging.onTokenRefresh.listen((token) {
          debugPrint('FCM Token refreshed: $token');
          _fcmToken = token;
          _updateFCMToken(token);
        });

        // Initialize local notifications
        await _initializeLocalNotifications();

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

        // Handle notification taps when app is in background
        FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

        // Handle notification taps when app is terminated
        final initialMessage = await _messaging.getInitialMessage();
        if (initialMessage != null) {
          _handleNotificationTap(initialMessage);
        }

        _isInitialized = true;
        notifyListeners();
        
        debugPrint('Notifications initialized successfully');
      } else {
        debugPrint('Notification permission denied');
        _permissionGranted = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to initialize notifications: $e');
      _permissionGranted = false;
      notifyListeners();
    }
  }

  Future<void> _initializeLocalNotifications() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      debugPrint('Local notifications initialized');
    } catch (e) {
      debugPrint('Failed to initialize local notifications: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('Received foreground message: ${message.messageId}');
    
    try {
      // Show local notification
      await _showLocalNotification(message);
      
      // Add to notifications list
      final notification = NotificationModel(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ?? 'New Notification',
        body: message.notification?.body ?? '',
        data: message.data,
        timestamp: DateTime.now(),
        isRead: false,
        type: _getNotificationType(message.data),
      );
      
      _notifications.insert(0, notification);
      notifyListeners();
      
      // Store in Firestore for persistence
      await _storeNotificationInFirestore(notification);
      
    } catch (e) {
      debugPrint('Error handling foreground message: $e');
    }
  }

  Future<void> _handleNotificationTap(RemoteMessage message) async {
    debugPrint('Notification tapped: ${message.messageId}');
    
    try {
      // Handle notification tap when app is in background
      final notification = NotificationModel(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ?? 'New Notification',
        body: message.notification?.body ?? '',
        data: message.data,
        timestamp: DateTime.now(),
        isRead: true,
        type: _getNotificationType(message.data),
      );
      
      _notifications.insert(0, notification);
      notifyListeners();
      
      // Store in Firestore for persistence
      await _storeNotificationInFirestore(notification);
      
      // TODO: Navigate to appropriate screen based on notification data
      _handleNotificationNavigation(message.data);
      
    } catch (e) {
      debugPrint('Error handling notification tap: $e');
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'oscar_supermarkets_channel',
        'Oscar Supermarkets Notifications',
        channelDescription: 'Notifications from Oscar Supermarkets App',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        color: Color(0xFFE65100), // Oscar Supermarkets brand color
        category: AndroidNotificationCategory.message,
        visibility: NotificationVisibility.public,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        badgeNumber: 1,
        categoryIdentifier: 'oscar_supermarkets',
        threadIdentifier: 'oscar_supermarkets_thread',
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        message.hashCode,
        message.notification?.title ?? 'Oscar Supermarkets',
        message.notification?.body ?? 'You have a new notification',
        details,
        payload: message.data.toString(),
      );
      
      debugPrint('Local notification shown successfully');
    } catch (e) {
      debugPrint('Failed to show local notification: $e');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Local notification tapped: ${response.payload}');
    // TODO: Handle local notification tap
  }

  Future<void> _updateFCMToken(String token) async {
    try {
      // Update token in Firestore for the current user
      // This would typically be done when user logs in
      debugPrint('FCM Token updated: $token');
    } catch (e) {
      debugPrint('Failed to update FCM token: $e');
    }
  }

  Future<void> _storeNotificationInFirestore(NotificationModel notification) async {
    try {
      await _firestore.collection('notifications').add({
        'id': notification.id,
        'title': notification.title,
        'body': notification.body,
        'data': notification.data,
        'timestamp': Timestamp.fromDate(notification.timestamp),
        'isRead': notification.isRead,
        'type': notification.type.toString(),
        'userId': 'current_user_id', // TODO: Get from auth provider
      });
    } catch (e) {
      debugPrint('Failed to store notification in Firestore: $e');
    }
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    // TODO: Implement navigation logic based on notification data
    debugPrint('Navigation data: $data');
  }

  NotificationType _getNotificationType(Map<String, dynamic> data) {
    final type = data['type']?.toString().toLowerCase();
    switch (type) {
      case 'announcement':
        return NotificationType.announcement;
      case 'survey':
        return NotificationType.survey;
      case 'advertisement':
        return NotificationType.advertisement;
      case 'promotional':
        return NotificationType.promotional;
      case 'security':
        return NotificationType.security;
      default:
        return NotificationType.general;
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Failed to subscribe to topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Failed to unsubscribe from topic: $e');
    }
  }

  Future<void> sendNotification({
    required String title,
    required String body,
    required List<String> userIds,
    Map<String, dynamic>? data,
    NotificationType type = NotificationType.general,
  }) async {
    try {
      // This would typically be done through a Cloud Function
      // For now, we'll just add it to the local notifications
      final notification = NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        data: data ?? {},
        timestamp: DateTime.now(),
        isRead: false,
        type: type,
      );

      _notifications.insert(0, notification);
      notifyListeners();

      // Store in Firestore for persistence
      await _storeNotificationInFirestore(notification);
      
      debugPrint('Notification sent successfully: $title');
    } catch (e) {
      debugPrint('Failed to send notification: $e');
    }
  }

  Future<void> loadNotificationsFromFirestore() async {
    try {
      // TODO: Load notifications from Firestore for the current user
      debugPrint('Loading notifications from Firestore...');
    } catch (e) {
      debugPrint('Failed to load notifications from Firestore: $e');
    }
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
      
      // Update in Firestore
      _updateNotificationInFirestore(notificationId, {'isRead': true});
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
    
    // Update all in Firestore
    _updateAllNotificationsInFirestore();
  }

  Future<void> _updateNotificationInFirestore(String notificationId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('notifications')
          .where('id', isEqualTo: notificationId)
          .get()
          .then((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          snapshot.docs.first.reference.update(updates);
        }
      });
    } catch (e) {
      debugPrint('Failed to update notification in Firestore: $e');
    }
  }

  Future<void> _updateAllNotificationsInFirestore() async {
    try {
      // TODO: Update all notifications for current user
      debugPrint('Updating all notifications in Firestore...');
    } catch (e) {
      debugPrint('Failed to update notifications in Firestore: $e');
    }
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Test notification method
  Future<void> sendTestNotification() async {
    await sendNotification(
      title: 'Test Notification',
      body: 'This is a test notification to verify the system is working!',
      userIds: ['test_user'],
      type: NotificationType.general,
    );
  }
}

enum NotificationType {
  general,
  announcement,
  survey,
  advertisement,
  promotional,
  security,
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final bool isRead;
  final NotificationType type;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.timestamp,
    this.isRead = false,
    this.type = NotificationType.general,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    DateTime? timestamp,
    bool? isRead,
    NotificationType? type,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }
}
