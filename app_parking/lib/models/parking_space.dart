import 'package:cloud_firestore/cloud_firestore.dart';

class ParkingSpace {
  final String id;
  final String name;
  final String branchId;
  final String typeId;
  final bool isAvailable;

  ParkingSpace({
    required this.id,
    required this.name,
    required this.branchId,
    required this.typeId,
    required this.isAvailable,
  });

  factory ParkingSpace.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return ParkingSpace(
      id: doc.id,
      name: data?['name'] ?? 'S/N',
      branchId: data?['branch_id'] ?? '',
      typeId: data?['type_id'] ?? '',
      isAvailable: data?['is_available'] ?? true,
    );
  }
}