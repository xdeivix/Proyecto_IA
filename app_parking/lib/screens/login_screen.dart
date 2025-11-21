import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_profile.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  void _login() async {

    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    FocusScope.of(context).unfocus();

    try {
      // Llama al servicio que hace login y lee el rol.
      UserProfile? profile = await _authService.signIn(email, password);

      if (profile != null) {
        // Redirección basada en el Rol
        String routeName;
        switch (profile.role) {
          case UserRole.customer:
          // Ruta principal para los usuarios normales
            routeName = '/customer_home';
            break;
          case UserRole.admin:
          case UserRole.operator:
          // Ruta para los usuarios de gestión
            routeName = '/admin_dashboard';
            break;
          case UserRole.unknown:
          // Si el rol es desconocido, se muestra como error.
            throw Exception('Perfil de usuario o rol desconocido.');
        }

        // Navega a la nueva pantalla y remueve todas las rutas anteriores
        Navigator.of(context).pushReplacementNamed(routeName);

      } else {
        // Muestra error de credenciales
        _showErrorSnackBar('Credenciales incorrectas. Inténtalo de nuevo.');
      }
    } catch (e) {
      // Muestra errores de Firebase o errores de rol desconocido
      print('Login Error: $e');
      _showErrorSnackBar('Error de inicio de sesión. Verifica tu conexión o credenciales.');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🅿️ Iniciar Sesión'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Bienvenido',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo Electrónico',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _login,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Iniciar Sesión',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}