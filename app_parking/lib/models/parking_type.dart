import 'package:cloud_firestore/cloud_firestore.dart';

class ParkingType {
  final String id;
  final String name;
  final String description;
  final double hourlyRate;

  ParkingType({
    required this.id,
    required this.name,
    required this.description,
    required this.hourlyRate,
  });

  factory ParkingType.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return ParkingType(
      id: doc.id,
      name: data?['name'] ?? 'Tipo Desconocido',
      description: data?['description'] ?? '',
      hourlyRate: (data?['hourly_rate'] ?? 0.0).toDouble(),
    );
  }
}