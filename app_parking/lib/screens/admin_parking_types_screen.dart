import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para Numeric Input
import 'package:intl/intl.dart';
import '../services/inventory_service.dart';
import '../models/parking_type.dart';

class AdminParkingTypesScreen extends StatefulWidget {
  const AdminParkingTypesScreen({super.key});

  @override
  State<AdminParkingTypesScreen> createState() => _AdminParkingTypesScreenState();
}

class _AdminParkingTypesScreenState extends State<AdminParkingTypesScreen> {
  final InventoryService _inventoryService = InventoryService();

  late Future<List<ParkingType>> _parkingTypesFuture;

  @override
  void initState() {
    super.initState();
    _loadParkingTypes();
  }

  void _loadParkingTypes() {
    setState(() {
      _parkingTypesFuture = _inventoryService.getParkingTypes();
    });
  }

  // Diálogo para Añadir/Editar Tipo
  void _showParkingTypeDialog({ParkingType? type}) {
    final isEditing = type != null;
    final nameController = TextEditingController(text: type?.name);
    final descriptionController = TextEditingController(text: type?.description);
    final rateController = TextEditingController(text: type?.hourlyRate.toString() ?? '0.00');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Editar Tipo' : 'Añadir Nuevo Tipo de Parqueadero'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre (Ej: Estandar)'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                TextField(
                  controller: rateController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                  decoration: const InputDecoration(
                    labelText: 'Tarifa por Hora',
                    prefixText: '\$',
                  ),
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
                final rate = double.tryParse(rateController.text.trim()) ?? 0.0;

                if (nameController.text.isEmpty || rate <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor, ingrese un nombre y una tarifa válida.')),
                  );
                  return;
                }

                try {
                  await _inventoryService.saveParkingType(
                    id: type?.id,
                    name: nameController.text.trim(),
                    description: descriptionController.text.trim(),
                    hourlyRate: rate,
                  );

                  Navigator.of(context).pop();
                  _loadParkingTypes();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Tipo ${isEditing ? 'actualizado' : 'añadido'} con éxito!')),
                  );

                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al guardar tipo: $e')),
                  );
                }
              },
              child: Text(isEditing ? 'Guardar Cambios' : 'Añadir Tipo'),
            ),
          ],
        );
      },
    );
  }

  // Implementación de UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Tipos de Parqueadero'),
      ),
      body: FutureBuilder<List<ParkingType>>(
        future: _parkingTypesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar tipos: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                  'No hay tipos de parqueadero registrados. Por favor, añada uno.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18)
              ),
            );
          }

          final parkingTypes = snapshot.data!;
          final formatCurrency = NumberFormat.currency(locale: 'es_CO', symbol: '\$');

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: parkingTypes.length,
            itemBuilder: (context, index) {
              final type = parkingTypes[index];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.money, color: Colors.green),
                  title: Text(
                      type.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)
                  ),
                  subtitle: Text(
                      'Tarifa por Hora: ${formatCurrency.format(type.hourlyRate)}\n'
                          'Descripción: ${type.description}'
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => _showParkingTypeDialog(type: type),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showParkingTypeDialog(),
        label: const Text('Añadir Tipo'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}