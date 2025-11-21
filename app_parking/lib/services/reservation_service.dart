// lib/services/reservation_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../models/reservation.dart';
import '../models/vehicle.dart';

class ReservationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Instancia de AuthService para obtener el UID
  final AuthService _authService = AuthService();

  // Metodos del cliente

  // Reserva en Firestore
  Future<void> createReservation({
    required String spaceId,
    required String vehicleId,
    required DateTime startTime,
    required DateTime endTime,
    required double totalCost,
  }) async {
    final userId = _authService.getCurrentUserUid();

    if (userId == null) {
      throw Exception("Usuario no autenticado. No se puede crear la reserva.");
    }

    await _db.collection('reservations').add({
      'user_id': userId,
      'branch_space_id': spaceId,
      'vehicle_id': vehicleId,
      'start_time': Timestamp.fromDate(startTime),
      'end_time': Timestamp.fromDate(endTime),
      'total_cost': totalCost,
      'status': 'confirmed',
      'created_at': FieldValue.serverTimestamp(),
      'payment_method': 'card/simulated',
    });
  }

  // Función para obtener todas las reservas del usuario logueado
  Future<List<Reservation>> getMyReservations() async {
    final userId = _authService.getCurrentUserUid();

    if (userId == null) {
      return [];
    }

    final snapshot = await _db.collection('reservations')
        .where('user_id', isEqualTo: userId)
        .orderBy('start_time', descending: true)
        .get();

    return snapshot.docs.map((doc) => Reservation.fromFirestore(doc)).toList();
  }

  // Obtener una reserva por ID
  Future<Reservation?> getReservationById(String reservationId) async {
    final doc = await _db.collection('reservations').doc(reservationId).get();
    if (doc.exists) {
      return Reservation.fromFirestore(doc);
    }
    return null;
  }

  // Metodos del operador
  Future<List<Reservation>> getActiveAndUpcomingReservations() async {
    final now = DateTime.now();
    final oneDayAgo = now.subtract(const Duration(hours: 24));

    final snapshot = await _db.collection('reservations')
        .where('status', whereIn: ['confirmed', 'active'])
        .where('start_time', isGreaterThan: Timestamp.fromDate(oneDayAgo))
        .orderBy('start_time', descending: false)
        .get();

    // Filtramos localmente la reserva
    final filteredDocs = snapshot.docs.where((doc) {
      final endTime = (doc.data()['end_time'] as Timestamp?)?.toDate();
      return endTime == null || endTime.isAfter(now);
    }).toList();

    return filteredDocs.map((doc) => Reservation.fromFirestore(doc)).toList();
  }


  // Obtiene reservas activas o confirmadas por el ID de usuario
  Future<List<Reservation>> getActiveReservationsByUserId(String userId) async {
    final now = DateTime.now();
    final oneDayAgo = now.subtract(const Duration(hours: 24));

    final snapshot = await _db.collection('reservations')
        .where('user_id', isEqualTo: userId)
        .where('status', whereIn: ['confirmed', 'active'])
        .where('start_time', isGreaterThan: Timestamp.fromDate(oneDayAgo))
        .orderBy('start_time', descending: false)
        .get();

    // Filtramos localmente
    final filteredDocs = snapshot.docs.where((doc) {
      final endTime = (doc.data()['end_time'] as Timestamp?)?.toDate();
      return endTime == null || endTime.isAfter(now);
    }).toList();

    return filteredDocs.map((doc) => Reservation.fromFirestore(doc)).toList();
  }


  // Realizar Check-in
  Future<void> performCheckIn(String reservationId, String spaceId) async {
    return _db.runTransaction((transaction) async {
      final reservationRef = _db.collection('reservations').doc(reservationId);
      final spaceRef = _db.collection('parking_spaces').doc(spaceId);

      // Actualizar el estado de la reserva a 'activo'
      transaction.update(reservationRef, {
        'status': 'active',
        'check_in_time': FieldValue.serverTimestamp(),
      });

      // Actualizar la disponibilidad del espacio a ocupado
      transaction.update(spaceRef, {
        'is_available': false,
      });
    });
  }

  // Realizar Check-out
  Future<void> performCheckOut(String reservationId, String spaceId) async {
    return _db.runTransaction((transaction) async {
      final reservationRef = _db.collection('reservations').doc(reservationId);
      final spaceRef = _db.collection('parking_spaces').doc(spaceId);

      // Actualizar el estado de la reserva a 'completado'
      transaction.update(reservationRef, {
        'status': 'completed',
        'check_out_time': FieldValue.serverTimestamp(),
      });

      // Actualizar la disponibilidad del espacio a libre
      transaction.update(spaceRef, {
        'is_available': true,
      });
    });
  }
}