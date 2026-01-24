import 'package:cloud_firestore/cloud_firestore.dart';

class OutPassModel {
  final String id;
  final String uid;
  final String status; // 'pending', 'hostel_verified', 'out', 'returned'
  final String destination;
  final String purpose;
  final Timestamp? expectedReturnTime;
  final Map<String, dynamic> logs;
  // Structure:
  // {
  //   'hostelOut': {'time': Timestamp, 'guardId': '...'},
  //   'mainGateOut': {'time': Timestamp, 'guardId': '...'},
  //   'mainGateIn': {'time': Timestamp, 'guardId': '...'},
  //   'hostelIn': {'time': Timestamp, 'guardId': '...'}
  // }
  final Timestamp createdAt;
  final List<Map<String, String>>
  gadgets; // [{'name': 'Laptop', 'serial': '123'}, ...]

  OutPassModel({
    required this.id,
    required this.uid,
    required this.status,
    this.destination = '',
    this.purpose = '',
    this.expectedReturnTime,
    required this.logs,
    required this.createdAt,
    this.gadgets = const [],
  });

  factory OutPassModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OutPassModel(
      id: doc.id,
      uid: data['uid'] ?? '',
      status: data['status'] ?? 'pending',
      destination: data['destination'] ?? '',
      purpose: data['purpose'] ?? '',
      expectedReturnTime: data['expectedReturnTime'],
      logs: data['logs'] ?? {},
      createdAt: data['createdAt'] ?? Timestamp.now(),
      gadgets: List<Map<String, String>>.from(
        (data['gadgets'] ?? []).map((x) => Map<String, String>.from(x)),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'status': status,
      'destination': destination,
      'purpose': purpose,
      'expectedReturnTime': expectedReturnTime,
      'logs': logs,
      'createdAt': createdAt,
      'gadgets': gadgets,
    };
  }
}
