
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/reservation_service.dart';

class PaymentConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> reservationData;

  const PaymentConfirmationScreen({super.key, required this.reservationData});

  @override
  State<PaymentConfirmationScreen> createState() => _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState extends State<PaymentConfirmationScreen> {
  final ReservationService _reservationService = ReservationService();

  // Datos extraídos para la UI
  late DateTime _startTime;
  late DateTime _endTime;
  late double _hourlyRate;
  late int _durationHours;
  late double _totalCost;

  // Parámetros de simulación de pago
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startTime = widget.reservationData['start_time'] as DateTime;
    _endTime = widget.reservationData['end_time'] as DateTime;

    _durationHours = _endTime.difference(_startTime).inHours.ceil();

    // Lógica para obtener la TARIFA POR HORA

    _hourlyRate = 5.0;

    _totalCost = _hourlyRate * _durationHours;
  }

  // Lógica de simulación de pago y creación de reserva
  void _processPaymentAndReserve() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Procesamiento de pago
    await Future.delayed(const Duration(seconds: 2));

    try {
      // Crear la reserva en Firestore
      await _reservationService.createReservation(
        spaceId: widget.reservationData['space_id'] as String,
        vehicleId: widget.reservationData['vehicle_id'] as String,
        startTime: _startTime,
        endTime: _endTime,
        totalCost: _totalCost,
      );

      if (!mounted) return;

      // Notificación y Navegación
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Reserva confirmada y pago exitoso!')),
      );

      // Limpiar el stack de navegación y llevar al cliente al dashboard
      Navigator.of(context).popUntil(ModalRoute.withName('/client_dashboard'));

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error al procesar la reserva: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar Pago')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Resumen de la Reserva',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const Divider(),

            // Detalles de la Reserva
            _buildDetailRow('Sede:', widget.reservationData['branch_id'] ?? 'N/A'), // Aquí debería ir el nombre de la sede
            _buildDetailRow('Espacio:', widget.reservationData['space_id'] ?? 'N/A'),
            _buildDetailRow('Vehículo:', widget.reservationData['vehicle_id'] ?? 'N/A'), // Aquí debería ir la placa
            _buildDetailRow('Hora Inicio:', DateFormat('dd/MM HH:mm').format(_startTime)),
            _buildDetailRow('Hora Fin:', DateFormat('dd/MM HH:mm').format(_endTime)),

            const SizedBox(height: 20),

            // Detalles de Costo
            const Text(
              'Detalles de Cobro',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            _buildDetailRow('Tarifa por Hora:', '\$${_hourlyRate.toStringAsFixed(2)}'),
            _buildDetailRow('Duración Estimada:', '$_durationHours horas'),

            const Divider(thickness: 2, height: 25),

            _buildDetailRow('COSTO TOTAL:', '\$${_totalCost.toStringAsFixed(2)}', isTotal: true),

            const SizedBox(height: 40),

            // Botón de Pago
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _processPaymentAndReserve,
              icon: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.payment),
              label: Text(_isLoading ? 'Procesando Pago...' : 'Pagar y Confirmar Reserva'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 10),
            TextButton(
              onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancelar y Volver'),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para mostrar detalles
  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 16,
              color: isTotal ? Colors.redAccent : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}