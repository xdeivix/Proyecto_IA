import 'package:flutter/material.dart';
import '../services/inventory_service.dart';
import '../models/parking_space.dart';
import '../models/branch.dart';
import '../models/parking_type.dart';

class AdminSpacesScreen extends StatefulWidget {
  const AdminSpacesScreen({super.key});

  @override
  State<AdminSpacesScreen> createState() => _AdminSpacesScreenState();
}

class _AdminSpacesScreenState extends State<AdminSpacesScreen> {
  final InventoryService _inventoryService = InventoryService();

  // Lista de futuros para los datos necesarios
  late Future<List<ParkingSpace>> _spacesFuture;
  late Future<List<Branch>> _branchesFuture;
  late Future<List<ParkingType>> _parkingTypesFuture;

  // Estado para filtros
  Branch? _selectedBranchFilter;

  // Mapa para almacenar tipos de parqueadero y sedes por ID para búsquedas rápidas
  Map<String, Branch> _branchesMap = {};
  Map<String, ParkingType> _parkingTypesMap = {};

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    _branchesFuture = _inventoryService.getBranches();
    _parkingTypesFuture = _inventoryService.getParkingTypes();
    _loadSpaces();

    // Rellenar mapas una vez que los futuros estén completos
    _branchesFuture.then((list) {
      _branchesMap = {for (var item in list) item.id: item};
      if (_selectedBranchFilter == null && list.isNotEmpty) {
        setState(() {
          _selectedBranchFilter = list.first;
          _loadSpaces();
        });
      }
    });

