import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/inventory_service.dart';
import '../services/vehicle_service.dart';
import '../models/branch.dart';
import '../models/parking_type.dart';
import '../models/vehicle.dart';
import '../models/availability_result.dart';

class ReserveSpaceScreen extends StatefulWidget {
  const ReserveSpaceScreen({super.key});

  @override
  State<ReserveSpaceScreen> createState() => _ReserveSpaceScreenState();
}

class _ReserveSpaceScreenState extends State<ReserveSpaceScreen> {
  final InventoryService _inventoryService = InventoryService();
  final VehicleService _vehicleService = VehicleService();
  final _formKey = GlobalKey<FormState>();

  // Criterios de filtro
  Branch? _selectedBranch;
  ParkingType? _selectedType;
  Vehicle? _selectedVehicle;
  DateTime _selectedStartTime = DateTime.now().add(const Duration(minutes: 5));
  int _selectedDurationHours = 1;

  // Datos de soporte
  late Future<List<Branch>> _branchesFuture;
  late Future<List<ParkingType>> _typesFuture;
  late Future<List<Vehicle>> _vehiclesFuture;

  // Lista de opciones de duración
  final List<int> _durationOptions = List.generate(12, (index) => index + 1);

  @override
  void initState() {
    super.initState();
    _branchesFuture = _inventoryService.getBranches();
    _typesFuture = _inventoryService.getParkingTypes();
    _vehiclesFuture = _vehicleService.getMyVehicles();
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final initialDate = _selectedStartTime;
    final firstDate = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 30)),
    );

    if (pickedDate != null) {
      if (!mounted) return;
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initialDate),
      );

      if (pickedTime != null) {
        final newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        // Aseguramos que la hora de inicio no sea en el pasado.
        if (newDateTime.isBefore(DateTime.now().subtract(const Duration(minutes: 1)))) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('La hora de inicio debe ser futura.')),
          );
          return;
        }

        setState(() {
          _selectedStartTime = newDateTime;
        });
      }
    }
  }

  void _searchAvailability() {
    if (_formKey.currentState!.validate() &&
        _selectedBranch != null &&
        _selectedType != null &&
        _selectedVehicle != null)
    {

      final endTime = _selectedStartTime.add(Duration(hours: _selectedDurationHours));

      // Crear el objeto de los resultados
      final searchData = AvailabilityResult(
        branch: _selectedBranch!,
        type: _selectedType!,
        vehicle: _selectedVehicle!,
        startTime: _selectedStartTime,
        endTime: endTime,
        duration: Duration(hours: _selectedDurationHours),
      );

      // Navegar a la pantalla de disponibilidad
      Navigator.of(context).pushNamed(
        '/check_availability',
        arguments: searchData,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, complete todos los filtros.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reservar Espacio')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          // El FutureBuilder es el único hijo del Form
          child: FutureBuilder(
            future: Future.wait([_branchesFuture, _typesFuture, _vehiclesFuture]),
            builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error al cargar datos: ${snapshot.error}'));
              }

              final branches = snapshot.data![0] as List<Branch>;
              final types = snapshot.data![1] as List<ParkingType>;
              final vehicles = snapshot.data![2] as List<Vehicle>;

              // Verificación de datos mínimos
              if (vehicles.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'No tienes vehículos registrados.',
                        style: TextStyle(fontSize: 18, color: Colors.redAccent),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pushNamed('/my_vehicles'),
                        child: const Text('Añadir Vehículo Ahora'),
                      )
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Seleccione Criterios de Reserva', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Divider(),

                  // Selector de Vehículo
                  DropdownButtonFormField<Vehicle>(
                    decoration: const InputDecoration(labelText: 'Mi Vehículo'),
                    value: _selectedVehicle,
                    items: vehicles.map((v) => DropdownMenuItem(value: v, child: Text('${v.licensePlate} (${v.model})'))).toList(),
                    onChanged: (v) => setState(() => _selectedVehicle = v),
                    validator: (v) => v == null ? 'Seleccione un vehículo' : null,
                  ),
                  const SizedBox(height: 15),

                  // Selector de Sede
                  DropdownButtonFormField<Branch>(
                    decoration: const InputDecoration(labelText: 'Sede de Parqueadero'),
                    value: _selectedBranch,
                    items: branches.map((b) => DropdownMenuItem(value: b, child: Text(b.name))).toList(),
                    onChanged: (b) => setState(() => _selectedBranch = b),
                    validator: (b) => b == null ? 'Seleccione una sede' : null,
                  ),
                  const SizedBox(height: 15),

                  // Selector de Tipo de Parqueadero
                  DropdownButtonFormField<ParkingType>(
                    decoration: const InputDecoration(labelText: 'Tipo de Espacio'),
                    value: _selectedType,
                    items: types.map((t) => DropdownMenuItem(value: t, child: Text('${t.name} (\$${t.hourlyRate.toStringAsFixed(0)}/h)'))).toList(),
                    onChanged: (t) => setState(() => _selectedType = t),
                    validator: (t) => t == null ? 'Seleccione un tipo' : null,
                  ),
                  const SizedBox(height: 15),

                  // Selector de Hora de Inicio
                  ListTile(
                    title: const Text('Hora de Inicio:'),
                    subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(_selectedStartTime)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _selectStartTime(context),
                  ),

                  // Selector de Duración
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(labelText: 'Duración (Horas)'),
                    value: _selectedDurationHours,
                    items: _durationOptions.map((h) => DropdownMenuItem(value: h, child: Text('$h hora${h > 1 ? 's' : ''}'))).toList(),
                    onChanged: (h) => setState(() => _selectedDurationHours = h!),
                    validator: (h) => h == null || h <= 0 ? 'Seleccione una duración' : null,
                  ),
                  const SizedBox(height: 15),

                  // Hora de Fin Calculada (informativo)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                        'Hora de Fin Estimada: ${DateFormat('dd/MM/yyyy HH:mm').format(_selectedStartTime.add(Duration(hours: _selectedDurationHours)))}',
                        style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.grey)
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Botón de Búsqueda
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _searchAvailability,
                      icon: const Icon(Icons.search),
                      label: const Text('Buscar Disponibilidad'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}