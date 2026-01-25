import 'package:cloud_firestore/cloud_firestore.dart';

class VisitorPassModel {
  final String id;
  final String studentUid;
  final String visitorName;
  final String visitorPhone;
  final String visitPurpose;
  final Timestamp plannedEntryTime;
  final int estimatedDurationHours;
  final Timestamp validityExpiryTime;
  final String status; // 'created', 'checked_in', 'checked_out', 'expired'
  final Map<String, dynamic> logs;
  final Timestamp createdAt;
  final int visitorCount;

  VisitorPassModel({
    required this.id,
    required this.studentUid,
    required this.visitorName,
    required this.visitorPhone,
    required this.visitPurpose,
    required this.plannedEntryTime,
    required this.estimatedDurationHours,
    required this.validityExpiryTime,
    required this.status,
    required this.logs,
    required this.createdAt,
    this.visitorCount = 1,
  });

  factory VisitorPassModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VisitorPassModel(
      id: doc.id,
      studentUid: data['studentUid'] ?? '',
      visitorName: data['visitorName'] ?? '',
      visitorPhone: data['visitorPhone'] ?? '',
      visitPurpose: data['visitPurpose'] ?? '',
      plannedEntryTime: data['plannedEntryTime'] ?? Timestamp.now(),
      estimatedDurationHours: data['estimatedDurationHours'] ?? 1,
      validityExpiryTime: data['validityExpiryTime'] ?? Timestamp.now(),
      status: data['status'] ?? 'created',
      logs: data['logs'] ?? {},
      createdAt: data['createdAt'] ?? Timestamp.now(),
      visitorCount: data['visitorCount'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentUid': studentUid,
      'visitorName': visitorName,
      'visitorPhone': visitorPhone,
      'visitPurpose': visitPurpose,
      'plannedEntryTime': plannedEntryTime,
      'estimatedDurationHours': estimatedDurationHours,
      'validityExpiryTime': validityExpiryTime,
      'status': status,
      'logs': logs,
      'createdAt': createdAt,
      'visitorCount': visitorCount,
    };
  }
}
