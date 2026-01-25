import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _db = DatabaseService();

  // Get current user stream
  Stream<User?> get user => _auth.authStateChanges();

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;
  User? get currentUser => _auth.currentUser;

  // Sign in with Email & Password
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Register Student
  Future<User?> registerStudent(
    String email,
    String password,
    UserModel userDetails,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user != null) {
        // Create user doc in Firestore
        // Note: The userDetails object passed in might not have the correct UID yet if we generated it before,
        // so we correct it here.
        UserModel newUser = UserModel(
          uid: user.uid,
          name: userDetails.name,
          rollNo: userDetails.rollNo,
          laptopDetails: userDetails.laptopDetails,
          photoUrl: userDetails.photoUrl,
          role: userDetails.role,
          mobileNumber: userDetails.mobileNumber,
          hostelName: userDetails.hostelName,
          roomNo: userDetails.roomNo,
        );

        await _db.createUser(newUser);
        return user;
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
