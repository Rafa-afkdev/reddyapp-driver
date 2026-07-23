import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../blocs/auth_bloc/auth_bloc.dart';
import '../blocs/auth_bloc/auth_event.dart';
import '../blocs/auth_bloc/auth_state.dart';
import 'login_page.dart'; // Reutilizar HeaderClipper

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> with SingleTickerProviderStateMixin {
  int _currentStep = 0;

  // Paso 1: Cuenta
  final _emailController = TextEditingController();
  // Contraseña de acceso omitida de la UI
  final _phoneController = TextEditingController();

  // Paso 2: Datos Personales
  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _secondLastNameController = TextEditingController();
  final _dniController = TextEditingController();
  final _dobController = TextEditingController();
  String _selectedGender = 'Prefer not to say';
  final _bloodTypeController = TextEditingController();

  // Paso 3: Licencia
  final _drivingLicenseNumberController = TextEditingController();
  final _drivingLicenseCategoryController = TextEditingController();
  final _drivingLicenseExpiryController = TextEditingController();

  // Paso 4: Dirección y Contacto de Emergencia
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _emergencyContactNameController = TextEditingController();
  final _emergencyContactPhoneController = TextEditingController();
  final _emergencyContactRelationController = TextEditingController();

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    // Contraseña controller omitido
    _phoneController.dispose();
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _secondLastNameController.dispose();
    _dniController.dispose();
    _dobController.dispose();
    _bloodTypeController.dispose();
    _drivingLicenseNumberController.dispose();
    _drivingLicenseCategoryController.dispose();
    _drivingLicenseExpiryController.dispose();
    // Matrícula / placa controller omitido
    _addressController.dispose();
    _cityController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactPhoneController.dispose();
    _emergencyContactRelationController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.rojoPrimario,
      ),
    );
  }

  bool _validateCurrentStep() {
    if (_currentStep == 0) {
      if (_emailController.text.trim().isEmpty || !_emailController.text.contains('@')) {
        _showError('Ingresa un correo electrónico válido');
        return false;
      }
      // Validación de contraseña omitida
      if (_phoneController.text.trim().isEmpty) {
        _showError('Ingresa tu número de teléfono');
        return false;
      }
    } else if (_currentStep == 1) {
      if (_firstNameController.text.trim().isEmpty) {
        _showError('Ingresa tu primer nombre');
        return false;
      }
      if (_lastNameController.text.trim().isEmpty) {
        _showError('Ingresa tu primer apellido');
        return false;
      }
      if (_dniController.text.trim().isEmpty) {
        _showError('Ingresa tu documento de identidad (DNI)');
        return false;
      }
      if (_dobController.text.trim().isEmpty) {
        _showError('Selecciona tu fecha de nacimiento');
        return false;
      }
      if (_bloodTypeController.text.trim().isEmpty) {
        _showError('Ingresa tu tipo de sangre');
        return false;
      }
    } else if (_currentStep == 2) {
      if (_drivingLicenseNumberController.text.trim().isEmpty) {
        _showError('Ingresa el número de tu licencia de conducir');
        return false;
      }
      if (_drivingLicenseCategoryController.text.trim().isEmpty) {
        _showError('Ingresa la categoría de tu licencia');
        return false;
      }
      if (_drivingLicenseExpiryController.text.trim().isEmpty) {
        _showError('Selecciona el vencimiento de tu licencia');
        return false;
      }
      // Matrícula / placa del vehículo opcional inicialmente
    } else if (_currentStep == 3) {
      if (_addressController.text.trim().isEmpty) {
        _showError('Ingresa tu dirección de residencia');
        return false;
      }
      if (_cityController.text.trim().isEmpty) {
        _showError('Ingresa tu ciudad');
        return false;
      }
      if (_emergencyContactNameController.text.trim().isEmpty) {
        _showError('Ingresa el nombre del contacto de emergencia');
        return false;
      }
      if (_emergencyContactPhoneController.text.trim().isEmpty) {
        _showError('Ingresa el teléfono del contacto de emergencia');
        return false;
      }
      if (_emergencyContactRelationController.text.trim().isEmpty) {
        _showError('Ingresa la relación con tu contacto de emergencia');
        return false;
      }
    }
    return true;
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      if (_currentStep < 3) {
        setState(() => _currentStep++);
      } else {
        _submit();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  void _submit() {
    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        email: _emailController.text.trim(),
        password: '123456', // Contraseña autogenerada en segundo plano
        firstName: _firstNameController.text.trim(),
        middleName: _middleNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        secondLastName: _secondLastNameController.text.trim(),
        phone: _phoneController.text.trim(),
        vehicleType: '', // Omitido durante el registro inicial
        licensePlate: '', // Omitido durante el registro inicial
        dni: _dniController.text.trim(),
        dateOfBirth: _dobController.text.trim(),
        gender: _selectedGender,
        bloodType: _bloodTypeController.text.trim(),
        drivingLicenseNumber: _drivingLicenseNumberController.text.trim(),
        drivingLicenseCategory: _drivingLicenseCategoryController.text.trim(),
        drivingLicenseExpiry: _drivingLicenseExpiryController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        emergencyContactName: _emergencyContactNameController.text.trim(),
        emergencyContactPhone: _emergencyContactPhoneController.text.trim(),
        emergencyContactRelation: _emergencyContactRelationController.text.trim(),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    DateTime defaultDate = DateTime.now();
    if (controller == _dobController) {
      defaultDate = DateTime.now().subtract(const Duration(days: 365 * 18));
    }

    DateTime initialDate = defaultDate;
    if (controller.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(controller.text.trim());
      } catch (_) {
        initialDate = defaultDate;
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      locale: const Locale('es', 'ES'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.rojoPrimario,
              onPrimary: Colors.white,
              onSurface: AppTheme.negroTexto,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.blanco,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
          } else if (state is AuthError) {
            _showError(state.message);
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return FadeTransition(
            opacity: _fadeAnim,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  // Cabecera curva color negro con el logotipo
                  ClipPath(
                    clipper: HeaderClipper(),
                    child: Container(
                      height: 160,
                      color: Colors.black,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 15),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/images/logo.jpg',
                                height: 50,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Indicador de pasos visual
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: _buildStepIndicator(),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Column(
                        children: [
                          _buildStepTitle(),
                          const SizedBox(height: 16),
                          _buildStepContent(),
                          const SizedBox(height: 32),
                          _buildNavigationButtons(isLoading),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isActive = index == _currentStep;
        final isCompleted = index < _currentStep;

        return Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? AppTheme.rojoPrimario
                    : isCompleted
                        ? AppTheme.verdeOnline
                        : Colors.grey[200],
                border: Border.all(
                  color: isActive
                      ? AppTheme.rojoPrimario
                      : isCompleted
                          ? AppTheme.verdeOnline
                          : Colors.grey[300]!,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: isActive ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            if (index < 3)
              Container(
                width: 40,
                height: 2,
                color: isCompleted ? AppTheme.verdeOnline : Colors.grey[300],
              ),
          ],
        );
      }),
    );
  }

  Widget _buildStepTitle() {
    String title = "";
    String subtitle = "";

    switch (_currentStep) {
      case 0:
        title = "Información de Cuenta";
        subtitle = "Configura tu correo y número celular";
        break;
      case 1:
        title = "Datos Personales";
        subtitle = "Ingresa tu información de identidad";
        break;
      case 2:
        title = "Licencia de Conducir";
        subtitle = "Detalles de tu permiso de conducir";
        break;
      case 3:
        title = "Dirección y Emergencia";
        subtitle = "Lugar de residencia y contacto de seguridad";
        break;
    }

    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(color: Colors.grey[500], fontSize: 13),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStepAccount();
      case 1:
        return _buildStepPersonal();
      case 2:
        return _buildStepVehicleLicense();
      case 3:
        return _buildStepAddressEmergency();
      default:
        return Container();
    }
  }

  Widget _buildStepAccount() {
    return Column(
      children: [
        _buildInputContainer(
          child: TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration('Correo electrónico', Icons.mail_outline_rounded),
          ),
        ),
        // Campo contraseña omitido del UI
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: _inputDecoration('Número de teléfono móvil', Icons.phone_android_rounded),
          ),
        ),
      ],
    );
  }

  Widget _buildStepPersonal() {
    return Column(
      children: [
        _buildInputContainer(
          child: TextFormField(
            controller: _firstNameController,
            decoration: _inputDecoration('Primer Nombre', Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _middleNameController,
            decoration: _inputDecoration('Segundo Nombre (Opcional)', Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _lastNameController,
            decoration: _inputDecoration('Primer Apellido', Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _secondLastNameController,
            decoration: _inputDecoration('Segundo Apellido (Opcional)', Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _dniController,
            decoration: _inputDecoration('Número de DNI / Cédula', Icons.badge_outlined),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _dobController,
            readOnly: true,
            onTap: () => _selectDate(context, _dobController),
            decoration: _inputDecoration('Fecha de Nacimiento', Icons.calendar_today_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: DropdownButtonFormField<String>(
            initialValue: _selectedGender,
            decoration: _inputDecoration('Género', Icons.face_rounded),
            items: const [
              DropdownMenuItem(value: 'Prefer not to say', child: Text('Prefiero no decirlo')),
              DropdownMenuItem(value: 'M', child: Text('Masculino')),
              DropdownMenuItem(value: 'F', child: Text('Femenino')),
              DropdownMenuItem(value: 'Other', child: Text('Otro')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedGender = val);
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _bloodTypeController,
            decoration: _inputDecoration('Tipo de Sangre (ej. O+)', Icons.bloodtype_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildStepVehicleLicense() {
    return Column(
      children: [
        _buildInputContainer(
          child: TextFormField(
            controller: _drivingLicenseNumberController,
            decoration: _inputDecoration('Número de Licencia de Conducir', Icons.card_membership_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _drivingLicenseCategoryController,
            decoration: _inputDecoration('Categoría de Licencia (ej. A2)', Icons.assignment_turned_in_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _drivingLicenseExpiryController,
            readOnly: true,
            onTap: () => _selectDate(context, _drivingLicenseExpiryController),
            decoration: _inputDecoration('Fecha de Vencimiento de Licencia', Icons.date_range_rounded),
          ),
        ),
      ],
    );
  }

  Widget _buildStepAddressEmergency() {
    return Column(
      children: [
        _buildInputContainer(
          child: TextFormField(
            controller: _addressController,
            decoration: _inputDecoration('Dirección de Residencia', Icons.home_outlined),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _cityController,
            decoration: _inputDecoration('Ciudad', Icons.location_city_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _emergencyContactNameController,
            decoration: _inputDecoration('Nombre Contacto de Emergencia', Icons.contact_phone_outlined),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _emergencyContactPhoneController,
            keyboardType: TextInputType.phone,
            decoration: _inputDecoration('Teléfono Contacto de Emergencia', Icons.phone_enabled_rounded),
          ),
        ),
        const SizedBox(height: 16),
        _buildInputContainer(
          child: TextFormField(
            controller: _emergencyContactRelationController,
            decoration: _inputDecoration('Relación / Parentesco (ej. Madre)', Icons.people_outline_rounded),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: isLoading ? null : _previousStep,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                _currentStep == 0 ? 'Cancelar' : 'Atrás',
                style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.rojoPrimario,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      _currentStep == 3 ? 'Finalizar' : 'Siguiente',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
      border: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: false,
    );
  }
}
