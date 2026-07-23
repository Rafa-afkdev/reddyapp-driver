import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_bloc.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_event.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: AppTheme.fondoApp,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context, user),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsRow(),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Cuenta'),
                  _ProfileOption(
                    icon: Icons.person_outline_rounded,
                    label: 'Información Personal',
                    subtitle: 'Nombre, teléfono, correo',
                    onTap: () => Navigator.pushNamed(context, '/edit_profile'),
                  ),
                  _ProfileOption(
                    icon: Icons.description_outlined,
                    label: 'Documentos',
                    subtitle: 'Licencia, SOAT, Antecedentes',
                    onTap: () => Navigator.pushNamed(context, '/documents'),
                  ),
                  _ProfileOption(
                    icon: Icons.directions_car_outlined,
                    label: 'Mi Vehículo',
                    subtitle: _getVehicleSubtitle(user),
                    onTap: () => Navigator.pushNamed(context, '/my_vehicle'),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Configuración'),
                  _ProfileOption(
                    icon: Icons.notifications_none_rounded,
                    label: 'Notificaciones',
                    onTap: () {},
                  ),
                  _ProfileOption(
                    icon: Icons.language_rounded,
                    label: 'Idioma',
                    subtitle: 'Español',
                    onTap: () {},
                  ),
                  _ProfileOption(
                    icon: Icons.dark_mode_outlined,
                    label: 'Modo Oscuro',
                    trailing: Switch(
                      value: false,
                      onChanged: (v) {},
                      activeThumbColor: AppTheme.rojoPrimario,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Soporte'),
                  _ProfileOption(
                    icon: Icons.help_outline_rounded,
                    label: 'Centro de Ayuda',
                    onTap: () {},
                  ),
                  _ProfileOption(
                    icon: Icons.info_outline_rounded,
                    label: 'Términos y Condiciones',
                    onTap: () {},
                  ),
                  const SizedBox(height: 40),
                  _buildLogoutButton(context),
                  const SizedBox(height: 40),
                  const Center(
                    child: Text(
                      'Versión 1.0.2 (Beta)',
                      style: TextStyle(color: AppTheme.grisTexto, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserEntity? user) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: AppTheme.rojoPrimario,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.rojoPrimario, AppTheme.naranjaAccento],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: CircleAvatar(
                  radius: 80,
                  backgroundColor: Colors.white.withOpacity(0.1),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 45,
                            backgroundColor: AppTheme.grisFondoIcono,
                            child: Icon(Icons.person_rounded, size: 50, color: AppTheme.rojoPrimario),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppTheme.blanco,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                            ),
                            child: const Icon(Icons.edit_rounded, size: 16, color: AppTheme.rojoPrimario),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.email ?? 'Conductor Reddy',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'ID: RD-8892',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 20, offset: Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('4.9', 'Calificación', Icons.star_rounded, Colors.amber),
          _buildVerticalDivider(),
          _buildStatItem('1,240', 'Viajes', Icons.local_shipping_rounded, AppTheme.rojoPrimario),
          _buildVerticalDivider(),
          _buildStatItem('2.5', 'Años', Icons.timer_rounded, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.grisTexto)),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppTheme.grisBorde,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppTheme.grisTexto,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          context.read<AuthBloc>().add(AuthLogoutRequested());
          Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.rojoPrimario,
          side: const BorderSide(color: AppTheme.rojoPrimario, width: 1.5),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded),
            SizedBox(width: 10),
            Text('Cerrar sesión', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  String _getVehicleSubtitle(UserEntity? user) {
    if (user == null) return 'Ninguno registrado';
    final type = user.vehicleType;
    final plate = user.licensePlate;
    if ((type == null || type.isEmpty) && (plate == null || plate.isEmpty)) {
      return 'Ninguno registrado';
    }
    String typeLabel = '';
    switch (type) {
      case 'motorcycle':
        typeLabel = 'Motocicleta';
        break;
      case 'car':
        typeLabel = 'Automóvil';
        break;
      case 'bicycle':
        typeLabel = 'Bicicleta';
        break;
      case 'other':
        typeLabel = 'Otro';
        break;
      default:
        typeLabel = type ?? 'Vehículo';
    }
    if (plate != null && plate.isNotEmpty) {
      return '$typeLabel • $plate';
    }
    return typeLabel;
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _ProfileOption({
    required this.icon,
    required this.label,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.grisFondoIcono,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.negroTexto, size: 22),
        ),
        title: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.negroTexto),
        ),
        subtitle: subtitle != null
            ? Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppTheme.grisTexto))
            : null,
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.grisTexto),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
