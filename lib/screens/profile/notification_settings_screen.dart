import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:oscar_supermarkets/utils/theme.dart';
import 'package:oscar_supermarkets/providers/notification_provider.dart';
import 'package:provider/provider.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _smsNotifications = false;
  bool _announcementNotifications = true;
  bool _surveyNotifications = true;
  bool _advertisementNotifications = false;
  bool _promotionalNotifications = false;
  bool _securityNotifications = true;
  TimeOfDay _quietStartTime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEndTime = const TimeOfDay(hour: 8, minute: 0);
  bool _quietHoursEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  void _loadCurrentSettings() {
    final notificationProvider = context.read<NotificationProvider>();
    _pushNotifications = notificationProvider.permissionGranted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notification Settings',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryColor,
                AppTheme.accentColor,
              ],
            ),
          ),
        ),
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_active,
                        color: AppTheme.primaryColor,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Stay Informed',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notificationProvider.permissionGranted
                                  ? 'Notifications are enabled'
                                  : 'Enable notifications to stay updated',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Test Notification Button
                if (notificationProvider.permissionGranted) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _sendTestNotification(notificationProvider),
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Send Test Notification'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _viewAllNotifications(context),
                      icon: const Icon(Icons.list),
                      label: Text('View All Notifications (${notificationProvider.notifications.length})'),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppTheme.primaryColor, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                
                // General Notification Settings
                Text(
                  'General Notifications',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 16),
                
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          'Push Notifications',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          notificationProvider.permissionGranted
                              ? 'Notifications are enabled on your device'
                              : 'Enable to receive notifications on your device',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _pushNotifications,
                        onChanged: (value) {
                          setState(() {
                            _pushNotifications = value;
                          });
                          if (value) {
                            _requestNotificationPermission(notificationProvider);
                          }
                        },
                        secondary: Icon(
                          Icons.notifications,
                          color: _pushNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          'Email Notifications',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Receive notifications via email',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _emailNotifications,
                        onChanged: (value) {
                          setState(() {
                            _emailNotifications = value;
                          });
                        },
                        secondary: Icon(
                          Icons.email,
                          color: _emailNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          'SMS Notifications',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Receive notifications via SMS',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _smsNotifications,
                        onChanged: (value) {
                          setState(() {
                            _smsNotifications = value;
                          });
                        },
                        secondary: Icon(
                          Icons.sms,
                          color: _smsNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Content-Specific Notifications
                Text(
                  'Content Notifications',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 16),
                
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          'Announcements',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Important updates and announcements',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _announcementNotifications,
                        onChanged: (value) {
                          setState(() {
                            _announcementNotifications = value;
                          });
                          _updateTopicSubscription('announcements', value, notificationProvider);
                        },
                        secondary: Icon(
                          Icons.announcement,
                          color: _announcementNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          'Surveys',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'New surveys and voting opportunities',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _surveyNotifications,
                        onChanged: (value) {
                          setState(() {
                            _surveyNotifications = value;
                          });
                          _updateTopicSubscription('surveys', value, notificationProvider);
                        },
                        secondary: Icon(
                          Icons.poll,
                          color: _surveyNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          'Advertisements',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'New deals and promotions',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _advertisementNotifications,
                        onChanged: (value) {
                          setState(() {
                            _advertisementNotifications = value;
                          });
                          _updateTopicSubscription('advertisements', value, notificationProvider);
                        },
                        secondary: Icon(
                          Icons.ads_click,
                          color: _advertisementNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          'Promotional',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Special offers and discounts',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _promotionalNotifications,
                        onChanged: (value) {
                          setState(() {
                            _promotionalNotifications = value;
                          });
                          _updateTopicSubscription('promotional', value, notificationProvider);
                        },
                        secondary: Icon(
                          Icons.local_offer,
                          color: _promotionalNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(
                          'Security',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Account security and login alerts',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _securityNotifications,
                        onChanged: (value) {
                          setState(() {
                            _securityNotifications = value;
                          });
                          _updateTopicSubscription('security', value, notificationProvider);
                        },
                        secondary: Icon(
                          Icons.security,
                          color: _securityNotifications ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Quiet Hours
                Text(
                  'Quiet Hours',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 16),
                
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          'Enable Quiet Hours',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Mute notifications during specified hours',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                        value: _quietHoursEnabled,
                        onChanged: (value) {
                          setState(() {
                            _quietHoursEnabled = value;
                          });
                        },
                        secondary: Icon(
                          Icons.bedtime,
                          color: _quietHoursEnabled ? AppTheme.primaryColor : Colors.grey,
                        ),
                      ),
                      if (_quietHoursEnabled) ...[
                        const Divider(height: 1),
                        ListTile(
                          title: Text(
                            'Start Time',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            _quietStartTime.format(context),
                            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.primaryColor),
                          ),
                          trailing: const Icon(Icons.access_time),
                          onTap: () => _selectTime(context, true),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: Text(
                            'End Time',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            _quietEndTime.format(context),
                            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.primaryColor),
                          ),
                          trailing: const Icon(Icons.access_time),
                          onTap: () => _selectTime(context, false),
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _saveSettings(notificationProvider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Save Settings',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _quietStartTime : _quietEndTime,
    );
    
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _quietStartTime = picked;
        } else {
          _quietEndTime = picked;
        }
      });
    }
  }

  Future<void> _requestNotificationPermission(NotificationProvider notificationProvider) async {
    try {
      await notificationProvider.initialize();
      if (notificationProvider.permissionGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notification permission granted!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notification permission denied. Please enable in settings.'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to request permission: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _updateTopicSubscription(String topic, bool subscribe, NotificationProvider notificationProvider) {
    if (subscribe) {
      notificationProvider.subscribeToTopic(topic);
    } else {
      notificationProvider.unsubscribeFromTopic(topic);
    }
  }

  Future<void> _sendTestNotification(NotificationProvider notificationProvider) async {
    try {
      await notificationProvider.sendTestNotification();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Test notification sent! Check your device.'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send test notification: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _saveSettings(NotificationProvider notificationProvider) {
    // Save settings logic here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notification settings saved successfully!'),
        backgroundColor: AppTheme.successColor,
      ),
    );
    
    // Navigate back
    Navigator.of(context).pop();
  }

  void _viewAllNotifications(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const NotificationsListScreen(),
      ),
    );
  }
}

class NotificationsListScreen extends StatelessWidget {
  const NotificationsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'All Notifications',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryColor,
                AppTheme.accentColor,
              ],
            ),
          ),
        ),
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          if (notificationProvider.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 80,
                    color: AppTheme.textTertiary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Notifications will appear here when you receive them',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppTheme.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notificationProvider.notifications.length,
            itemBuilder: (context, index) {
              final notification = notificationProvider.notifications[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: notification.isRead 
                        ? AppTheme.textTertiary.withOpacity(0.3)
                        : AppTheme.primaryColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getNotificationColor(notification.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getNotificationIcon(notification.type),
                      color: _getNotificationColor(notification.type),
                      size: 20,
                    ),
                  ),
                  title: Text(
                    notification.title,
                    style: GoogleFonts.poppins(
                      fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w600,
                      color: notification.isRead ? AppTheme.textSecondary : AppTheme.textPrimary,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.body,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatTimestamp(notification.timestamp),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppTheme.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  trailing: notification.isRead
                      ? null
                      : Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                  onTap: () {
                    if (!notification.isRead) {
                      notificationProvider.markAsRead(notification.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.announcement:
        return AppTheme.primaryColor;
      case NotificationType.survey:
        return AppTheme.accentColor;
      case NotificationType.advertisement:
        return AppTheme.warningColor;
      case NotificationType.promotional:
        return AppTheme.successColor;
      case NotificationType.security:
        return AppTheme.errorColor;
      default:
        return AppTheme.infoColor;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.announcement:
        return Icons.announcement;
      case NotificationType.survey:
        return Icons.poll;
      case NotificationType.advertisement:
        return Icons.ads_click;
      case NotificationType.promotional:
        return Icons.local_offer;
      case NotificationType.security:
        return Icons.security;
      default:
        return Icons.notifications;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
