import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/reservation_service.dart';
import '../models/reservation.dart';

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  final AuthService _authService = AuthService();
  final ReservationService _reservationService = ReservationService();

  late Future<List<Reservation>> _myReservationsFuture;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  void _loadReservations() {
    setState(() {
      _myReservationsFuture = _reservationService.getMyReservations();
    });
  }

  void _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
      case 'active':
        return Colors.green.shade700;
      case 'pending':
        return Colors.orange.shade700;
      case 'completed':
        return Colors.blueGrey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(DateTime time) {
    return DateFormat('dd/MM HH:mm').format(time);
  }

  // Widget para mostrar las reservas
  Widget _buildReservationList(List<Reservation> reservations) {
    final activeReservations = reservations.where((r) => r.status == 'active' || r.status == 'confirmed' || r.status == 'pending').toList();
    final historyReservations = reservations.where((r) => r.status == 'completed' || r.status == 'cancelled').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activeReservations.isNotEmpty) ...[
          const Text('Reservas Activas / Próximas:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          ...activeReservations.map((res) => _buildReservationCard(res, canManage: true)).toList(),
          const SizedBox(height: 20),
        ],

        const Text('Historial de Reservas:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Divider(),
        if (historyReservations.isEmpty && activeReservations.isEmpty)
          const Center(child: Text('Aún no tienes reservas registradas.')),

        ...historyReservations.map((res) => _buildReservationCard(res, canManage: false)).toList(),
      ],
    );
  }

  Widget _buildReservationCard(Reservation res, {required bool canManage}) {

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(Icons.time_to_leave, color: _getStatusColor(res.status)),
        title: Text(
            'Espacio Reservado: ${res.branchSpaceId}',
            style: const TextStyle(fontWeight: FontWeight.bold)
        ),
        subtitle: Text(
          'Inicio: ${_formatTime(res.startTime)}\n'
              'Fin: ${_formatTime(res.endTime)}\n'
              'Costo Total: \$${res.totalCost.toStringAsFixed(2)}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              res.status.toUpperCase(),
              style: TextStyle(color: _getStatusColor(res.status), fontWeight: FontWeight.bold),
            ),
            if (canManage)
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Cancelar reserva ${res.id} (Pendiente)')),
                  );
                },
                child: const Text('Cancelar', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }


  // Implementación de UI Principal
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Parqueadero'),
        actions: [
          IconButton(
            icon: const Icon(Icons.directions_car),
            onPressed: () {
              // Navegar a la gestión de vehículos del usuario
              Navigator.of(context).pushNamed('/my_vehicles');
            },
            tooltip: 'Mis Vehículos',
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
            // Sección de Bienvenida
            Text(
              '¡Bienvenido!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),

            // Tarjeta para ver historial
            Card(
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.history, color: Colors.blueGrey),
                title: const Text('Ver Mis Reservas y Historial'),
                subtitle: const Text('Revisa el estado de tus reservas activas.'),
                trailing: const Icon(Icons.arrow_forward_ios),
                // Aquí usamos la pantalla de Mis Reservas que ya implementamos
                onTap: () => Navigator.of(context).pushNamed('/my_reservations'),
              ),
            ),
            const SizedBox(height: 30),

            // Sección para Iniciar Nueva Reserva
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/reserve_space');
                },
                icon: const Icon(Icons.calendar_month),
                label: const Text('Reservar Espacio Ahora'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Mostramos un resumen de las reservas activas
            const Text('Resumen de Reservas:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),

            // Listado de Reservas Activas/Próximas
            FutureBuilder<List<Reservation>>(
              future: _myReservationsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error al cargar tus reservas: ${snapshot.error}'));
                }
                final reservations = snapshot.data ?? [];
                final activeReservations = reservations.where((r) => r.status == 'active' || r.status == 'confirmed' || r.status == 'pending').toList();

                if (activeReservations.isEmpty) {
                  return const Center(child: Text('No hay reservas activas o próximas.')
                  );
                }

                return Column(
                  children: activeReservations.map((res) => _buildReservationCard(res, canManage: true)).toList(),
                );
              },
            ),

          ],
        ),
      ),
    );
  }
}