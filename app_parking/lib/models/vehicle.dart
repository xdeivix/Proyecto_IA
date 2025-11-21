import 'package:cloud_firestore/cloud_firestore.dart';

class Vehicle {
  final String id;
  final String licensePlate;
  final String userId;
  final String model;

  Vehicle({
    required this.id,
    required this.licensePlate,
    required this.userId,
    required this.model,
  });

  factory Vehicle.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return Vehicle(
      id: doc.id,
      licensePlate: data?['license_plate'] ?? 'S/N',
      userId: data?['user_id'] ?? '',
      model: data?['model'] ?? 'Vehículo Desconocido',
    );
  }
}