    _parkingTypesFuture.then((list) {
      _parkingTypesMap = {for (var item in list) item.id: item};
    });
  }

  void _loadSpaces() {
    setState(() {
      _spacesFuture = _inventoryService.getParkingSpacesByBranchId(_selectedBranchFilter?.id);
    });
  }

  // Diálogo para Añadir/Editar Espacio
  void _showSpaceDialog({ParkingSpace? space}) async {
    final isEditing = space != null;

    // Esperar a que los datos de soporte estén cargados antes de mostrar el diálogo
    final branches = await _branchesFuture;
    final parkingTypes = await _parkingTypesFuture;

    if (branches.isEmpty || parkingTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Necesitas registrar al menos una Sede y un Tipo de Parqueadero primero.')),
      );
      return;
    }

    // Inicialización de controladores y valores
    final nameController = TextEditingController(text: space?.name);
    Branch? selectedBranch = isEditing
        ? branches.firstWhere((b) => b.id == space!.branchId, orElse: () => branches.first)
        : _selectedBranchFilter ?? branches.first;

    ParkingType? selectedType = isEditing
        ? parkingTypes.firstWhere((t) => t.id == space!.typeId, orElse: () => parkingTypes.first)
        : parkingTypes.first;

    // Estado local para el diálogo
    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Editar Espacio' : 'Añadir Nuevo Espacio'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nombre del Espacio (Ej: A1, B12)'),
                    ),

                    const SizedBox(height: 15),
                    const Text('Sede:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButton<Branch>(
                      isExpanded: true,
                      value: selectedBranch,
                      items: branches.map((Branch branch) {
                        return DropdownMenuItem<Branch>(
                          value: branch,
                          child: Text(branch.name),
                        );
                      }).toList(),
                      onChanged: isEditing
                          ? null
                          : (Branch? newValue) {
                        setDialogState(() {
                          selectedBranch = newValue;
                        });
                      },
                      hint: const Text('Seleccionar Sede'),
                    ),

                    const SizedBox(height: 15),
                    const Text('Tipo de Parqueadero:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButton<ParkingType>(
                      isExpanded: true,
                      value: selectedType,
                      items: parkingTypes.map((ParkingType type) {
                        return DropdownMenuItem<ParkingType>(
                          value: type,
                          child: Text(type.name),
                        );
                      }).toList(),
                      onChanged: (ParkingType? newValue) {
                        setDialogState(() {
                          selectedType = newValue;
                        });
                      },
                      hint: const Text('Seleccionar Tipo'),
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
                    if (nameController.text.isEmpty || selectedBranch == null || selectedType == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Todos los campos son obligatorios.')),
                      );
                      return;
                    }

                    try {
                      await _inventoryService.saveParkingSpace(
                        id: space?.id,
                        name: nameController.text.trim(),
                        branchId: selectedBranch!.id,
                        typeId: selectedType!.id,
                        isAvailable: space?.isAvailable ?? true,
                      );

                      Navigator.of(context).pop();
                      _loadSpaces();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Espacio ${isEditing ? 'actualizado' : 'añadido'} con éxito!')),
                      );

                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error al guardar espacio: $e')),
                      );
                    }
                  },
                  child: Text(isEditing ? 'Guardar Cambios' : 'Añadir Espacio'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Implementación de UI
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([_branchesFuture, _parkingTypesFuture]),
      builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text('Gestión de Espacios')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Gestión de Espacios')),
            body: Center(child: Text('Error al cargar datos: ${snapshot.error}')),
          );
        }

        // Datos de soporte cargados
        final branches = snapshot.data![0] as List<Branch>;

        // Manejar el caso de que no haya sedes para seleccionar
        if (branches.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Gestión de Espacios')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  'No hay Sedes registradas. Por favor, añada una Sede y un Tipo de Parqueadero para poder crear espacios.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.red),
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).pushNamed('/admin_branches'),
              label: const Text('Ir a Sedes'),
              icon: const Icon(Icons.location_city),
            ),
          );
        }

        if (_selectedBranchFilter == null && branches.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              _selectedBranchFilter = branches.first;
              _loadSpaces();
            });
          });
          return Scaffold(
            appBar: AppBar(title: Text('Gestión de Espacios')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        // Cuerpo principal
        return Scaffold(
          appBar: AppBar(
            title: const Text('Gestión de Espacios'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(50.0),
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 8.0),
                child: Row(
                  children: [
                    const Text('Filtrar por Sede: ', style: TextStyle(color: Colors.white)),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Branch>(
                          isExpanded: true,
                          value: _selectedBranchFilter,
                          dropdownColor: Theme.of(context).primaryColor,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          items: branches.map((Branch branch) {
                            return DropdownMenuItem<Branch>(
                              value: branch,
                              child: Text(branch.name),
                            );
                          }).toList(),
                          onChanged: (Branch? newValue) {
                            setState(() {
                              _selectedBranchFilter = newValue;
                              _loadSpaces();
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: FutureBuilder<List<ParkingSpace>>(
            future: _spacesFuture,
            builder: (context, spacesSnapshot) {
              if (spacesSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (spacesSnapshot.hasError) {
                return Center(child: Text('Error al cargar espacios: ${spacesSnapshot.error}'));
              }
              if (!spacesSnapshot.hasData || spacesSnapshot.data!.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                        'No hay espacios registrados en la sede ${_selectedBranchFilter?.name ?? 'seleccionada'}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic)
                    ),
                  ),
                );
              }

              final spaces = spacesSnapshot.data!;

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: spaces.length,
                itemBuilder: (context, index) {
                  final space = spaces[index];
                  final branchName = _branchesMap[space.branchId]?.name ?? 'Desconocida';
                  final typeName = _parkingTypesMap[space.typeId]?.name ?? 'Desconocido';
                  final isAvailable = space.isAvailable;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Icon(
                        isAvailable ? Icons.check_circle_outline : Icons.cancel_outlined,
                        color: isAvailable ? Colors.green : Colors.red,
                      ),
                      title: Text(
                          'Espacio: ${space.name}',
                          style: const TextStyle(fontWeight: FontWeight.bold)
                      ),
                      subtitle: Text(
                          'Sede: $branchName\n'
                              'Tipo: $typeName\n'
                              'Estado: ${isAvailable ? 'Disponible' : 'Ocupado'}'
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () => _showSpaceDialog(space: space),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showSpaceDialog(),
            label: const Text('Añadir Espacio'),
            icon: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}