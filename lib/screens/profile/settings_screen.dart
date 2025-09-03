import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:oscar_supermarkets/utils/theme.dart';
import 'package:oscar_supermarkets/screens/profile/notification_settings_screen.dart';
import 'package:oscar_supermarkets/screens/profile/privacy_settings_screen.dart';
import 'package:oscar_supermarkets/screens/profile/change_password_screen.dart';
import 'package:oscar_supermarkets/screens/profile/subscription_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Account Settings'),
            const SizedBox(height: 16),
            _buildSettingsCard(
              context,
              [
                _buildSettingsTile(
                  context,
                  'Profile Information',
                  'Manage your personal details',
                  Icons.person_outline,
                  AppTheme.primaryColor,
                  () => Navigator.of(context).pop(), // Go back to profile
                ),
                _buildSettingsTile(
                  context,
                  'Subscription Management',
                  'View and manage your subscription',
                  Icons.star_outline,
                  AppTheme.accentColor,
                  () => _navigateToSubscription(context),
                ),
                _buildSettingsTile(
                  context,
                  'Change Password',
                  'Update your account password',
                  Icons.lock_outline,
                  AppTheme.infoColor,
                  () => _navigateToChangePassword(context),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Preferences'),
            const SizedBox(height: 16),
            _buildSettingsCard(
              context,
              [
                _buildSettingsTile(
                  context,
                  'Notification Settings',
                  'Customize your notification preferences',
                  Icons.notifications_outlined,
                  AppTheme.warningColor,
                  () => _navigateToNotificationSettings(context),
                ),
                _buildSettingsTile(
                  context,
                  'Privacy & Security',
                  'Manage your privacy settings',
                  Icons.security_outlined,
                  AppTheme.errorColor,
                  () => _navigateToPrivacySettings(context),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('App Settings'),
            const SizedBox(height: 16),
            _buildSettingsCard(
              context,
              [
                _buildSettingsTile(
                  context,
                  'Language',
                  'English (US)',
                  Icons.language_outlined,
                  AppTheme.secondaryColor,
                  () => _showLanguageDialog(context),
                ),
                _buildSettingsTile(
                  context,
                  'Data Usage',
                  'Manage app data and cache',
                  Icons.data_usage_outlined,
                  AppTheme.infoColor,
                  () => _showDataUsageDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('About'),
            const SizedBox(height: 16),
            _buildSettingsCard(
              context,
              [
                _buildSettingsTile(
                  context,
                  'App Version',
                  '1.0.0',
                  Icons.info_outline,
                  AppTheme.textSecondary,
                  null,
                ),
                _buildSettingsTile(
                  context,
                  'Terms of Service',
                  'Read our terms and conditions',
                  Icons.description_outlined,
                  AppTheme.textSecondary,
                  () => _showTermsDialog(context),
                ),
                _buildSettingsTile(
                  context,
                  'Privacy Policy',
                  'Read our privacy policy',
                  Icons.privacy_tip_outlined,
                  AppTheme.textSecondary,
                  () => _showPrivacyPolicyDialog(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimary,
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, List<Widget> children) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: AppTheme.textSecondary,
        ),
      ),
      trailing: onTap != null
          ? const Icon(Icons.arrow_forward_ios, size: 16)
          : null,
      onTap: onTap,
    );
  }

  // Navigation methods
  void _navigateToSubscription(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SubscriptionScreen(),
      ),
    );
  }

  void _navigateToChangePassword(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ChangePasswordScreen(),
      ),
    );
  }

  void _navigateToNotificationSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotificationSettingsScreen(),
      ),
    );
  }

  void _navigateToPrivacySettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PrivacySettingsScreen(),
      ),
    );
  }

  // Dialog methods
  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Select Language',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption(context, 'English (US)', true),
              _buildLanguageOption(context, 'Spanish', false),
              _buildLanguageOption(context, 'French', false),
              _buildLanguageOption(context, 'German', false),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageOption(BuildContext context, String language, bool isSelected) {
    return ListTile(
      title: Text(
        language,
        style: GoogleFonts.poppins(),
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: AppTheme.primaryColor)
          : null,
      onTap: () {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Language changed to $language',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );
      },
    );
  }



  void _showDataUsageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Data Usage',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'App Cache: 45.2 MB',
                style: GoogleFonts.poppins(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'User Data: 12.8 MB',
                style: GoogleFonts.poppins(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Text(
                'Total: 58.0 MB',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Clear Cache',
                style: GoogleFonts.poppins(
                  color: AppTheme.errorColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: GoogleFonts.poppins(),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Terms of Service',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Text(
                'By using this application, you agree to our terms of service. '
                'This includes accepting our privacy policy, user guidelines, '
                'and community standards. Please read these terms carefully '
                'before using the app.',
                style: GoogleFonts.poppins(fontSize: 14),
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'I Understand',
                style: GoogleFonts.poppins(),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Privacy Policy',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Text(
                'We respect your privacy and are committed to protecting your '
                'personal information. This privacy policy explains how we '
                'collect, use, and safeguard your data when you use our '
                'application.',
                style: GoogleFonts.poppins(fontSize: 14),
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'I Understand',
                style: GoogleFonts.poppins(),
              ),
            ),
          ],
        );
      },
    );
  }
}

