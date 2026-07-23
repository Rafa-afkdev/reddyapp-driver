import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_bloc.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_event.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _secondLastNameController = TextEditingController();
  final _dniController = TextEditingController();
  final _dobController = TextEditingController();
  String _selectedGender = 'Prefer not to say';
  final _bloodTypeController = TextEditingController();
  final _drivingLicenseNumberController = TextEditingController();
  final _drivingLicenseCategoryController = TextEditingController();
  final _drivingLicenseExpiryController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _emergencyContactNameController = TextEditingController();
  final _emergencyContactPhoneController = TextEditingController();
  final _emergencyContactRelationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    _firstNameController.text = user?.firstName ?? '';
    _middleNameController.text = user?.middleName ?? '';
    _lastNameController.text = user?.lastName ?? '';
    _secondLastNameController.text = user?.secondLastName ?? '';
    _dniController.text = user?.dni ?? '';
    _dobController.text = user?.dateOfBirth ?? '';
    _selectedGender = (user?.gender == null || user!.gender!.isEmpty)
        ? 'Prefer not to say'
        : user.gender!;
    if (!['M', 'F', 'Other', 'Prefer not to say'].contains(_selectedGender)) {
      _selectedGender = 'Prefer not to say';
    }
    _bloodTypeController.text = user?.bloodType ?? '';
    _drivingLicenseNumberController.text = user?.drivingLicenseNumber ?? '';
    _drivingLicenseCategoryController.text = user?.drivingLicenseCategory ?? '';
    _drivingLicenseExpiryController.text = user?.drivingLicenseExpiry ?? '';
    _addressController.text = user?.address ?? '';
    _cityController.text = user?.city ?? '';
    _emergencyContactNameController.text = user?.emergencyContactName ?? '';
    _emergencyContactPhoneController.text = user?.emergencyContactPhone ?? '';
    _emergencyContactRelationController.text = user?.emergencyContactRelation ?? '';
  }

  @override
  void dispose() {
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
    _addressController.dispose();
    _cityController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactPhoneController.dispose();
    _emergencyContactRelationController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    if (user == null) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre y primer apellido son obligatorios'), backgroundColor: AppTheme.rojoPrimario),
      );
      return;
    }

    context.read<AuthBloc>().add(
      AuthProfileUpdateRequested(
        id: user.uid,
        name: '$firstName $lastName',
        email: user.email,
        phone: user.phoneNumber ?? '',
        firstName: firstName,
        middleName: _middleNameController.text.trim(),
        lastName: lastName,
        secondLastName: _secondLastNameController.text.trim(),
        vehicleType: user.vehicleType,
        licensePlate: user.licensePlate,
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
      backgroundColor: AppTheme.fondoApp,
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Perfil actualizado correctamente'), backgroundColor: AppTheme.verdeOnline),
            );
            Navigator.pop(context);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppTheme.rojoPrimario),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                        ),
                        child: const CircleAvatar(
                          radius: 50,
                          backgroundColor: AppTheme.grisFondoIcono,
                          child: Icon(Icons.person_rounded, size: 60, color: AppTheme.rojoPrimario),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppTheme.rojoPrimario,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                _buildSectionCard(
                  title: 'Datos Personales',
                  icon: Icons.person_rounded,
                  initiallyExpanded: true,
                  children: [
                    _buildTextField(
                      controller: _firstNameController,
                      label: 'Primer Nombre',
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _middleNameController,
                      label: 'Segundo Nombre',
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _lastNameController,
                      label: 'Primer Apellido',
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _secondLastNameController,
                      label: 'Segundo Apellido',
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _dniController,
                      label: 'DNI / Cédula',
                      icon: Icons.assignment_ind_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _bloodTypeController,
                      label: 'Tipo de Sangre',
                      icon: Icons.opacity_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(
                      controller: _dobController,
                      label: 'Fecha Nacimiento',
                      icon: Icons.calendar_today_rounded,
                      onTap: () => _selectDate(context, _dobController),
                    ),
                    const SizedBox(height: 16),
                    _buildGenderDropdown(),
                  ],
                ),
                
                _buildSectionCard(
                  title: 'Licencia de Conducir',
                  icon: Icons.card_membership_rounded,
                  initiallyExpanded: true,
                  children: [
                    _buildTextField(
                      controller: _drivingLicenseNumberController,
                      label: 'Número de Licencia',
                      icon: Icons.card_membership_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _drivingLicenseCategoryController,
                      label: 'Categoría de Licencia',
                      icon: Icons.class_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(
                      controller: _drivingLicenseExpiryController,
                      label: 'Vencimiento de Licencia',
                      icon: Icons.date_range_rounded,
                      onTap: () => _selectDate(context, _drivingLicenseExpiryController),
                    ),
                  ],
                ),
                
                _buildSectionCard(
                  title: 'Residencia',
                  icon: Icons.home_rounded,
                  initiallyExpanded: false,
                  children: [
                    _buildTextField(
                      controller: _addressController,
                      label: 'Dirección de Domicilio',
                      icon: Icons.home_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _cityController,
                      label: 'Ciudad',
                      icon: Icons.location_city_rounded,
                    ),
                  ],
                ),
                
                _buildSectionCard(
                  title: 'Contacto de Emergencia',
                  icon: Icons.contact_phone_rounded,
                  initiallyExpanded: false,
                  children: [
                    _buildTextField(
                      controller: _emergencyContactNameController,
                      label: 'Nombre Completo',
                      icon: Icons.contact_phone_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _emergencyContactPhoneController,
                      label: 'Teléfono',
                      icon: Icons.phone_android_rounded,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _emergencyContactRelationController,
                      label: 'Relación / Parentesco',
                      icon: Icons.family_restroom_rounded,
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.rojoPrimario,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Guardar Cambios', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
    bool initiallyExpanded = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 15,
            offset: Offset(0, 4),
          )
        ],
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          colorScheme: const ColorScheme.light(primary: AppTheme.rojoPrimario),
        ),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.rojoPrimario.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.rojoPrimario, size: 22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.negroTexto,
            ),
          ),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.grisTexto),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.blanco,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [BoxShadow(color: Color(0x04000000), blurRadius: 8)],
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 15, color: AppTheme.negroTexto),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.grisTexto, size: 18),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppTheme.rojoPrimario, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              filled: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.grisTexto),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.blanco,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [BoxShadow(color: Color(0x04000000), blurRadius: 8)],
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.grisTexto, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    controller.text.isEmpty ? 'Seleccionar fecha' : controller.text,
                    style: TextStyle(
                      fontSize: 15,
                      color: controller.text.isEmpty ? Colors.grey[400] : AppTheme.negroTexto,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Género',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.grisTexto),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          decoration: BoxDecoration(
            color: AppTheme.blanco,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [BoxShadow(color: Color(0x04000000), blurRadius: 8)],
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.people_outline_rounded, color: AppTheme.grisTexto, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedGender,
                    isExpanded: true,
                    style: const TextStyle(fontSize: 15, color: AppTheme.negroTexto),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.grisTexto, size: 20),
                    items: const [
                      DropdownMenuItem(value: 'M', child: Text('Masculino (M)')),
                      DropdownMenuItem(value: 'F', child: Text('Femenino (F)')),
                      DropdownMenuItem(value: 'Other', child: Text('Otro (Other)')),
                      DropdownMenuItem(value: 'Prefer not to say', child: Text('Prefiero no decirlo')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedGender = val);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
