import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../blocs/auth_bloc/auth_bloc.dart';
import '../blocs/auth_bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  bool _isCheckingUser = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _login() async {
    final email = _emailController.text.trim();
    
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa un correo electrónico válido'), 
          backgroundColor: AppTheme.rojoPrimario
        ),
      );
      return;
    }

    setState(() => _isCheckingUser = true);

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/check_user_exists.php'),
        body: json.encode({'email': email}),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 8));

      setState(() => _isCheckingUser = false);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['exists'] == true) {
          if (mounted) {
            Navigator.pushNamed(
              context,
              '/otp',
              arguments: {
                'verificationId': 'dummy_verification_id',
                'email': email,
              },
            );
          }
        } else {
          _showError('El correo electrónico no está registrado');
        }
      } else {
        _showError('El correo electrónico no está registrado');
      }
    } catch (e) {
      setState(() => _isCheckingUser = false);
      _showError('No se pudo verificar el usuario. Comprueba tu conexión.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.rojoPrimario,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.blanco,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            if (ModalRoute.of(context)?.isCurrent ?? false) {
              Navigator.pushReplacementNamed(context, '/home');
            }
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.rojoPrimario,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading || _isCheckingUser;
          return FadeTransition(
            opacity: _fadeAnim,
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
            child: Column(
              children: [
                // Cabecera curva color azul oscuro
                ClipPath(
                  clipper: HeaderClipper(),
                  child: Container(
                    height: 220,
                    color: Colors.black,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                           ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/logo.jpg',
                              height: 60,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      // Contenedor rojo redondeado con icono de moto
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppTheme.rojoPrimario,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.rojoPrimario.withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.delivery_dining_rounded,
                            color: Colors.white,
                            size: 46,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Título "Reddy Driver"
                      const Text(
                        'Reddy Driver',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 8),

                      
                     

                      const SizedBox(height: 32),

                      // Campo Correo electrónico
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.mail_outline_rounded, color: Colors.grey[400]),
                            hintText: 'Correo electrónico',
                            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            filled: false,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ¿No tienes una cuenta? Regístrate
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/register');
                        },
                        child: Text.rich(
                          TextSpan(
                            text: '¿No tienes una cuenta? ',
                            style: TextStyle(color: Colors.grey[500], fontSize: 14),
                            children: const [
                              TextSpan(
                                text: 'Regístrate',
                                style: TextStyle(
                                  color: AppTheme.rojoPrimario,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Marca de agua "Reddy" en el fondo
                      Opacity(
                        opacity: 0.04,
                        child: const Text(
                          'Reddy',
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            color: AppTheme.rojoPrimario,
                            letterSpacing: -2.0,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Botón Iniciar Sesión
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.rojoPrimario,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : const Text(
                                  'Iniciar Sesión',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  ),
);
}
}

// Clipper personalizado para la curva de la cabecera
class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    // Dibuja una curva de Bezier cuadrática hacia abajo en el centro
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 15,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
