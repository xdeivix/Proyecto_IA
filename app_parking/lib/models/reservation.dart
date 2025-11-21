import 'package:cloud_firestore/cloud_firestore.dart';

class Reservation {
  final String id;
  final String userId;
  final String branchId;
  final String branchSpaceId; // ID del documento
  final String vehicleId;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final double totalCost;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;

  Reservation({
    required this.id,
    required this.userId,
    required this.branchId,
    required this.branchSpaceId,
    required this.vehicleId,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalCost,
    this.checkInTime,
    this.checkOutTime,
  });

  factory Reservation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    Timestamp? checkInTimestamp = data?['check_in_time'] as Timestamp?;
    Timestamp? checkOutTimestamp = data?['check_out_time'] as Timestamp?;

    String spaceId = data?['branch_space_id'] ?? data?['space_id'] ?? '';
    String branchRefId = data?['branch_id'] ?? '';

    return Reservation(
      id: doc.id,
      userId: data?['user_id'] ?? '',
      branchId: branchRefId,
      branchSpaceId: spaceId,
      vehicleId: data?['vehicle_id'] ?? '',
      startTime: (data?['start_time'] as Timestamp).toDate(),
      endTime: (data?['end_time'] as Timestamp).toDate(),
      status: data?['status'] ?? 'pending',
      totalCost: (data?['total_cost'] as num?)?.toDouble() ?? 0.0,
      checkInTime: checkInTimestamp?.toDate(),
      checkOutTime: checkOutTimestamp?.toDate(),
    );
  }

  // Metodo para guardar en Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'user_id': userId,
      'branch_id': branchId,
      'branch_space_id': branchSpaceId,
      'vehicle_id': vehicleId,
      'start_time': Timestamp.fromDate(startTime),
      'end_time': Timestamp.fromDate(endTime),
      'status': status,
      'total_cost': totalCost,
      'check_in_time': checkInTime != null ? Timestamp.fromDate(checkInTime!) : null,
      'check_out_time': checkOutTime != null ? Timestamp.fromDate(checkOutTime!) : null,
    };
  }
}