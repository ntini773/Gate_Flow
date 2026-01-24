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
    List<Map<String, String>> gadgets = const [],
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
      'gadgets': gadgets,
    });
    return docRef.id;
  }

  // Get a stream of the current user's latest pass
  Stream<List<OutPassModel>> getUserPasses(String uid) {
    return _passesRef
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => OutPassModel.fromSnapshot(doc))
                  .toList(),
        );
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
          'logs.hostelOut': {'time': timestamp, 'guardId': guardId},
        };
      }
    } else if (location == 'main_gate' && isExit) {
      // Step 2: Main Gate Out
      if (currentStatus == 'departed_hostel') {
        newStatus = 'departed_campus';
        logUpdate = {
          'logs.mainGateOut': {'time': timestamp, 'guardId': guardId},
        };
      }
    } else if (location == 'main_gate' && !isExit) {
      // Step 3: Main Gate In (Return to Campus)
      if (currentStatus == 'departed_campus') {
        newStatus = 'returned_to_campus';
        logUpdate = {
          'logs.mainGateIn': {'time': timestamp, 'guardId': guardId},
        };
      }
    } else if (location == 'hostel' && !isExit) {
      // Step 4: Hostel In (Final Return)
      if (currentStatus == 'returned_to_campus') {
        newStatus = 'returned_to_hostel';
        logUpdate = {
          'logs.hostelIn': {'time': timestamp, 'guardId': guardId},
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
      throw Exception(
        'Invalid state transition from $currentStatus at $location',
      );
    }
  }

  // --- Visitor Pass Operations ---

  CollectionReference get _visitorPassesRef => _db.collection('visitor_passes');

  // 1. Create a new Visitor Pass
  Future<String> createVisitorPass(VisitorPassModel pass) async {
    DocumentReference docRef = await _visitorPassesRef.add(pass.toMap());
    return docRef.id;
  }

  // 2. Get User's Visitor Passes
  Stream<List<VisitorPassModel>> getUserVisitorPasses(String uid) {
    return _visitorPassesRef
        .where('studentUid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => VisitorPassModel.fromSnapshot(doc))
                  .toList(),
        );
  }

  // 3. Extend Validity
  Future<void> extendVisitorPassValidity(
    String passId,
    int additionalHours,
  ) async {
    final docRef = _visitorPassesRef.doc(passId);
    final doc = await docRef.get();

    if (!doc.exists) throw Exception("Pass not found");

    final currentExpiry = (doc.get('validityExpiryTime') as Timestamp).toDate();
    final newExpiry = currentExpiry.add(Duration(hours: additionalHours));

    await docRef.update({'validityExpiryTime': Timestamp.fromDate(newExpiry)});
  }

  // 4. Cancel Visitor Pass
  Future<void> cancelVisitorPass(String passId) async {
    await _visitorPassesRef.doc(passId).update({'status': 'cancelled'});
  }
}
