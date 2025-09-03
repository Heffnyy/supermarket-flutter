import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oscar_supermarkets/providers/auth_provider.dart';
import 'package:oscar_supermarkets/screens/home/home_screen.dart';
import 'package:oscar_supermarkets/screens/announcements/announcements_screen.dart';
import 'package:oscar_supermarkets/screens/surveys/surveys_screen.dart';
import 'package:oscar_supermarkets/screens/messages/messages_screen.dart';
import 'package:oscar_supermarkets/screens/profile/profile_screen.dart';
import 'package:oscar_supermarkets/screens/admin/admin_dashboard_screen.dart';
import 'package:oscar_supermarkets/screens/advertiser/advertiser_dashboard_screen.dart';
import 'package:oscar_supermarkets/utils/theme.dart';
import 'package:oscar_supermarkets/screens/auth/login_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    // Check if user is authenticated, if not redirect to login immediately
    if (!authProvider.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
        );
      });
      // Return loading screen while redirecting
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    // Build screens dynamically based on current auth state
    final screens = _buildScreens(authProvider);
    
    // Debug auth state in navigation
    print('MainNavigation - Auth State: ${authProvider.isAuthenticated}');
    print('MainNavigation - Current User: ${authProvider.currentUser?.name}');
    
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _buildNavigationItems(authProvider),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildScreens(AuthProvider authProvider) {
    if (authProvider.isAdmin) {
      return [
        const AdminDashboardScreen(),
        const AnnouncementsScreen(),
        const SurveysScreen(),
        const MessagesScreen(),
        const ProfileScreen(),
      ];
    } else if (authProvider.isAdvertiser) {
      return [
        const AdvertiserDashboardScreen(),
        const ProfileScreen(),
      ];
    } else {
      return [
        const HomeScreen(),
        const AnnouncementsScreen(),
        const SurveysScreen(),
        const MessagesScreen(),
        const ProfileScreen(),
      ];
    }
  }

  List<Widget> _buildNavigationItems(AuthProvider authProvider) {
    if (authProvider.isAdmin) {
      return [
        _buildNavItem(Icons.dashboard, 'Dashboard', 0, _currentIndex == 0),
        _buildNavItem(Icons.announcement, 'Announcements', 1, _currentIndex == 1),
        _buildNavItem(Icons.poll, 'Surveys', 2, _currentIndex == 2),
        _buildNavItem(Icons.message, 'Messages', 3, _currentIndex == 3),
        _buildNavItem(Icons.person, 'Profile', 4, _currentIndex == 4),
      ];
    } else if (authProvider.isAdvertiser) {
      return [
        _buildNavItem(Icons.store, 'Dashboard', 0, _currentIndex == 0),
        _buildNavItem(Icons.person, 'Profile', 1, _currentIndex == 1),
      ];
    } else {
      return [
        _buildNavItem(Icons.home, 'Home', 0, _currentIndex == 0),
        _buildNavItem(Icons.announcement, 'Announcements', 1, _currentIndex == 1),
        _buildNavItem(Icons.poll, 'Surveys', 2, _currentIndex == 2),
        _buildNavItem(Icons.message, 'Messages', 3, _currentIndex == 3),
        _buildNavItem(Icons.person, 'Profile', 4, _currentIndex == 4),
      ];
    }
  }

  Widget _buildNavItem(IconData icon, String label, int index, bool isSelected) {
    return GestureDetector(
      onTap: () => _onTabChanged(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryColor : AppTheme.textTertiary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? AppTheme.primaryColor : AppTheme.textTertiary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }
}
