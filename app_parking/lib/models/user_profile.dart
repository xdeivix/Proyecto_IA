enum UserRole { customer, operator, admin, unknown }

class UserProfile {
  final String uid; // ID de Firebase
  final String email;
  final String firstName;
  final UserRole role;

  UserProfile({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.role,
  });

  // Metodo para convertir un String a UserRole
  static UserRole stringToRole(String roleString) {
    switch (roleString.toLowerCase()) {
      case 'customer':
        return UserRole.customer;
      case 'operator':
        return UserRole.operator;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.unknown;
    }
  }

  // Constructor para leer datos desde Firestore
  factory UserProfile.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserProfile(
      uid: uid,
      email: data['email'] ?? '',
      firstName: data['firstName'] ?? '',
      role: stringToRole(data['role'] ?? 'unknown'),
    );
  }
}