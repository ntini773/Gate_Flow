import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket_model.dart';

class TicketService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create outpass ticket
  Future<String> createOutpassTicket({
    required String studentId,
    required String studentName,
    required String rollNo,
    required String destination,
    required int numberOfDays,
    required String roomNo,
    String? laptopSerialNo,
    String? laptopModel,
  }) async {
    final ticketId = _firestore.collection('tickets').doc().id;
    
    final ticket = Ticket(
      id: ticketId,
      studentId: studentId,
      studentName: studentName,
      rollNo: rollNo,
      type: TicketType.outpass,
      status: TicketStatus.approved, // Auto-approve
      createdAt: DateTime.now(),
      approvedAt: DateTime.now(), // Auto-approve
      destination: destination,
      numberOfDays: numberOfDays,
      roomNo: roomNo,
      laptopSerialNo: laptopSerialNo,
      laptopModel: laptopModel,
    );

    await _firestore.collection('tickets').doc(ticketId).set(ticket.toMap());
    return ticketId;
  }

  // Create visitor ticket
  Future<String> createVisitorTicket({
    required String studentId,
    required String studentName,
    required String rollNo,
    required String visitorName,
    required String visitorRelation,
    required DateTime visitorEntryDate,
  }) async {
    final ticketId = _firestore.collection('tickets').doc().id;
    
    final ticket = Ticket(
      id: ticketId,
      studentId: studentId,
      studentName: studentName,
      rollNo: rollNo,
      type: TicketType.visitor,
      status: TicketStatus.approved, // Auto-approve
      createdAt: DateTime.now(),
      approvedAt: DateTime.now(), // Auto-approve
      visitorName: visitorName,
      visitorRelation: visitorRelation,
      visitorEntryDate: visitorEntryDate,
    );

    await _firestore.collection('tickets').doc(ticketId).set(ticket.toMap());
    return ticketId;
  }

  // Get tickets by student
  Stream<List<Ticket>> getStudentTickets(String studentId) {
    return _firestore
        .collection('tickets')
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Ticket.fromMap(doc.data())).toList());
  }

  // Get current active tickets
  Stream<List<Ticket>> getCurrentTickets(String studentId) {
    return _firestore
        .collection('tickets')
        .where('studentId', isEqualTo: studentId)
        .where('status', whereIn: [
          TicketStatus.approved.toString(),
          TicketStatus.checkedOut.toString()
        ])
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Ticket.fromMap(doc.data())).toList());
  }

  // Get ticket history
  Stream<List<Ticket>> getTicketHistory(String studentId) {
    return _firestore
        .collection('tickets')
        .where('studentId', isEqualTo: studentId)
        .where('status', isEqualTo: TicketStatus.checkedIn.toString())
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Ticket.fromMap(doc.data())).toList());
  }

  // Get ticket by ID
  Future<Ticket?> getTicketById(String ticketId) async {
    final doc = await _firestore.collection('tickets').doc(ticketId).get();
    if (doc.exists) {
      return Ticket.fromMap(doc.data()!);
    }
    return null;
  }

  // Update ticket status (for guards)
  Future<void> updateTicketStatus(String ticketId, TicketStatus status) async {
    final updates = <String, dynamic>{
      'status': status.toString(),
    };

    if (status == TicketStatus.approved) {
      updates['approvedAt'] = DateTime.now();
    } else if (status == TicketStatus.checkedOut) {
      updates['checkOutTime'] = DateTime.now();
    } else if (status == TicketStatus.checkedIn) {
      updates['checkInTime'] = DateTime.now();
    }

    await _firestore.collection('tickets').doc(ticketId).update(updates);
  }

  // Delete ticket
  Future<void> deleteTicket(String ticketId) async {
    await _firestore.collection('tickets').doc(ticketId).delete();
  }
}