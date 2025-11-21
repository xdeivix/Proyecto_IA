import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/branch.dart';
import '../models/parking_type.dart';
import '../models/parking_space.dart';

class InventoryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Metodos de listado generico (ADMIN)

  // Obtener todas las sedes
  Future<List<Branch>> getBranches() async {
    final snapshot = await _db.collection('branches').get();
    return snapshot.docs.map((doc) => Branch.fromFirestore(doc)).toList();
  }

  // Obtener todos los tipos de parqueadero
  Future<List<ParkingType>> getParkingTypes() async {
    final snapshot = await _db.collection('parking_types').get();
    return snapshot.docs.map((doc) => ParkingType.fromFirestore(doc)).toList();
  }

  // Obtener todos los espacios de parqueadero
  Future<List<ParkingSpace>> getAllParkingSpaces() async {
    final snapshot = await _db.collection('parking_spaces').get();
    return snapshot.docs.map((doc) => ParkingSpace.fromFirestore(doc)).toList();
  }

  // Gestion de sedes (ADMIN)

  // Crea o actualiza una sede
  Future<void> saveBranch({
    String? id,
    required String name,
    required String address,
  }) async {
    final data = {
      'name': name,
      'address': address,
      'total_spaces': 0,
    };

    if (id == null) {
      await _db.collection('branches').add(data);
    } else {
      await _db.collection('branches').doc(id).update({
        'name': name,
        'address': address,
      });
    }
  }

  // Gestion de tipos de parqueadero (ADMIN)

  // Crea o actualiza un tipo de parqueadero
  Future<void> saveParkingType({
    String? id,
    required String name,
    required String description,
    required double hourlyRate,
  }) async {
    final data = {
      'name': name,
      'description': description,
      'hourly_rate': hourlyRate,
    };

    if (id == null) {
      await _db.collection('parking_types').add(data);
    } else {
      await _db.collection('parking_types').doc(id).update(data);
    }
  }

  // Gestion de espacios (ADMIN)

  // Obtener espacios por ID de Sede
  Future<List<ParkingSpace>> getParkingSpacesByBranchId(String? branchId) async {
    if (branchId == null) {
      return [];
    }
    final snapshot = await _db.collection('parking_spaces')
        .where('branch_id', isEqualTo: branchId)
        .get();

    return snapshot.docs.map((doc) => ParkingSpace.fromFirestore(doc)).toList();
  }

  // Crea o actualiza un espacio
  Future<void> saveParkingSpace({
    String? id,
    required String name,
    required String branchId,
    required String typeId,
    required bool isAvailable,
  }) async {
    return _db.runTransaction((transaction) async {
      final branchRef = _db.collection('branches').doc(branchId);

      // Crear/Actualizar el espacio
      final data = {
        'name': name,
        'branch_id': branchId,
        'type_id': typeId,
        'is_available': isAvailable,
      };

      if (id == null) {
        final newSpaceRef = _db.collection('parking_spaces').doc();
        transaction.set(newSpaceRef, data);

        transaction.update(branchRef, {'total_spaces': FieldValue.increment(1)});
      } else {
        transaction.update(_db.collection('parking_spaces').doc(id), data);
      }
    });
  }

  // Cambiar el estado de disponibilidad (ocupado/libre)
  Future<void> updateSpaceAvailability(String spaceId, bool isAvailable) async {
    await _db.collection('parking_spaces').doc(spaceId).update({
      'is_available': isAvailable,
    });
  }


  // Metodo clave para reserva (CLIENTE)

  // Obtener todos los espacios disponibles.
  Future<List<ParkingSpace>> getAvailableSpaces({
    required String branchId,
    required String typeId,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final spacesSnapshot = await _db.collection('parking_spaces')
        .where('branch_id', isEqualTo: branchId)
        .where('type_id', isEqualTo: typeId)
        .where('is_available', isEqualTo: true)
        .get();

    final potentialSpaces = spacesSnapshot.docs.map((doc) => ParkingSpace.fromFirestore(doc)).toList();

    if (potentialSpaces.isEmpty) return [];

    // Filtrar espacios que NO tengan reservas
    final spaceIds = potentialSpaces.map((s) => s.id).toList();

    // Buscar reservas confirmadas o activas.
    final overlappingReservations = await _db.collection('reservations')
        .where('branch_space_id', whereIn: spaceIds)
        .where('status', whereIn: ['confirmed', 'active'])
        .where('end_time', isGreaterThan: startTime)
        .get();

    // IDs de los espacios que están OCUPADOS en el tiempo solicitado
    final occupiedSpaceIds = overlappingReservations.docs.where((doc) {
      final existingStartTime = (doc.data()['start_time'] as Timestamp).toDate();
      final existingEndTime = (doc.data()['end_time'] as Timestamp).toDate();

      return startTime.isBefore(existingEndTime) && endTime.isAfter(existingStartTime);
    }).map((doc) => doc.data()['branch_space_id'] as String).toSet();

    // Devolver solo los espacios que no están en la lista de ocupados
    return potentialSpaces.where((space) => !occupiedSpaceIds.contains(space.id)).toList();
  }
}