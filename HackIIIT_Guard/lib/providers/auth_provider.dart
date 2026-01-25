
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
  UserModel? get userModel => _userModel;
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthStatus.initial;

  AppAuthProvider() {
    print("GuardAuthProvider: Initializing...");
    _initialize();
  }

  void _initialize() {
    // Listen to auth changes
    _authSubscription = _authService.user.listen(
      (User? user) async {
        print("GuardAuthProvider: Auth Stream Event: ${user?.uid ?? 'null'}");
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
        print("GuardAuthProvider: Stream Error: $error");
        _status = AuthStatus.unauthenticated;
        _errorMessage = "Authentication error: $error";
        notifyListeners();
      },
    );
  }

  Future<void> _fetchUserProfile(String uid) async {
    print("GuardAuthProvider: Fetching profile for $uid");
    try {
      // Add a timeout to prevent infinite loading
      final userDoc = await _dbService.getUser(uid).timeout(Duration(seconds: 10));
      
      if (userDoc != null) {
        print("GuardAuthProvider: Profile found: ${userDoc.role}");
        _userModel = userDoc;
        _status = AuthStatus.authenticated;
      } else {
        print("GuardAuthProvider: Profile NOT found in Firestore");
        _userModel = null;
        _status = AuthStatus.unknown; 
        _errorMessage = "User profile not found.";
      }
    } on TimeoutException {
       print("GuardAuthProvider: Profile fetch timed out");
      _status = AuthStatus.unauthenticated; 
      _errorMessage = "Connection timed out. Please check your internet.";
    } catch (e) {
      print("GuardAuthProvider: Error fetching profile: $e");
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

  Future<void> reloadUser() async {
    if (_firebaseUser != null) {
      await _fetchUserProfile(_firebaseUser!.uid);
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
