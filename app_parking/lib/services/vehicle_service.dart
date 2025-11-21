import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vehicle.dart';
import '../services/auth_service.dart';

class VehicleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // Metodo para el cliente (CRUD)

  // Obtiene los vehículos asociados al usuario logueado.
  Future<List<Vehicle>> getMyVehicles() async {
    final userId = _authService.getCurrentUserUid();
    if (userId == null) {
      return [];
    }

    final snapshot = await _db.collection('vehicles')
        .where('user_id', isEqualTo: userId)
        .get();

    return snapshot.docs.map((doc) => Vehicle.fromFirestore(doc)).toList();
  }

  // Crea un nuevo vehículo para el usuario logueado.
  Future<void> addVehicle({
    required String licensePlate,
    required String model,
  }) async {
    final userId = _authService.getCurrentUserUid();
    if (userId == null) {
      throw Exception("Usuario no autenticado. No se puede añadir el vehículo.");
    }

    // Convertir la placa a mayúsculas y remover espacios para estandarización
    final standardizedPlate = licensePlate.toUpperCase().trim();

    // Validar que la placa no existe
    final existing = await _db.collection('vehicles')
        .where('license_plate', isEqualTo: standardizedPlate)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      if (existing.docs.first.data()['user_id'] != userId) {
        throw Exception("La placa ya está registrada a otro usuario.");
      }
    }

    await _db.collection('vehicles').add({
      'license_plate': standardizedPlate,
      'user_id': userId,
      'model': model,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  // Elimina un vehículo por su ID de documento.
  Future<void> deleteVehicle(String vehicleId) async {
    await _db.collection('vehicles').doc(vehicleId).delete();
  }

  // Metodo para el admin

  // Busca el ID de usuario a partir de una placa.
  Future<String?> getUserIdByLicensePlate(String licensePlate) async {
    // Convertir a mayúsculas y limpiar para una búsqueda estandar
    final standardizedPlate = licensePlate.toUpperCase().trim();

    final snapshot = await _db.collection('vehicles')
        .where('license_plate', isEqualTo: standardizedPlate)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first.data()['user_id'] as String?;
    }
    return null;
  }
}