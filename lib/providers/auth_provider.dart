import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:oscar_supermarkets/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null && _isInitialized;
  bool get isAdmin => _currentUser?.userType == UserType.admin;
  bool get isAdvertiser => _currentUser?.userType == UserType.advertiser;

  AuthProvider() {
    _initAuth();
  }

  void _initAuth() {
    _auth.authStateChanges().listen((User? user) async {
      print('Auth state changed: ${user?.uid}');
      if (user != null) {
        await _fetchUserData(user.uid);
      } else {
        _currentUser = null;
        _isInitialized = true;
        notifyListeners();
      }
    });
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      print('Fetching user data for UID: $uid');
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = uid;
        _currentUser = UserModel.fromMap(data);
        _isInitialized = true;
        print('User data fetched successfully: ${_currentUser?.name}');
        print('User authenticated: $isAuthenticated');
        notifyListeners();
      } else {
        print('User document does not exist in Firestore');
        _currentUser = null;
        _isInitialized = true;
        _error = 'User profile not found. Please contact support.';
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching user data: $e');
      _error = 'Failed to fetch user data: $e';
      _currentUser = null;
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Method to manually refresh authentication state
  Future<void> refreshAuthState() async {
    try {
      print('Refreshing auth state...');
      final currentUser = _auth.currentUser;
      print('Firebase current user: ${currentUser?.uid}');
      
      if (currentUser != null) {
        await _fetchUserData(currentUser.uid);
      } else {
        _currentUser = null;
        _isInitialized = true;
        print('No Firebase user, clearing auth state');
        notifyListeners();
      }
    } catch (e) {
      print('Error refreshing auth state: $e');
      _error = 'Failed to refresh authentication: $e';
      notifyListeners();
    }
  }

  // Method to check if user is actually authenticated in Firebase
  bool get isFirebaseAuthenticated => _auth.currentUser != null;

  // Method to manually sync authentication state
  Future<void> syncAuthState() async {
    print('Syncing authentication state...');
    try {
      final currentUser = _auth.currentUser;
      print('Firebase current user: ${currentUser?.uid}');
      
      if (currentUser != null) {
        // Check if we already have user data
        if (_currentUser?.id == currentUser.uid && _isInitialized) {
          print('User data already loaded and up to date');
          return;
        }
        
        // Fetch fresh user data
        await _fetchUserData(currentUser.uid);
      } else {
        // No Firebase user, clear local state
        _currentUser = null;
        _isInitialized = true;
        _error = null;
        print('No Firebase user, cleared local state');
      }
      
      notifyListeners();
      print('Auth state sync completed:');
      debugAuthState();
    } catch (e) {
      print('Error syncing auth state: $e');
      _error = 'Failed to sync authentication state: $e';
      notifyListeners();
    }
  }

  // Method to get current auth state for debugging
  void debugAuthState() {
    print('=== AUTH STATE DEBUG ===');
    print('_currentUser: ${_currentUser?.name} (${_currentUser?.id})');
    print('_isInitialized: $_isInitialized');
    print('isAuthenticated: $isAuthenticated');
    print('isFirebaseAuthenticated: $isFirebaseAuthenticated');
    print('_isLoading: $_isLoading');
    print('_error: $_error');
    print('Firebase user: ${_auth.currentUser?.uid}');
    print('=======================');
  }

  // Method to force refresh and notify all listeners
  Future<void> forceRefresh() async {
    print('Force refreshing authentication state...');
    
    try {
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        print('Firebase user exists, fetching data...');
        await _fetchUserData(currentUser.uid);
      } else {
        print('No Firebase user, clearing state...');
        _currentUser = null;
        _isInitialized = true;
      }
      
      // Force notify all listeners
      notifyListeners();
      print('Force refresh completed. Current state:');
      debugAuthState();
    } catch (e) {
      print('Error in force refresh: $e');
      _error = 'Force refresh failed: $e';
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      _isInitialized = false; // Reset initialization state
      notifyListeners();

      print('Attempting to sign in with email: $email');
      
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Sign in successful for user: ${userCredential.user?.uid}');

      if (userCredential.user != null) {
        // Wait for user data to be fetched
        await _fetchUserData(userCredential.user!.uid);
        
        // Double check that user data was loaded
        if (_currentUser != null && _isInitialized) {
          print('Sign in completed successfully. User: ${_currentUser?.name}, Authenticated: $isAuthenticated');
          return true;
        } else {
          print('Sign in failed: User data not properly loaded');
          _error = 'Failed to load user data';
          return false;
        }
      }
      return false;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      print('Error details: ${e.toString()}');
      _error = _getAuthErrorMessage(e.code);
      return false;
    } catch (e) {
      print('Unexpected Error: $e');
      _error = 'An unexpected error occurred: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      _isLoading = true;
      _error = null;
      _isInitialized = false; // Reset initialization state
      notifyListeners();

      print('Attempting Google Sign-In...');
      
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        print('Google Sign-In cancelled by user');
        _isInitialized = true; // Ensure initialization is complete
        return false;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        print('Google Sign-In successful for user: ${userCredential.user?.uid}');
        
        // Check if user already exists in Firestore
        final existingUser = await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();
        
        if (!existingUser.exists) {
          // Create new user in Firestore
          final user = UserModel(
            id: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            name: userCredential.user!.displayName ?? 'Google User',
            userType: UserType.user, // Default to regular user
            phoneNumber: userCredential.user!.phoneNumber,
            createdAt: DateTime.now(),
          );

          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set(user.toMap());
          
          print('New Google user created in Firestore');
        }
        
        await _fetchUserData(userCredential.user!.uid);
        
        // Verify that user data was loaded successfully
        if (_currentUser != null && _isInitialized) {
          print('Google Sign-In completed successfully. User: ${_currentUser?.name}, Authenticated: $isAuthenticated');
          return true;
        } else {
          print('Google Sign-In failed: User data not properly loaded');
          _error = 'Failed to load user data after Google Sign-In';
          return false;
        }
      }
      return false;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error (Google): ${e.code} - ${e.message}');
      _error = _getAuthErrorMessage(e.code);
      _isInitialized = true; // Ensure initialization is complete even on error
      return false;
    } catch (e) {
      print('Unexpected Error (Google): $e');
      _error = 'Google Sign-In failed: $e';
      _isInitialized = true; // Ensure initialization is complete even on error
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required UserType userType,
    String? phoneNumber,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Check if admin already exists for admin registration
      if (userType == UserType.admin) {
        final adminQuery = await _firestore
            .collection('users')
            .where('userType', isEqualTo: 'admin')
            .get();
        
        if (adminQuery.docs.isNotEmpty) {
          _error = 'Admin account already exists';
          return false;
        }
      }

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final user = UserModel(
          id: userCredential.user!.uid,
          email: email,
          name: name,
          userType: userType,
          phoneNumber: phoneNumber,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(user.toMap());

        _currentUser = user;
        notifyListeners();
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      _error = _getAuthErrorMessage(e.code);
      return false;
    } catch (e) {
      print('Unexpected Error: $e');
      _error = 'An unexpected error occurred: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut(); // Sign out from Google as well
      _currentUser = null;
      _isInitialized = true; // Ensure initialization is complete after logout
      _error = null; // Clear any errors
      notifyListeners();
    } catch (e) {
      _error = 'Failed to sign out: $e';
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phoneNumber,
    String? profileImageUrl,
  }) async {
    if (_currentUser == null) return;

    try {
      _isLoading = true;
      notifyListeners();

      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phoneNumber != null) updates['phoneNumber'] = phoneNumber;
      if (profileImageUrl != null) updates['profileImageUrl'] = profileImageUrl;
      updates['updatedAt'] = Timestamp.now();

      await _firestore
          .collection('users')
          .doc(_currentUser!.id)
          .update(updates);

      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        phoneNumber: phoneNumber ?? _currentUser!.phoneNumber,
        profileImageUrl: profileImageUrl ?? _currentUser!.profileImageUrl,
      );

      notifyListeners();
    } catch (e) {
      _error = 'Failed to update profile: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleSubscription() async {
    if (_currentUser == null) return;

    try {
      final newSubscriptionStatus = !_currentUser!.isSubscribed;
      
      await _firestore
          .collection('users')
          .doc(_currentUser!.id)
          .update({'isSubscribed': newSubscriptionStatus});

      _currentUser = _currentUser!.copyWith(
        isSubscribed: newSubscriptionStatus,
      );

      notifyListeners();
    } catch (e) {
      _error = 'Failed to update subscription: $e';
      notifyListeners();
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Method to reset authentication state (useful for debugging)
  void resetAuthState() {
    _currentUser = null;
    _isInitialized = false;
    _error = null;
    _isLoading = false;
    notifyListeners();
    print('Auth state reset');
  }
}
