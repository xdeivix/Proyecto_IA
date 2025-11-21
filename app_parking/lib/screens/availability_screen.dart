import 'package:flutter/material.dart';
import 'package:app_parking/models/availability_result.dart';
import 'package:app_parking/models/parking_space.dart';
import 'package:app_parking/services/inventory_service.dart';
import 'package:app_parking/services/reservation_service.dart';

class AvailabilityScreen extends StatefulWidget {
  final AvailabilityResult searchData;

  const AvailabilityScreen({super.key, required this.searchData});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  final InventoryService _inventoryService = InventoryService();
  final ReservationService _reservationService = ReservationService();

  // Almacenar los espacios disponibles.
  late Future<List<ParkingSpace>> _availableSpacesFuture;

  @override
  void initState() {
    super.initState();
    // Al iniciar la pantalla, inmediatamente buscamos la disponibilidad.
    _availableSpacesFuture = _inventoryService.getAvailableSpaces(
      branchId: widget.searchData.branch.id,
      typeId: widget.searchData.type.id,
      startTime: widget.searchData.startTime,
      endTime: widget.searchData.endTime,
    );
  }

  // Metodo para manejar la selección de un espacio por el usuario.
  void _selectSpace(ParkingSpace selectedSpace) async {
    final newReservation = {
      'branch_id': widget.searchData.branch.id,
      'type_id': widget.searchData.type.id,
      'vehicle_id': widget.searchData.vehicle.id,
      'space_id': selectedSpace.id,
      'user_id': widget.searchData.vehicle.userId,
      'start_time': widget.searchData.startTime,
      'end_time': widget.searchData.endTime,
      'status': 'pending',
      'created_at': DateTime.now(),
    };

    await Navigator.of(context).pushNamed(
      '/payment_confirmation',
      arguments: newReservation,
    );

    Navigator.pop(context); // Cierra ReserveSpaceScreen
    Navigator.pop(context); // Cierra AvailabilityScreen
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Espacios Disponibles'),
      ),
      body: FutureBuilder<List<ParkingSpace>>(
        future: _availableSpacesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar espacios: ${snapshot.error}'));
          }

          final availableSpaces = snapshot.data ?? [];

          if (availableSpaces.isEmpty) {
            return const Center(
              child: Text(
                'No se encontraron espacios disponibles con sus criterios de búsqueda.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          // Mostrar la lista de espacios disponibles
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: availableSpaces.length,
            itemBuilder: (context, index) {
              final space = availableSpaces[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 4.0),
                child: ListTile(
                  leading: const Icon(Icons.local_parking, color: Colors.blue),
                  title: Text('Espacio: ${space.name}'),
                  subtitle: Text('ID del Espacio: ${space.id}'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => _selectSpace(space),
                ),
              );
            },
          );
        },
      ),
    );
  }
}