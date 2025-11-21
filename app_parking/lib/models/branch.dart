import 'package:cloud_firestore/cloud_firestore.dart';

class Branch {
  final String id;
  final String name;
  final String address;
  final int totalSpaces;

  Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.totalSpaces,
  });

  factory Branch.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return Branch(
      id: doc.id,
      name: data?['name'] ?? 'Sede Desconocida',
      address: data?['address'] ?? 'Sin Dirección',
      totalSpaces: data?['total_spaces'] ?? 0,
    );
  }
}