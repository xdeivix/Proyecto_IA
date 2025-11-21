// lib/screens/my_reservations_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/reservation_service.dart';
import '../models/reservation.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  final ReservationService _reservationService = ReservationService();
  late Future<List<Reservation>> _reservationsFuture;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  void _loadReservations() {
    setState(() {
      // El servicio trae todas las reservas del usuario, ordenadas por fecha de inicio descendente.
      _reservationsFuture = _reservationService.getMyReservations();
    });
  }

  // Función de utilidad para colorear el estado de la reserva
  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green.shade700;
      case 'active':
        return Colors.blue.shade700;
      case 'completed':
        return Colors.grey.shade600;
      case 'cancelled':
        return Colors.red.shade700;
      default:
        return Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Reservas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReservations,
          ),
        ],
      ),
      body: FutureBuilder<List<Reservation>>(
        future: _reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar las reservas: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aún no tienes reservas.'));
          }

          final reservations = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];

              // Formato de hora y fecha
              final String startTime = DateFormat('dd MMM, HH:mm').format(res.startTime);
              final String endTime = DateFormat('HH:mm').format(res.endTime);
              final String totalTime = '$startTime - $endTime';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                      res.status == 'active' ? Icons.directions_car : Icons.event_available,
                      color: _getStatusColor(res.status)
                  ),
                  title: Text(
                    'Espacio ${res.branchSpaceId}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(totalTime),
                      Text(
                        'Costo: \$${res.totalCost.toStringAsFixed(2)}',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      if (res.status == 'active' && res.checkInTime != null)
                        Text('Check-in: ${DateFormat('HH:mm').format(res.checkInTime!)}', style: TextStyle(color: Colors.blue.shade700, fontStyle: FontStyle.italic)),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(res.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      res.status.toUpperCase(),
                      style: TextStyle(
                        color: _getStatusColor(res.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  onTap: () {

                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}