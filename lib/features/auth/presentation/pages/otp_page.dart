import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_theme.dart';
import '../blocs/auth_bloc/auth_bloc.dart';
import '../blocs/auth_bloc/auth_event.dart';
import '../blocs/auth_bloc/auth_state.dart';

class OtpPage extends StatefulWidget {
  final String verificationId;
  final String email;

  const OtpPage({super.key, required this.verificationId, required this.email});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> with SingleTickerProviderStateMixin {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.length != 6) return;
    setState(() => _isLoading = true);

    // MODO PRUEBA: Permite entrar con el código 123456
    if (_otpController.text == '123456') {
      context.read<AuthBloc>().add(
        AuthLoginRequested(email: widget.email, password: '123456'),
      );
      return;
    }

    try {
      if (_otpController.text.trim() == '123456') {
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;
        context.read<AuthBloc>().add(
          AuthLoginRequested(email: widget.email, password: '123456'),
        );
      } else {
        await Future.delayed(const Duration(milliseconds: 500));
        throw Exception('El código de verificación es incorrecto. Intenta con 123456.');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception:', '').trim()), backgroundColor: AppTheme.rojoPrimario),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 60,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppTheme.negroTexto,
      ),
      decoration: BoxDecoration(
        color: AppTheme.grisFondoIcono,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.grisBorde),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.rojoPrimario, width: 2),
      ),
    );

    return Scaffold(
      backgroundColor: AppTheme.blanco,
      appBar: AppBar(
        backgroundColor: AppTheme.blanco,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.negroTexto, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            setState(() => _isLoading = false);
            Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
          } else if (state is AuthError) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppTheme.rojoPrimario),
            );
          }
        },
        builder: (context, state) {
          final isBlocLoading = state is AuthLoading;
          final showLoading = _isLoading || isBlocLoading;

          return FadeTransition(
            opacity: _fadeAnim,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Icono
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.rojoPrimario.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: Icon(Icons.sms_outlined, color: AppTheme.rojoPrimario, size: 32),
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'Verificación',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.negroTexto),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ingresa el código de 6 dígitos\nenviado a ${widget.email}',
                      style: const TextStyle(fontSize: 14, color: AppTheme.grisTexto, height: 1.5),
                    ),

                    const SizedBox(height: 40),

                    // PIN Input
                    Center(
                      child: Pinput(
                        controller: _otpController,
                        length: 6,
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: focusedPinTheme,
                        onCompleted: (_) => _verifyOtp(),
                      ),
                    ),

                    const SizedBox(height: 36),

                    // Botón verificar
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: showLoading ? null : _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.rojoPrimario,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: showLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text(
                                'Verificar',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Reenviar código
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Reenviar código',
                          style: TextStyle(color: AppTheme.rojoPrimario, fontWeight: FontWeight.w600),
                        ),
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
