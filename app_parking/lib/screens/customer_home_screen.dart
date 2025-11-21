import 'package:flutter/material.dart';

class CustomerHomeScreen extends StatelessWidget {
  final String title;
  const CustomerHomeScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Text(
          '¡Bienvenido Cliente! Redirección Exitosa por Rol.',
          style: TextStyle(fontSize: 18, color: Colors.green),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}