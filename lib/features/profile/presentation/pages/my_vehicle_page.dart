import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_bloc.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_event.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_state.dart';
import '../../domain/entities/vehicle_entity.dart';

enum VehicleAction { none, registering, editing, activating, deleting }

class MyVehiclePage extends StatefulWidget {
  const MyVehiclePage({super.key});

  @override
  State<MyVehiclePage> createState() => _MyVehiclePageState();
}

class _MyVehiclePageState extends State<MyVehiclePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  VehicleAction _currentAction = VehicleAction.none;

  String _selectedVehicleType = 'motorcycle';
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _colorController = TextEditingController();
  final _plateController = TextEditingController();
  final _insuranceProviderController = TextEditingController();
  final _insurancePolicyController = TextEditingController();
  final _insuranceExpiryController = TextEditingController();
  final _registrationExpiryController = TextEditingController();

  String? _vehiclePhotoUrl;
  String? _platePhotoUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Solicitar la lista de vehículos del conductor al cargar la pantalla
    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    if (user != null) {
      context.read<AuthBloc>().add(AuthVehiclesListFetchRequested(user.uid));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _colorController.dispose();
    _plateController.dispose();
    _insuranceProviderController.dispose();
    _insurancePolicyController.dispose();
    _insuranceExpiryController.dispose();
    _registrationExpiryController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _makeController.clear();
    _modelController.clear();
    _yearController.clear();
    _colorController.clear();
    _plateController.clear();
    _insuranceProviderController.clear();
    _insurancePolicyController.clear();
    _insuranceExpiryController.clear();
    _registrationExpiryController.clear();
    setState(() {
      _selectedVehicleType = 'motorcycle';
      _vehiclePhotoUrl = null;
      _platePhotoUrl = null;
    });
  }

  void _saveChanges() {
    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    if (user == null) return;

    final make = _makeController.text.trim();
    final model = _modelController.text.trim();
    final yearStr = _yearController.text.trim();
    final color = _colorController.text.trim();
    final plate = _plateController.text.trim();
    final insProvider = _insuranceProviderController.text.trim();
    final insPolicy = _insurancePolicyController.text.trim();
    final insExpiry = _insuranceExpiryController.text.trim();
    final regExpiry = _registrationExpiryController.text.trim();

    if (make.isEmpty ||
        model.isEmpty ||
        yearStr.isEmpty ||
        color.isEmpty ||
        plate.isEmpty ||
        insProvider.isEmpty ||
        insPolicy.isEmpty ||
        insExpiry.isEmpty ||
        regExpiry.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todos los campos del formulario son obligatorios (excepto fotos)'), backgroundColor: AppTheme.rojoPrimario),
      );
      return;
    }

    final year = int.tryParse(yearStr);
    if (year == null || year < 1900 || year > 2100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduce un año de vehículo válido'), backgroundColor: AppTheme.rojoPrimario),
      );
      return;
    }

    setState(() {
      _currentAction = VehicleAction.registering;
    });

    context.read<AuthBloc>().add(
      AuthVehicleUpdateRequested(
        userId: user.uid,
        vehicleType: _selectedVehicleType,
        make: make,
        model: model,
        year: year,
        color: color,
        licensePlate: plate,
        insuranceProvider: _insuranceProviderController.text.trim(),
        insurancePolicyNumber: _insurancePolicyController.text.trim(),
        insuranceExpiryDate: _insuranceExpiryController.text.trim(),
        vehicleRegistrationExpiry: _registrationExpiryController.text.trim(),
        vehiclePhotoUrl: _vehiclePhotoUrl,
        licensePlatePhotoUrl: _platePhotoUrl,
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1990),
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
        controller.text = picked.toString().split(' ')[0];
      });
    }
  }

  void _showDeleteConfirmation(BuildContext context, UserEntity user, VehicleEntity vehicle) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar Vehículo'),
          content: Text('¿Estás seguro de que deseas eliminar este vehículo (${vehicle.make} ${vehicle.model} - ${vehicle.licensePlate})?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar', style: TextStyle(color: AppTheme.grisTexto)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                setState(() {
                  _currentAction = VehicleAction.deleting;
                });
                context.read<AuthBloc>().add(
                  AuthVehicleDeleteRequested(
                    userId: user.uid,
                    vehicleId: vehicle.id,
                  ),
                );
              },
              child: const Text('Eliminar', style: TextStyle(color: AppTheme.rojoPrimario, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showEditVehicleBottomSheet(BuildContext context, UserEntity user, VehicleEntity vehicle) {
    String localType = vehicle.vehicleType;
    final editMakeController = TextEditingController(text: vehicle.make);
    final editModelController = TextEditingController(text: vehicle.model);
    final editYearController = TextEditingController(text: vehicle.year.toString());
    final editColorController = TextEditingController(text: vehicle.color);
    final editPlateController = TextEditingController(text: vehicle.licensePlate);
    final editInsuranceProviderController = TextEditingController(text: vehicle.insuranceProvider);
    final editInsurancePolicyController = TextEditingController(text: vehicle.insurancePolicyNumber);
    final editInsuranceExpiryController = TextEditingController(text: vehicle.insuranceExpiryDate);
    final editRegistrationExpiryController = TextEditingController(text: vehicle.vehicleRegistrationExpiry);

    String? editVehiclePhotoUrl = vehicle.vehiclePhotoUrl;
    String? editPlatePhotoUrl = vehicle.licensePlatePhotoUrl;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void saveEdit() {
              final make = editMakeController.text.trim();
              final model = editModelController.text.trim();
              final yearStr = editYearController.text.trim();
              final color = editColorController.text.trim();
              final plate = editPlateController.text.trim();
              final insProvider = editInsuranceProviderController.text.trim();
              final insPolicy = editInsurancePolicyController.text.trim();
              final insExpiry = editInsuranceExpiryController.text.trim();
              final regExpiry = editRegistrationExpiryController.text.trim();

              if (make.isEmpty ||
                  model.isEmpty ||
                  yearStr.isEmpty ||
                  color.isEmpty ||
                  plate.isEmpty ||
                  insProvider.isEmpty ||
                  insPolicy.isEmpty ||
                  insExpiry.isEmpty ||
                  regExpiry.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Todos los campos del formulario son obligatorios (excepto fotos)'), backgroundColor: AppTheme.rojoPrimario),
                );
                return;
              }

              final year = int.tryParse(yearStr);
              if (year == null || year < 1900 || year > 2100) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Introduce un año válido'), backgroundColor: AppTheme.rojoPrimario),
                );
                return;
              }

              setState(() {
                _currentAction = VehicleAction.editing;
              });

              this.context.read<AuthBloc>().add(
                AuthVehicleUpdateRequested(
                  vehicleId: vehicle.id,
                  userId: user.uid,
                  vehicleType: localType,
                  make: make,
                  model: model,
                  year: year,
                  color: color,
                  licensePlate: plate,
                  insuranceProvider: editInsuranceProviderController.text.trim(),
                  insurancePolicyNumber: editInsurancePolicyController.text.trim(),
                  insuranceExpiryDate: editInsuranceExpiryController.text.trim(),
                  vehicleRegistrationExpiry: editRegistrationExpiryController.text.trim(),
                  vehiclePhotoUrl: editVehiclePhotoUrl,
                  licensePlatePhotoUrl: editPlatePhotoUrl,
                ),
              );
              Navigator.pop(context);
            }

            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Editar Vehículo',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.negroTexto),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tipo de Vehículo',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.grisTexto),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.blanco,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.delivery_dining_rounded, color: AppTheme.grisTexto, size: 18),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: localType,
                                    isExpanded: true,
                                    style: const TextStyle(fontSize: 15, color: AppTheme.negroTexto),
                                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.grisTexto, size: 20),
                                    items: const [
                                      DropdownMenuItem(value: 'motorcycle', child: Text('Motocicleta / Moto')),
                                      DropdownMenuItem(value: 'car', child: Text('Automóvil / Carro')),
                                      DropdownMenuItem(value: 'bicycle', child: Text('Bicicleta')),
                                      DropdownMenuItem(value: 'truck', child: Text('Camión / Truck')),
                                      DropdownMenuItem(value: 'van', child: Text('Furgoneta / Van')),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setModalState(() => localType = val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildModalTextField(
                      controller: editMakeController,
                      label: 'Marca',
                      icon: Icons.business_rounded,
                      hintText: 'Ej. Honda, Toyota',
                    ),
                    const SizedBox(height: 16),

                    _buildModalTextField(
                      controller: editModelController,
                      label: 'Modelo',
                      icon: Icons.model_training_rounded,
                      hintText: 'Ej. Civic, CB190R',
                    ),
                    const SizedBox(height: 16),

                    _buildModalTextField(
                      controller: editYearController,
                      label: 'Año',
                      icon: Icons.calendar_today_rounded,
                      keyboardType: TextInputType.number,
                      hintText: 'Ej. 2020',
                    ),
                    const SizedBox(height: 16),

                    _buildModalTextField(
                      controller: editColorController,
                      label: 'Color',
                      icon: Icons.color_lens_rounded,
                      hintText: 'Ej. Blanco, Negro',
                    ),
                    const SizedBox(height: 16),

                    _buildModalTextField(
                      controller: editPlateController,
                      label: 'Placa / Matrícula',
                      icon: Icons.badge_outlined,
                      hintText: 'Ej. ABC-123',
                    ),
                    const SizedBox(height: 24),

                    const Divider(color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 16),

                    const Text(
                      'Seguro y Matrícula',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.negroTexto),
                    ),
                    const SizedBox(height: 16),

                    _buildModalTextField(
                      controller: editInsuranceProviderController,
                      label: 'Aseguradora (Compañía)',
                      icon: Icons.admin_panel_settings_rounded,
                      hintText: 'Ej. Mapfre',
                    ),
                    const SizedBox(height: 16),

                    _buildModalTextField(
                      controller: editInsurancePolicyController,
                      label: 'Número de Póliza',
                      icon: Icons.policy_rounded,
                      hintText: 'Ej. POL-1234',
                    ),
                    const SizedBox(height: 16),

                    _buildModalDateField(
                      context: context,
                      controller: editInsuranceExpiryController,
                      label: 'Vencimiento de Seguro',
                      icon: Icons.date_range_rounded,
                      onTap: () async {
                        final picked = await _showModalDatePicker(context);
                        if (picked != null) {
                          setModalState(() {
                            editInsuranceExpiryController.text = picked.toString().split(' ')[0];
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildModalDateField(
                      context: context,
                      controller: editRegistrationExpiryController,
                      label: 'Vencimiento de Matrícula',
                      icon: Icons.date_range_rounded,
                      onTap: () async {
                        final picked = await _showModalDatePicker(context);
                        if (picked != null) {
                          setModalState(() {
                            editRegistrationExpiryController.text = picked.toString().split(' ')[0];
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 24),

                    _buildModalPhotoUploadTile(
                      label: 'Foto del Vehículo',
                      url: editVehiclePhotoUrl,
                      onTap: () {
                        setModalState(() {
                          editVehiclePhotoUrl = 'http://localhost/backend/vehicle_photo.jpg';
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildModalPhotoUploadTile(
                      label: 'Foto de la Placa',
                      url: editPlatePhotoUrl,
                      onTap: () {
                        setModalState(() {
                          editPlatePhotoUrl = 'http://localhost/backend/plate_photo.jpg';
                        });
                      },
                    ),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: saveEdit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.rojoPrimario,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Guardar Cambios', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<DateTime?> _showModalDatePicker(BuildContext context) async {
    return await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1990),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoApp,
      appBar: AppBar(
        title: const Text('Mi Vehículo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.rojoPrimario,
          labelColor: AppTheme.rojoPrimario,
          unselectedLabelColor: AppTheme.grisTexto,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: const [
            Tab(text: 'Ver disponibles'),
            Tab(text: 'Registrar nuevo'),
          ],
        ),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            if (_currentAction != VehicleAction.none) {
              String msg = 'Operación exitosa';
              if (_currentAction == VehicleAction.registering) {
                msg = 'Vehículo registrado correctamente';
                _clearForm();
                _tabController.animateTo(0);
              } else if (_currentAction == VehicleAction.editing) {
                msg = 'Vehículo actualizado correctamente';
              } else if (_currentAction == VehicleAction.activating) {
                msg = 'Vehículo activado correctamente';
              } else if (_currentAction == VehicleAction.deleting) {
                msg = 'Vehículo eliminado correctamente';
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg), backgroundColor: AppTheme.verdeOnline),
              );
              setState(() {
                _currentAction = VehicleAction.none;
              });
            }
          } else if (state is AuthError) {
            setState(() {
              _currentAction = VehicleAction.none;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppTheme.rojoPrimario),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final user = state is Authenticated ? state.user : null;
          final vehicles = state is Authenticated ? (state.vehicles ?? []) : <VehicleEntity>[];

          if (user == null) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.rojoPrimario));
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAvailableVehiclesTab(user, vehicles, isLoading),
              _buildRegisterVehicleTab(user, isLoading),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvailableVehiclesTab(UserEntity user, List<VehicleEntity> vehicles, bool isLoading) {
    if (vehicles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_car_filled_rounded, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              const Text(
                'No tienes vehículos registrados',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.negroTexto),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ve a la pestaña "Registrar nuevo" para añadir tu primer vehículo.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppTheme.grisTexto),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        final vehicle = vehicles[index];
        final isActive = vehicle.isActive == 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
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
            border: Border.all(
              color: isActive ? AppTheme.rojoPrimario.withOpacity(0.3) : const Color(0xFFF1F5F9),
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (isActive ? AppTheme.rojoPrimario : AppTheme.grisTexto).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getVehicleIcon(vehicle.vehicleType),
                      color: isActive ? AppTheme.rojoPrimario : AppTheme.grisTexto,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${vehicle.make} ${vehicle.model}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.negroTexto,
                              ),
                            ),
                            _buildStatusBadge(vehicle.verifiedStatus),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Año: ${vehicle.year} • Color: ${vehicle.color}',
                          style: const TextStyle(fontSize: 13, color: AppTheme.grisTexto),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Placa: ${vehicle.licensePlate}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.negroTexto,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (vehicle.insuranceProvider != null && vehicle.insuranceProvider!.isNotEmpty) ...[
                const Divider(height: 24, color: Color(0xFFF1F5F9)),
                Row(
                  children: [
                    const Icon(Icons.security_rounded, size: 16, color: AppTheme.grisTexto),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Seguro: ${vehicle.insuranceProvider} (${vehicle.insurancePolicyNumber ?? ''})',
                        style: const TextStyle(fontSize: 12, color: AppTheme.grisTexto),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.rojoPrimario.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: AppTheme.rojoPrimario, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Activo',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.rojoPrimario,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              setState(() {
                                _currentAction = VehicleAction.activating;
                              });
                              context.read<AuthBloc>().add(
                                AuthVehicleActivateRequested(
                                  userId: user.uid,
                                  vehicleId: vehicle.id,
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.rojoPrimario,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Activar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),

                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_rounded, color: AppTheme.grisTexto, size: 20),
                        onPressed: () => _showEditVehicleBottomSheet(context, user, vehicle),
                        tooltip: 'Editar',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.rojoPrimario, size: 20),
                        onPressed: () => _showDeleteConfirmation(context, user, vehicle),
                        tooltip: 'Eliminar',
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRegisterVehicleTab(UserEntity user, bool isLoading) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.rojoPrimario.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getVehicleIcon(_selectedVehicleType),
                size: 50,
                color: AppTheme.rojoPrimario,
              ),
            ),
          ),
          const SizedBox(height: 24),

          _buildSectionCard(
            title: 'Datos del Vehículo',
            icon: Icons.directions_car_rounded,
            initiallyExpanded: true,
            children: [
              _buildVehicleTypeDropdown(),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _makeController,
                label: 'Marca',
                icon: Icons.business_rounded,
                hintText: 'Ej. Honda, Toyota, Yamaha',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _modelController,
                label: 'Modelo',
                icon: Icons.model_training_rounded,
                hintText: 'Ej. CB190R, Civic, FZ25',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _yearController,
                label: 'Año',
                icon: Icons.calendar_today_rounded,
                keyboardType: TextInputType.number,
                hintText: 'Ej. 2022',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _colorController,
                label: 'Color',
                icon: Icons.color_lens_rounded,
                hintText: 'Ej. Rojo, Negro, Blanco',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _plateController,
                label: 'Placa / Matrícula',
                icon: Icons.badge_outlined,
                hintText: 'Ej. ABC-123',
              ),
            ],
          ),

          _buildSectionCard(
            title: 'Seguro y Registro',
            icon: Icons.security_rounded,
            initiallyExpanded: false,
            children: [
              _buildTextField(
                controller: _insuranceProviderController,
                label: 'Aseguradora (Compañía)',
                icon: Icons.admin_panel_settings_rounded,
                hintText: 'Ej. Mapfre, Sura, AXA',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _insurancePolicyController,
                label: 'Número de Póliza',
                icon: Icons.policy_rounded,
                hintText: 'Ej. POL-987654321',
              ),
              const SizedBox(height: 16),
              _buildDateField(
                controller: _insuranceExpiryController,
                label: 'Vencimiento de Seguro',
                icon: Icons.date_range_rounded,
                onTap: () => _selectDate(context, _insuranceExpiryController),
              ),
              const SizedBox(height: 16),
              _buildDateField(
                controller: _registrationExpiryController,
                label: 'Vencimiento de Matrícula',
                icon: Icons.date_range_rounded,
                onTap: () => _selectDate(context, _registrationExpiryController),
              ),
            ],
          ),

          _buildSectionCard(
            title: 'Fotos y Documentos',
            icon: Icons.camera_alt_rounded,
            initiallyExpanded: false,
            children: [
              _buildPhotoUploadTile(
                label: 'Foto del Vehículo',
                url: _vehiclePhotoUrl,
                onTap: () {
                  setState(() {
                    _vehiclePhotoUrl = 'http://localhost/backend/vehicle_photo.jpg';
                  });
                },
              ),
              const SizedBox(height: 16),
              _buildPhotoUploadTile(
                label: 'Foto de la Placa',
                url: _platePhotoUrl,
                onTap: () {
                  setState(() {
                    _platePhotoUrl = 'http://localhost/backend/plate_photo.jpg';
                  });
                },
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
                  : const Text('Registrar Vehículo', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case 'approved':
        bgColor = AppTheme.verdeOnline.withOpacity(0.1);
        textColor = AppTheme.verdeOnline;
        label = 'Aprobado';
        break;
      case 'rejected':
        bgColor = AppTheme.rojoPrimario.withOpacity(0.1);
        textColor = AppTheme.rojoPrimario;
        label = 'Rechazado';
        break;
      default:
        bgColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        label = 'Pendiente';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor),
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

  Widget _buildVehicleTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo de Vehículo',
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
              const Icon(Icons.delivery_dining_rounded, color: AppTheme.grisTexto, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedVehicleType,
                    isExpanded: true,
                    style: const TextStyle(fontSize: 15, color: AppTheme.negroTexto),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.grisTexto, size: 20),
                    items: const [
                      DropdownMenuItem(value: 'motorcycle', child: Text('Motocicleta / Moto')),
                      DropdownMenuItem(value: 'car', child: Text('Automóvil / Carro')),
                      DropdownMenuItem(value: 'bicycle', child: Text('Bicicleta')),
                      DropdownMenuItem(value: 'truck', child: Text('Camión / Truck')),
                      DropdownMenuItem(value: 'van', child: Text('Furgoneta / Van')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedVehicleType = val);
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? hintText,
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
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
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

  Widget _buildPhotoUploadTile({
    required String label,
    required String? url,
    required VoidCallback onTap,
  }) {
    final hasPhoto = url != null && url.isNotEmpty;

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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.blanco,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [BoxShadow(color: Color(0x04000000), blurRadius: 8)],
              border: Border.all(color: hasPhoto ? AppTheme.verdeOnline : const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Icon(
                  hasPhoto ? Icons.check_circle_rounded : Icons.cloud_upload_outlined,
                  color: hasPhoto ? AppTheme.verdeOnline : AppTheme.grisTexto,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasPhoto ? 'Documento / Foto cargada' : 'Presiona para subir archivo',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: hasPhoto ? AppTheme.verdeOnline : AppTheme.negroTexto,
                        ),
                      ),
                      if (hasPhoto)
                        const Text(
                          'Pendiente de verificación',
                          style: TextStyle(fontSize: 11, color: AppTheme.grisTexto),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  IconData _getVehicleIcon(String type) {
    switch (type) {
      case 'motorcycle':
        return Icons.two_wheeler_rounded;
      case 'car':
        return Icons.directions_car_rounded;
      case 'bicycle':
        return Icons.pedal_bike_rounded;
      case 'truck':
        return Icons.local_shipping_rounded;
      case 'van':
        return Icons.airport_shuttle_rounded;
      default:
        return Icons.directions_car_rounded;
    }
  }

  Widget _buildModalTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? hintText,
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
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 15, color: AppTheme.negroTexto),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppTheme.grisTexto, size: 18),
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              filled: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModalDateField({
    required BuildContext context,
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

  Widget _buildModalPhotoUploadTile({
    required String label,
    required String? url,
    required VoidCallback onTap,
  }) {
    final hasPhoto = url != null && url.isNotEmpty;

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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.blanco,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: hasPhoto ? AppTheme.verdeOnline : const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Icon(
                  hasPhoto ? Icons.check_circle_rounded : Icons.cloud_upload_outlined,
                  color: hasPhoto ? AppTheme.verdeOnline : AppTheme.grisTexto,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasPhoto ? 'Documento / Foto cargada' : 'Presiona para subir archivo',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: hasPhoto ? AppTheme.verdeOnline : AppTheme.negroTexto,
                        ),
                      ),
                      if (hasPhoto)
                        const Text(
                          'Pendiente de verificación',
                          style: TextStyle(fontSize: 11, color: AppTheme.grisTexto),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
