import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  unknown, // User logged in but profile not found (rare, needs handling)
}

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();

  User? _firebaseUser;
  UserModel? _userModel;
  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;
  StreamSubscription<User?>? _authSubscription;

  // Getters
  User? get firebaseUser => _firebaseUser;
  String? get currentUserId => _firebaseUser?.uid;
  UserModel? get userModel => _userModel;
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthStatus.initial;

  AppAuthProvider() {
    print("AppAuthProvider: Initializing...");
    _initialize();
  }

  void _initialize() {
    // Listen to auth changes
    _authSubscription = _authService.user.listen(
      (User? user) async {
        print("AppAuthProvider: Auth Stream Event: ${user?.uid ?? 'null'}");
        if (user == null) {
          _status = AuthStatus.unauthenticated;
          _firebaseUser = null;
          _userModel = null;
          notifyListeners();
        } else {
          _firebaseUser = user;
          await _fetchUserProfile(user.uid);
        }
      },
      onError: (error) {
        print("AppAuthProvider: Stream Error: $error");
        _status = AuthStatus.unauthenticated;
        _errorMessage = "Authentication error: $error";
        notifyListeners();
      },
    );
  }

  Future<void> _fetchUserProfile(String uid) async {
    print("AppAuthProvider: Fetching profile for $uid");
    try {
      // Add a timeout to prevent infinite loading if Firestore hangs
      final userDoc = await _dbService.getUser(uid).timeout(Duration(seconds: 10));
      
      if (userDoc != null) {
        print("AppAuthProvider: Profile found: ${userDoc.role}");
        _userModel = userDoc;
        _status = AuthStatus.authenticated;
      } else {
        print("AppAuthProvider: Profile NOT found in Firestore");
        _userModel = null;
        _status = AuthStatus.unknown; 
        _errorMessage = "User profile not found in database.";
      }
    } on TimeoutException {
      print("AppAuthProvider: Profile fetch timed out");
      _status = AuthStatus.unauthenticated; // Or show error
      _errorMessage = "Connection timed out. Please check your internet.";
    } catch (e) {
      print("AppAuthProvider: Error fetching profile: $e");
      _status = AuthStatus.unauthenticated;
      _errorMessage = "Failed to load profile: $e";
    }
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    final user = await _authService.signIn(email, password);
    if (user == null) {
      _errorMessage = "Login failed. Check credentials.";
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
