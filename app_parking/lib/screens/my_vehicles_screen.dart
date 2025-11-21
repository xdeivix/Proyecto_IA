import 'package:flutter/material.dart';
import '../services/vehicle_service.dart';
import '../models/vehicle.dart';

class MyVehiclesScreen extends StatefulWidget {
  const MyVehiclesScreen({super.key});

  @override
  State<MyVehiclesScreen> createState() => _MyVehiclesScreenState();
}

class _MyVehiclesScreenState extends State<MyVehiclesScreen> {
  final VehicleService _vehicleService = VehicleService();
  late Future<List<Vehicle>> _vehiclesFuture;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  void _loadVehicles() {
    setState(() {
      _vehiclesFuture = _vehicleService.getMyVehicles();
    });
  }

  // Diálogo para añadir vehículo
  void _showAddVehicleDialog() {
    final plateController = TextEditingController();
    final modelController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Añadir Nuevo Vehículo'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: plateController,
                  decoration: const InputDecoration(labelText: 'Placa (Ej: ABC123)'),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingrese la placa';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: modelController,
                  decoration: const InputDecoration(labelText: 'Modelo (Ej: Mazda 3)'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingrese el modelo';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  try {
                    await _vehicleService.addVehicle(
                      licensePlate: plateController.text.trim(),
                      model: modelController.text.trim(),
                    );

                    Navigator.of(context).pop();
                    _loadVehicles();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Vehículo añadido con éxito.')),
                    );

                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al añadir vehículo: ${e.toString().split(":").last}')),
                    );
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  // Eliminar vehículo
  void _deleteVehicle(String vehicleId, String plate) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Está seguro de que desea eliminar el vehículo con placa $plate?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Sí, Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _vehicleService.deleteVehicle(vehicleId);
        _loadVehicles();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehículo eliminado con éxito.')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar vehículo: $e')),
        );
      }
    }
  }


  // Implementación de UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Vehículos'),
      ),
      body: FutureBuilder<List<Vehicle>>(
        future: _vehiclesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar vehículos: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  'Aún no tienes vehículos registrados. ¡Añade uno para poder reservar!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            );
          }

          final vehicles = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.directions_car, color: Colors.blueAccent),
                  title: Text(
                      vehicle.licensePlate,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)
                  ),
                  subtitle: Text(
                    'Modelo: ${vehicle.model}\n'
                        'ID de Usuario: ${vehicle.userId}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    onPressed: () => _deleteVehicle(vehicle.id, vehicle.licensePlate), // Eliminar
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddVehicleDialog,
        label: const Text('Añadir Vehículo'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}