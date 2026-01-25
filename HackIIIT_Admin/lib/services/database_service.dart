import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/out_pass_model.dart';
import '../models/visitor_pass_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _usersRef => _db.collection('users');
  CollectionReference get _passesRef => _db.collection('out_passes');

  // --- User Operations ---

  Future<void> createUser(UserModel user) async {
    await _usersRef.doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, uid);
    }
    return null;
  }

  Future<void> updateUser(UserModel user) async {
    // Merging updates rather than overwriting
    await _usersRef.doc(user.uid).update(user.toMap());
  }

  // --- OutPass Operations ---

  // 1. Create a new OutPass request
  Future<String> createOutPass({
    required String uid,
    required String destination,
    required String purpose,
    required Timestamp expectedReturnTime,
  }) async {
    // Check if there is already an active pass? (Optional verification)
    
    DocumentReference docRef = await _passesRef.add({
      'uid': uid,
      'status': 'pending', // Initial status
      'destination': destination,
      'purpose': purpose,
      'expectedReturnTime': expectedReturnTime,
      'logs': {},
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  // Get a stream of the current user's latest pass
  Stream<List<OutPassModel>> getUserPasses(String uid) {
    return _passesRef
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OutPassModel.fromSnapshot(doc))
            .toList());
  }

  // Get a specific pass by ID
  Future<OutPassModel?> getPass(String passId) async {
    final doc = await _passesRef.doc(passId).get();
    if (doc.exists) {
      return OutPassModel.fromSnapshot(doc);
    }
    return null;
  }


  // 2. Update Status Logic
  // This is the core workflow function
  Future<void> updatePassStatus({
    required String passId, 
    required String guardId,
    required String currentStatus,
    required String location, // 'hostel' or 'main_gate'
    required bool isExit, // true for going out, false for coming in
  }) async {
    
    String newStatus = currentStatus;
    Map<String, dynamic> logUpdate = {};
    final timestamp = Timestamp.now();
    
    // Workflow State Machine
    if (location == 'hostel' && isExit) {
      // Step 1: Hostel Out
      if (currentStatus == 'pending') {
        newStatus = 'departed_hostel';
        logUpdate = {
          'logs.hostelOut': {'time': timestamp, 'guardId': guardId}
        };
      }
    } else if (location == 'main_gate' && isExit) {
      // Step 2: Main Gate Out
      if (currentStatus == 'departed_hostel') {
        newStatus = 'departed_campus';
        logUpdate = {
          'logs.mainGateOut': {'time': timestamp, 'guardId': guardId}
        };
      }
    } else if (location == 'main_gate' && !isExit) {
      // Step 3: Main Gate In (Return to Campus)
      if (currentStatus == 'departed_campus') {
        newStatus = 'returned_to_campus'; 
        logUpdate = {
          'logs.mainGateIn': {'time': timestamp, 'guardId': guardId}
        };
      }
    } else if (location == 'hostel' && !isExit) {
      // Step 4: Hostel In (Final Return)
      if (currentStatus == 'returned_to_campus') { 
        newStatus = 'returned_to_hostel';
        logUpdate = {
          'logs.hostelIn': {'time': timestamp, 'guardId': guardId}
        };
      }
    }

    if (newStatus != currentStatus || logUpdate.isNotEmpty) {
      final updateData = {'status': newStatus};
      // Merge log updates
      // Using dot notation for nested fields is slightly tricky if the map key doesn't exist yet in Firestore
      // but 'logs.key' works if 'logs' exists. We initialized logs as {}.
      
      // Combine updates
      // Firestore allows dot notation in updates.
      Map<String, dynamic> finalUpdate = {...updateData, ...logUpdate};

      await _passesRef.doc(passId).update(finalUpdate);
    } else {
      throw Exception('Invalid state transition from $currentStatus at $location');
    }
  }

  // --- Visitor Pass Operations ---
  
  CollectionReference get _visitorPassesRef => _db.collection('visitor_passes');

  Future<VisitorPassModel?> getVisitorPass(String passId) async {
    final doc = await _visitorPassesRef.doc(passId).get();
    if (doc.exists) {
      return VisitorPassModel.fromSnapshot(doc);
    }
    return null;
  }

  Future<void> updateVisitorPassStatus({
    required String passId,
    required String guardId,
    required String currentStatus,
    required bool isEntry, // true = check-in, false = check-out
  }) async {
    String newStatus = currentStatus;
    Map<String, dynamic> logUpdate = {};
    final timestamp = Timestamp.now();

    if (isEntry && currentStatus == 'created') {
      newStatus = 'checked_in';
      logUpdate = {
        'logs.checkIn': {'time': timestamp, 'guardId': guardId}
      };
    } else if (!isEntry && currentStatus == 'checked_in') {
      newStatus = 'checked_out';
      logUpdate = {
        'logs.checkOut': {'time': timestamp, 'guardId': guardId}
      };
    }

    if (newStatus != currentStatus) {
      final updateData = {'status': newStatus};
      Map<String, dynamic> finalUpdate = {...updateData, ...logUpdate};
      await _visitorPassesRef.doc(passId).update(finalUpdate);
    } else {
       throw Exception('Invalid visitor state transition from $currentStatus');
    }
  }

  // --- Admin Operations ---

  // 1. Get All Users (Stream)
  Stream<List<UserModel>> getAllUsers() {
    return _usersRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // 2. Toggle User Status (Disable/Enable)
  Future<void> toggleUserStatus(String uid, bool isDisabled) async {
    await _usersRef.doc(uid).update({'isDisabled': isDisabled});
    await logSystemEvent('Admin toggled user $uid isDisabled to $isDisabled');
  }

  // 3. Get All Passes (Stream) - For Admin Analytics/List
  Stream<List<OutPassModel>> getAllPasses() {
    return _passesRef.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => OutPassModel.fromSnapshot(doc)).toList();
    });
  }

  // 4. Delete Pass
  Future<void> deletePass(String passId) async {
    await _passesRef.doc(passId).delete();
    await logSystemEvent('Admin deleted pass $passId');
  }

  // 5. Force Update Pass Status (Manual Override)
  Future<void> forceUpdatePassStatus({
    required String passId,
    required String newStatus,
    required String adminId,
  }) async {
    final timestamp = Timestamp.now();
    await _passesRef.doc(passId).update({
      'status': newStatus,
      'logs.adminOverride': {'time': timestamp, 'adminId': adminId, 'targetStatus': newStatus}
    });
    await logSystemEvent('Admin $adminId forced status $newStatus on pass $passId');
  }

  // --- System Logs ---
  
  CollectionReference get _logsRef => _db.collection('system_logs');

  Future<void> logSystemEvent(String description) async {
    await _logsRef.add({
      'description': description,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getSystemLogs() {
    return _logsRef.orderBy('timestamp', descending: true).limit(100).snapshots();
  }
}
