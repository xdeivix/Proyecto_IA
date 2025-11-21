import 'package:flutter/material.dart';

class AdminInventoryScreen extends StatelessWidget {
  const AdminInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Inventario'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: <Widget>[
          _buildInventoryCard(
            context,
            title: 'Gestión de Sedes (Branches)',
            subtitle: 'Añadir, editar o eliminar ubicaciones físicas.',
            icon: Icons.location_city,
            route: '/admin_branches',
          ),
          const SizedBox(height: 15),
          _buildInventoryCard(
            context,
            title: 'Gestión de Tipos de Parqueadero',
            subtitle: 'Configurar tarifas y categorías (Estandar, Moto, etc.).',
            icon: Icons.local_parking,
            route: '/admin_parking_types',
          ),
          const SizedBox(height: 15),
          _buildInventoryCard(
            context,
            title: 'Gestión de Espacios',
            subtitle: 'Configurar los espacios individuales dentro de cada sede.',
            icon: Icons.grid_on,
            route: '/admin_spaces',
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String route,
  }) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: Icon(icon, size: 40, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.of(context).pushNamed(route);
        },
      ),
    );
  }
}