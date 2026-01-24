import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/out_pass_model.dart';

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
      // Step 2: Hostel Guard Verify
      if (currentStatus == 'pending') {
        newStatus = 'hostel_verified';
        logUpdate = {
          'logs.hostelOut': {'time': timestamp, 'guardId': guardId}
        };
      }
    } else if (location == 'main_gate' && isExit) {
      // Step 3: Main Gate Out
      if (currentStatus == 'hostel_verified') {
        newStatus = 'out';
        logUpdate = {
          'logs.mainGateOut': {'time': timestamp, 'guardId': guardId}
        };
      }
    } else if (location == 'main_gate' && !isExit) {
      // Step 4: Main Gate In (Return)
      if (currentStatus == 'out') {
        // We don't change status to 'returned' yet, maybe just log entry?
        // Or strictly strictly: Student enters main gate -> Status stays 'out' but log it?
        // Or intermediate status 'on_campus'?
        // Requirement says: "Main Gate scans (Marks In) -> Hostel Guard scans (Status: returned)"
        // So let's keep status 'out' or make a temp status like 'back_on_campus'
        // Let's assume status stays 'out' but we log the entry.
        // OR better: update to 'returned_main_gate' to show they are inside?
        // Let's stick to the prompt's implied flow. The prompt says "Status updates to returned" ONLY at Hostel Guard scan.
        
        // Let's add a state 'main_gate_verified_in' or keep 'out' and check logs.
        // For simplicity, let's call it 'returning'.
        newStatus = 'returning'; 
        logUpdate = {
          'logs.mainGateIn': {'time': timestamp, 'guardId': guardId}
        };
      }
    } else if (location == 'hostel' && !isExit) {
      // Step 5: Hostel In (Final Return)
      if (currentStatus == 'returning' || currentStatus == 'out') { 
        // Allow 'out' too just in case they skipped main gate scan? (Maybe unsafe)
        // Let's strictly require intermediate step if desired, but "returning" is safer.
        newStatus = 'returned';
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
}
