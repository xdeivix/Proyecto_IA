// lib/screens/operator_reservation_search_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/reservation_service.dart';
import '../services/vehicle_service.dart';
import '../models/reservation.dart';

class OperatorReservationSearchScreen extends StatefulWidget {
  const OperatorReservationSearchScreen({super.key});

  @override
  State<OperatorReservationSearchScreen> createState() => _OperatorReservationSearchScreenState();
}

class _OperatorReservationSearchScreenState extends State<OperatorReservationSearchScreen> {
  final TextEditingController _plateController = TextEditingController();
  final ReservationService _reservationService = ReservationService();
  final VehicleService _vehicleService = VehicleService();

  List<Reservation> _searchReservations = [];
  bool _isLoading = false;

  Future<void> _searchReservationsByPlate() async {
    final plate = _plateController.text.trim().toUpperCase();
    if (plate.isEmpty) return;

    setState(() {
      _isLoading = true;
      _searchReservations = [];
    });

    try {
      // Obtener el user_id a partir de la placa
      final userId = await _vehicleService.getUserIdByLicensePlate(plate);

      if (userId == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ No se encontró ningún vehículo con esa placa.')),
        );
        setState(() {
          _searchReservations = []; // Lista vacía
        });
        return;
      }

      // Buscar reservas activas para ese user_id
      final results = await _reservationService.getActiveReservationsByUserId(userId);

      setState(() {
        _searchReservations = results;
      });

      if (results.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ No hay reservas activas/confirmadas para este vehículo.')),
        );
      }

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al buscar: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Lógica de Check-in/Check-out

  Future<void> _handleCheckIn(Reservation reservation) async {
    try {
      await _reservationService.performCheckIn(reservation.id, reservation.branchSpaceId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Check-in realizado con éxito!')),
      );
      _searchReservationsByPlate();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al hacer Check-in: $e')),
      );
    }
  }

  Future<void> _handleCheckOut(Reservation reservation) async {
    try {
      await _reservationService.performCheckOut(reservation.id, reservation.branchSpaceId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Check-out realizado con éxito!')),
      );
      _searchReservationsByPlate();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al hacer Check-out: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Operaciones (Check-in/out)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _plateController,
                    decoration: const InputDecoration(
                      labelText: 'Buscar por Placa',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.characters,
                  ),
                ),
                const SizedBox(width: 10),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                  onPressed: _searchReservationsByPlate,
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15)),
                ),
              ],
            ),
          ),

          // Lista de Resultados
          Expanded(
            child: ListView.builder(
              itemCount: _searchReservations.length,
              itemBuilder: (context, index) {
                final res = _searchReservations[index];

                // Widget de acción basado en el estado
                Widget actionButton;
                if (res.status == 'confirmed') {
                  actionButton = ElevatedButton(
                    onPressed: () => _handleCheckIn(res),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Check-in', style: TextStyle(color: Colors.white)),
                  );
                } else if (res.status == 'active') {
                  actionButton = ElevatedButton(
                    onPressed: () => _handleCheckOut(res),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    child: const Text('Check-out', style: TextStyle(color: Colors.white)),
                  );
                } else {
                  actionButton = const Text('Completada/Cancelada', style: TextStyle(color: Colors.grey));
                }

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text('Reserva #${res.id.substring(0, 6).toUpperCase()}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Espacio: ${res.branchSpaceId} | Estado: ${res.status.toUpperCase()}'),
                        Text('Hora: ${DateFormat('dd/MM HH:mm').format(res.startTime)} - ${DateFormat('HH:mm').format(res.endTime)}'),
                        if (res.checkInTime != null)
                          Text('Entrada: ${DateFormat('HH:mm').format(res.checkInTime!)}', style: const TextStyle(color: Colors.green)),
                      ],
                    ),
                    trailing: actionButton,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}