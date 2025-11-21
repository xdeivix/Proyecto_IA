// lib/screens/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/reservation_service.dart';
import '../services/vehicle_service.dart';
import '../models/reservation.dart';
import '../services/auth_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String title;
  const AdminDashboardScreen({super.key, required this.title});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ReservationService _reservationService = ReservationService();
  final VehicleService _vehicleService = VehicleService();
  final AuthService _authService = AuthService();
  final TextEditingController _plateController = TextEditingController();

  // Estado para la búsqueda por placa
  List<Reservation>? _searchReservations;
  bool _isSearching = false;

  late Future<List<Reservation>> _activeReservationsFuture;

  @override
  void initState() {
    super.initState();
    _loadActiveReservations();
  }

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  // Carga la lista general de reservas activas
  void _loadActiveReservations() {
    setState(() {
      _activeReservationsFuture = _reservationService.getActiveAndUpcomingReservations();
      _searchReservations = null;
      _plateController.clear();
    });
  }

  // Simulación de Escaneo
  void _scanPlate() {
    // Aquí va la lógica real para abrir la cámara/escáner.
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Simulando escaneo de placa. Ingrese manualmente.')));
  }

  // Lógica principal de búsqueda de reserva
  void _searchByLicensePlate() async {
    final plate = _plateController.text.trim().toUpperCase();
    if (plate.isEmpty) {
      _loadActiveReservations();
      return;
    }

    setState(() {
      _isSearching = true;
      _searchReservations = null;
    });

    try {
      // Obtener el user_id a partir de la placa
      final userId = await _vehicleService.getUserIdByLicensePlate(plate);

      if (userId == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Vehículo no registrado.')),
        );
        setState(() => _searchReservations = []);
        return;
      }

      // Buscar reservas activas para ese user_id
      final results = await _reservationService.getActiveReservationsByUserId(userId);

      setState(() {
        _searchReservations = results;
      });

      if (results.isEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ No hay reservas activas/confirmadas para esta placa.')),
        );
      }


    } catch (e) {
      if (!mounted) return;
      print('Error al buscar reserva por placa: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error en la búsqueda. Inténtalo de nuevo.')),
      );
      setState(() => _searchReservations = []);
    } finally {
      setState(() => _isSearching = false);
    }
  }

  // Funciones de Utilidad y Logout
  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed': return Colors.green.shade700;
      case 'active': return Colors.orange.shade800;
      case 'pending': return Colors.orange.shade700;
      default: return Colors.grey;
    }
  }

  String _formatTime(DateTime time) {
    return DateFormat('dd/MM HH:mm').format(time);
  }

  void _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  // Funciones de Gestión Operativa

  void _handleCheckIn(Reservation reservation) async {
    try {
      if (reservation.status == 'active' || reservation.status == 'completed') return;

      await _reservationService.performCheckIn(reservation.id, reservation.branchSpaceId);

      // Recargar la lista
      _plateController.text.isNotEmpty ? _searchByLicensePlate() : _loadActiveReservations();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Check-In exitoso. Espacio OCUPADO.')),
      );

    } catch (e) {
      if (!mounted) return;
      print('Error al hacer Check-In: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Error al procesar el Check-In.')),
      );
    }
  }

  void _handleCheckOut(Reservation reservation) async {
    try {
      if (reservation.status != 'active') return;

      await _reservationService.performCheckOut(reservation.id, reservation.branchSpaceId);

      _plateController.text.isNotEmpty ? _searchByLicensePlate() : _loadActiveReservations();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Check-Out exitoso. Espacio LIBRE.')),
      );

    } catch (e) {
      if (!mounted) return;
      print('Error al hacer Check-Out: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Error al procesar el Check-Out.')),
      );
    }
  }

  // Widget para construir el listado de reservas
  Widget _buildReservationList(List<Reservation> reservations) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reservations.length,
      itemBuilder: (context, index) {
        final res = reservations[index];

        Widget actionButton;
        Function() actionHandler;
        Color actionColor;

        if (res.status == 'confirmed' || res.status == 'pending') {
          actionButton = const Text('Check-In');
          actionHandler = () => _handleCheckIn(res);
          actionColor = Colors.green;
        } else if (res.status == 'active') {
          actionButton = const Text('Check-Out');
          actionHandler = () => _handleCheckOut(res);
          actionColor = Colors.red;
        } else {
          actionButton = const Text('Completada', style: TextStyle(color: Colors.grey));
          actionHandler = () {}; // No hay acción en el dashboard principal
          actionColor = Colors.grey;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Icon(Icons.timer, color: _getStatusColor(res.status)),
            title: Text('Espacio: ${res.branchSpaceId}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inicio: ${_formatTime(res.startTime)} | Fin: ${_formatTime(res.endTime)}'),
                if (res.status == 'active' && res.checkInTime != null)
                  Text('Entró: ${DateFormat('HH:mm').format(res.checkInTime!)}', style: TextStyle(color: Colors.orange.shade800)),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  res.status.toUpperCase(),
                  style: TextStyle(color: _getStatusColor(res.status), fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: actionHandler,
                  style: TextButton.styleFrom(foregroundColor: actionColor),
                  child: actionButton,
                ),
              ],
            ),
            onTap: actionHandler,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSearchActive = _searchReservations != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _plateController.text.isNotEmpty ? _searchByLicensePlate : _loadActiveReservations,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de búsqueda por placa
            const Text('Buscar Reserva por Placa (Check-in/out)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _plateController,
                    decoration: const InputDecoration(
                      labelText: 'Placa',
                      hintText: 'Ingrese Placa y presione Buscar',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 7,
                    onSubmitted: (_) => _searchByLicensePlate(),
                  ),
                ),
                const SizedBox(width: 8),
                // Botón de Escaneo
                SizedBox(
                  height: 60,
                  child: IconButton.filledTonal(
                    icon: const Icon(Icons.qr_code_scanner, size: 30),
                    onPressed: _scanPlate,
                    padding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(width: 8),
                // Botón de Búsqueda
                SizedBox(
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isSearching ? null : _searchByLicensePlate,
                    child: _isSearching
                        ? const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                        : const Text('Buscar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Título del listado de reservas
            Text(
              _plateController.text.isNotEmpty && isSearchActive
                  ? 'Resultado de Búsqueda (${_plateController.text.toUpperCase()})'
                  : 'Reservas Activas y Próximas',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Divider(),

            // Listado de Reservas
            FutureBuilder<List<Reservation>>(
              future: isSearchActive ? null : _activeReservationsFuture,
              initialData: isSearchActive ? _searchReservations : null,
              builder: (context, snapshot) {

                final List<Reservation>? data = isSearchActive ? _searchReservations : snapshot.data;

                if (snapshot.connectionState == ConnectionState.waiting && !isSearchActive) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError && !isSearchActive) {
                  return Center(child: Text('Error al cargar reservas: ${snapshot.error}'));
                }

                if (data == null || data.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        _plateController.text.isNotEmpty
                            ? 'No se encontraron reservas activas para esta placa.'
                            : 'No hay reservas activas o próximas programadas.',
                      ),
                    ),
                  );
                }

                return _buildReservationList(data);
              },
            ),
            const SizedBox(height: 30),

            const Text('Gestión de Inventario', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),

            // Botón a la pantalla de gestión de inventario
            ListTile(
              leading: const Icon(Icons.storage, color: Colors.blue),
              title: const Text('Gestión de Sedes y Tipos'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => Navigator.of(context).pushNamed('/admin_inventory'),
            ),

          ],
        ),
      ),
    );
  }
}