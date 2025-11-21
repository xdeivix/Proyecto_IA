import 'package:flutter/material.dart';

class PlateScannerScreen extends StatefulWidget {
  const PlateScannerScreen({super.key});

  @override
  State<PlateScannerScreen> createState() => _PlateScannerScreenState();
}

class _PlateScannerScreenState extends State<PlateScannerScreen> {
  bool _isScanning = false;
  String _simulatedResult = 'Placa no escaneada';

  // Lógica de simulación de escaneo
  void _startScanning() async {
    setState(() {
      _isScanning = true;
      _simulatedResult = 'Escaneando...';
    });

    // Simulamos la llamada a la cámara
    await Future.delayed(const Duration(seconds: 3));

    // Resultado simulado
    final recognizedPlate = 'GTR-123'; // Placa de ejemplo

    setState(() {
      _isScanning = false;
      _simulatedResult = 'Placa detectada: $recognizedPlate';
    });

    // Mostrar la placa en el Dashboard
    if (mounted) {
      Navigator.of(context).pop(recognizedPlate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear Placa'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Simulación de la vista de la cámara
              Container(
                width: 300,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400, width: 2),
                  color: Colors.black12,
                ),
                child: _isScanning
                    ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.green)))
                    : const Center(child: Icon(Icons.camera_alt, size: 80, color: Colors.grey)),
              ),

              const SizedBox(height: 30),

              Text(
                _simulatedResult,
                style: TextStyle(fontSize: 18, color: _isScanning ? Colors.blue : Colors.black),
              ),

              const SizedBox(height: 50),

              ElevatedButton.icon(
                onPressed: _isScanning ? null : _startScanning,
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(_isScanning ? 'Escaneando...' : 'Iniciar Escaneo'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}