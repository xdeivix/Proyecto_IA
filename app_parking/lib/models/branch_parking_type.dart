import 'package:cloud_firestore/cloud_firestore.dart';

class BranchParkingType {
  final String id;
  final String name;
  final String description;

  BranchParkingType({
    required this.id,
    required this.name,
    required this.description,
  });

  factory BranchParkingType.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return BranchParkingType(
      id: doc.id,
      name: data?['name'] ?? 'Tipo Desconocido',
      description: data?['description'] ?? 'Sin descripción',
    );
  }
}