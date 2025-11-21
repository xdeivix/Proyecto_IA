import 'package:flutter/material.dart';
import '../services/inventory_service.dart';
import '../models/branch.dart';

class AdminBranchesScreen extends StatefulWidget {
  const AdminBranchesScreen({super.key});

  @override
  State<AdminBranchesScreen> createState() => _AdminBranchesScreenState();
}

class _AdminBranchesScreenState extends State<AdminBranchesScreen> {
  final InventoryService _inventoryService = InventoryService();

  // Cargar la lista de sedes
  late Future<List<Branch>> _branchesFuture;

  @override
  void initState() {
    super.initState();
    _loadBranches();
  }

  void _loadBranches() {
    setState(() {
      _branchesFuture = _inventoryService.getBranches();
    });
  }

  // Diálogo para Añadir/Editar sede
  void _showBranchDialog({Branch? branch}) {
    final isEditing = branch != null;
    final nameController = TextEditingController(text: branch?.name);
    final addressController = TextEditingController(text: branch?.address);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Editar Sede' : 'Añadir Nueva Sede'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre de la Sede'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Dirección'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || addressController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Los campos son obligatorios.')),
                  );
                  return;
                }

                try {
                  await _inventoryService.saveBranch(
                    id: branch?.id,
                    name: nameController.text.trim(),
                    address: addressController.text.trim(),
                  );

                  Navigator.of(context).pop();
                  _loadBranches();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Sede ${isEditing ? 'actualizada' : 'añadida'} con éxito!')),
                  );

                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al guardar sede: $e')),
                  );
                }
              },
              child: Text(isEditing ? 'Guardar Cambios' : 'Añadir Sede'),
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
        title: const Text('Gestión de Sedes'),
      ),
      body: FutureBuilder<List<Branch>>(
        future: _branchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar sedes: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                  'No hay sedes registradas. Por favor, añade una.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18)
              ),
            );
          }

          final branches = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: branches.length,
            itemBuilder: (context, index) {
              final branch = branches[index];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.location_city, color: Colors.blue),
                  title: Text(
                      branch.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)
                  ),
                  subtitle: Text(
                      'Dirección: ${branch.address}\n'
                          'Espacios Totales: ${branch.totalSpaces}'
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => _showBranchDialog(branch: branch), // Editar
                  ),
                  onTap: () {
                    // Navegar a la gestión de espacios para esta sede
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ver espacios de ${branch.name}')),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBranchDialog(),
        label: const Text('Añadir Sede'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}