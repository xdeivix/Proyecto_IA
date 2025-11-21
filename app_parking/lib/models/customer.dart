import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  final String id; // UID de Firebase
  final String documentType;
  final String documentNumber;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;

  Customer({
    required this.id, required this.documentType, required this.documentNumber,
    required this.firstName, required this.lastName, required this.phone, required this.email,
  });

  // Metodo para crear el objeto desde Firestore
  factory Customer.fromFirestore(Map<String, dynamic> data, String id) {
    return Customer(
      id: id,
      documentType: data['document_type'] ?? '',
      documentNumber: data['document_number'] ?? '',
      firstName: data['first_name'] ?? '',
      lastName: data['last_name'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
    );
  }

  // Metodo para guardar el objeto en Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'document_type': documentType,
      'document_number': documentNumber,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'email': email,
      'created_at': FieldValue.serverTimestamp(), // Usa Firestore para el timestamp
    };
  }
}