import 'package:cloud_firestore/cloud_firestore.dart';

enum TicketType { outpass, visitor }
enum TicketStatus { pending, approved, rejected, checkedOut, checkedIn }

class Ticket {
  final String id;
  final String studentId;
  final String studentName;
  final String rollNo;
  final TicketType type;
  final TicketStatus status;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final DateTime? checkOutTime;
  final DateTime? checkInTime;
  
  // Outpass specific fields
  final String? destination;
  final int? numberOfDays;
  final String? roomNo;
  final String? laptopSerialNo;
  final String? laptopModel;
  
  // Visitor specific fields
  final String? visitorName;
  final String? visitorRelation;
  final DateTime? visitorEntryDate;
  
  Ticket({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.rollNo,
    required this.type,
    required this.status,
    required this.createdAt,
    this.approvedAt,
    this.checkOutTime,
    this.checkInTime,
    this.destination,
    this.numberOfDays,
    this.roomNo,
    this.laptopSerialNo,
    this.laptopModel,
    this.visitorName,
    this.visitorRelation,
    this.visitorEntryDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'rollNo': rollNo,
      'type': type.toString(),
      'status': status.toString(),
      'createdAt': createdAt,
      'approvedAt': approvedAt,
      'checkOutTime': checkOutTime,
      'checkInTime': checkInTime,
      'destination': destination,
      'numberOfDays': numberOfDays,
      'roomNo': roomNo,
      'laptopSerialNo': laptopSerialNo,
      'laptopModel': laptopModel,
      'visitorName': visitorName,
      'visitorRelation': visitorRelation,
      'visitorEntryDate': visitorEntryDate,
    };
  }

  factory Ticket.fromMap(Map<String, dynamic> map) {
    return Ticket(
      id: map['id'],
      studentId: map['studentId'],
      studentName: map['studentName'],
      rollNo: map['rollNo'],
      type: TicketType.values.firstWhere(
        (e) => e.toString() == map['type'],
      ),
      status: TicketStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      approvedAt: map['approvedAt'] != null
          ? (map['approvedAt'] as Timestamp).toDate()
          : null,
      checkOutTime: map['checkOutTime'] != null
          ? (map['checkOutTime'] as Timestamp).toDate()
          : null,
      checkInTime: map['checkInTime'] != null
          ? (map['checkInTime'] as Timestamp).toDate()
          : null,
      destination: map['destination'],
      numberOfDays: map['numberOfDays'],
      roomNo: map['roomNo'],
      laptopSerialNo: map['laptopSerialNo'],
      laptopModel: map['laptopModel'],
      visitorName: map['visitorName'],
      visitorRelation: map['visitorRelation'],
      visitorEntryDate: map['visitorEntryDate'] != null
          ? (map['visitorEntryDate'] as Timestamp).toDate()
          : null,
    );
  }
}