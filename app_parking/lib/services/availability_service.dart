import 'package:cloud_firestore/cloud_firestore.dart';

class BranchSpace {
  final String id;
  final String name;
  BranchSpace({required this.id, required this.name});
}

class AvailabilityService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Búsqueda de Espacios Disponibles
  Future<List<BranchSpace>> findAvailableSpaces({
    required String branchId,
    required String parkingTypeId,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    // Obtener todos los espacios que cumplen con los filtros de sede y tipo
    final spacesSnapshot = await _db.collection('branch_spaces')
        .where('branch_id', isEqualTo: branchId)
        .where('branch_parking_type_id', isEqualTo: parkingTypeId)
        .get();

    final allFilteredSpaceIds = spacesSnapshot.docs.map((doc) => doc.id).toList();

    if (allFilteredSpaceIds.isEmpty) {
      return [];
    }

    // Usamos el principio de la superposición de intervalos
    final interferingReservations = await _db.collection('reservations')
        .where('branch_space_id', whereIn: allFilteredSpaceIds)
        .where('status', isNotEqualTo: 'cancelled')
        .where('start_time', isLessThan: Timestamp.fromDate(endTime))
        .where('end_time', isGreaterThan: Timestamp.fromDate(startTime))
        .get();

    // Obtener la lista de IDs de espacios ocupados
    final occupiedSpaceIds = interferingReservations.docs
        .map((doc) => doc.data()['branch_space_id'] as String)
        .toSet();

    // Calcular los espacios disponibles
    final availableSpaces = spacesSnapshot.docs
        .where((doc) => !occupiedSpaceIds.contains(doc.id))
        .map((doc) => BranchSpace(
        id: doc.id,
        name: doc.data()['name'] ?? 'Espacio sin nombre'
    ))
        .toList();

    return availableSpaces;
  }
}