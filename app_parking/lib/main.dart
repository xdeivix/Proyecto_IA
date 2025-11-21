import 'package:app_parking/screens/admin_branches_screen.dart';
import 'package:app_parking/screens/admin_inventory_screen.dart';
import 'package:app_parking/screens/admin_parking_types_screen.dart';
import 'package:app_parking/screens/admin_spaces_screen.dart';
import 'package:app_parking/screens/customer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/availability_result.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/client_dashboard_screen.dart';
import 'screens/reserve_space_screen.dart';
import 'screens/availability_screen.dart';
import 'screens/payment_confirmation_screen.dart';
import 'screens/my_reservations_screen.dart';
import 'screens/my_vehicles_screen.dart';
import 'screens/availability_screen.dart';
import 'screens/operator_reservation_search_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parking App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false,
      ),

      // Rutas de Navegación
      initialRoute: '/',
      routes: {
        // Inicio
        '/': (context) => const ClientDashboardScreen(),

        // Rutas del cliente
        '/client_dashboard': (context) => const ClientDashboardScreen(), // Dash principal del cliente
        '/reserve_space': (context) => const ReserveSpaceScreen(), // Ruta de reserva
        //'/check_availability': (context) => const AvailabilityScreen(),
        //'/payment_confirmation': (context) => const PaymentConfirmationScreen(),
        '/my_vehicles': (context) => const MyVehiclesScreen(), // Ruta de gestión del cliente

        // Rutas del administrador
        '/admin_dashboard': (context) => const AdminDashboardScreen(title: 'Dashboard Admin'),
        '/operator_search': (context) => const OperatorReservationSearchScreen(),
        '/admin_inventory': (context) => const AdminInventoryScreen(),  // Ruta de gestión de inventario
        '/admin_branches': (context) => const AdminBranchesScreen(),
        '/admin_parking_types': (context) => const AdminParkingTypesScreen(),
        '/admin_spaces': (context) => const AdminSpacesScreen(),
        '/my_reservations': (context) => const MyReservationsScreen(), // Historial de reservas
      },

      // Manejo de rutas
      onGenerateRoute: (settings) {
        if (settings.name == '/check_availability') {
          final args = settings.arguments as AvailabilityResult;
          return MaterialPageRoute(
            builder: (context) {
              return AvailabilityScreen(searchData: args);
            },
          );
        }

        if (settings.name == '/payment_confirmation') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) {
              return PaymentConfirmationScreen(reservationData: args);
            },
          );
        }

        return null;
      },

    );
  }
}