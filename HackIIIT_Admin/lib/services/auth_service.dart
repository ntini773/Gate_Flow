import 'package:firebase_core/firebase_core.dart';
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

  // Sign in with Email & Password
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      User? user = result.user;
      if (user != null) {
        // Check if user is disabled
        UserModel? userModel = await _db.getUser(user.uid);
        if (userModel != null && userModel.isDisabled) {
           await signOut();
           return null; // treat as failed login
        }
      }
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Register Student
  Future<User?> registerStudent(String email, String password, UserModel userDetails) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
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

  // Admin: Create User without logging out
  Future<String?> createAccountAsAdmin(String email, String password, UserModel userDetails) async {
    FirebaseApp? secondaryApp;
    try {
      // 1. Initialize secondary app
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      // 2. Create user in secondary app auth
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      UserCredential credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );

      // 3. Save details to Firestore (using main app instance is fine)
      if (credential.user != null) {
        UserModel newUser = UserModel(
          uid: credential.user!.uid, // Use the new user's UID
          name: userDetails.name,
          rollNo: userDetails.rollNo,
          laptopDetails: userDetails.laptopDetails,
          photoUrl: userDetails.photoUrl,
          role: userDetails.role,
          mobileNumber: userDetails.mobileNumber,
          hostelName: userDetails.hostelName,
          roomNo: userDetails.roomNo,
          isDisabled: userDetails.isDisabled,
        );
        await _db.createUser(newUser);
      }

      await secondaryApp.delete();
      return null; // Success (no error)

    } on FirebaseAuthException catch (e) {
      await secondaryApp?.delete();
      return e.message;
    } catch (e) {
      await secondaryApp?.delete();
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
