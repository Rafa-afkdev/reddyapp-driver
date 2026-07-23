import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_bloc.dart';
import '../../../auth/presentation/blocs/auth_bloc/auth_state.dart';
import '../../../profile/presentation/pages/profile_page.dart';

import 'package:reddy_mobile_drivers/features/orders/presentation/pages/delivery_map_page.dart';
import 'package:reddy_mobile_drivers/features/orders/domain/entities/order_entity.dart';
import 'package:reddy_mobile_drivers/features/orders/presentation/blocs/orders_bloc/orders_bloc.dart';
import 'package:reddy_mobile_drivers/features/orders/presentation/blocs/orders_bloc/orders_event.dart';
import 'package:reddy_mobile_drivers/features/orders/presentation/blocs/orders_bloc/orders_state.dart';

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    final driverId = authState is Authenticated ? authState.user.uid : 'guest_driver_123';
    context.read<OrdersBloc>().add(OrdersLoadRequested(driverId: driverId));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVehicleStatus();
    });
  }

  void _checkVehicleStatus() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final user = authState.user;
      final vehicle = authState.vehicle;
      final hasNoVehicle = (user.licensePlate == null || user.licensePlate!.isEmpty) && (vehicle == null);
      if (hasNoVehicle) {
        _showRegisterVehicleAlert(context, user);
      }
    }
  }

  void _showRegisterVehicleAlert(BuildContext context, UserEntity user) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: AppTheme.rojoPrimario, size: 28),
              SizedBox(width: 8),
              Text(
                'Registrar Vehículo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.negroTexto),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'No tienes un vehículo registrado. ¿Deseas registrar tu vehículo ahora para comenzar a recibir pedidos y operar?',
                style: TextStyle(color: AppTheme.grisTexto, fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/my_vehicle');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.rojoPrimario,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 48),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Sí, registrar ahora',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Más tarde',
                  style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        if (state is OrdersLoading || state is OrdersInitial) {
          return const Scaffold(
            backgroundColor: AppTheme.fondoApp,
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.rojoPrimario),
            ),
          );
        }

        if (state is OrdersError) {
          return Scaffold(
            backgroundColor: AppTheme.fondoApp,
            body: Center(
              child: Text(
                'Error: ${state.message}',
                style: const TextStyle(color: AppTheme.rojoPrimario),
              ),
            ),
          );
        }

        if (state is OrdersLoaded) {
          final pages = [
            _HomeDashboard(
              isOnline: state.isOnline,
              onToggleOnline: () => context.read<OrdersBloc>().add(OrdersToggleOnlineRequested()),
              pendingOrders: state.pendingOrders,
              selectedAddress: state.selectedAddress,
              onAddressChanged: (addr) => context.read<OrdersBloc>().add(OrdersAddressChanged(addr)),
              user: user,
            ),
            _OrdersPage(
              historyOrders: state.historyOrders,
              onAddressChanged: (addr) => context.read<OrdersBloc>().add(OrdersAddressChanged(addr)),
            ),
            _EarningsPage(historyOrders: state.historyOrders),
            const ProfilePage(),
          ];

          return Scaffold(
            backgroundColor: AppTheme.fondoApp,
            body: IndexedStack(index: _currentIndex, children: pages),
            bottomNavigationBar: _buildBottomNav(),
          );
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.blanco,
        boxShadow: [
          BoxShadow(color: Color(0x12000000), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Inicio', index: 0, current: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
              _NavItem(icon: Icons.receipt_long_rounded, label: 'Pedidos', index: 1, current: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
              _NavItem(icon: Icons.account_balance_wallet_rounded, label: 'Ganancias', index: 2, current: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
              _NavItem(icon: Icons.person_rounded, label: 'Perfil', index: 3, current: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bottom Nav Item ──────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int current;
  final ValueChanged<int> onTap;

  const _NavItem({required this.icon, required this.label, required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.rojoPrimario.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: isActive ? AppTheme.rojoPrimario : AppTheme.grisTexto),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
                color: isActive ? AppTheme.rojoPrimario : AppTheme.grisTexto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Home Dashboard ───────────────────────────────────────────────────────────

class _HomeDashboard extends StatelessWidget {
  final bool isOnline;
  final VoidCallback onToggleOnline;
  final List<OrderEntity> pendingOrders;
  final String? selectedAddress;
  final ValueChanged<String?> onAddressChanged;
  final UserEntity? user;

  const _HomeDashboard({
    required this.isOnline,
    required this.onToggleOnline,
    required this.pendingOrders,
    this.selectedAddress,
    required this.onAddressChanged,
    this.user,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(user)),
          SliverToBoxAdapter(child: _buildStatusCard()),
          SliverToBoxAdapter(child: _buildStatsRow()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeliveryMapPage(initialAddress: selectedAddress),
                    ),
                  );
                  if (result != null && result is String) {
                    onAddressChanged(result);
                  }
                },
                icon: Icon(selectedAddress != null ? Icons.location_on_rounded : Icons.add_location_alt_rounded),
                label: Text(
                  selectedAddress ?? 'Configurar Nuevo Destino de Reparto',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.blanco,
                  foregroundColor: AppTheme.rojoPrimario,
                  side: const BorderSide(color: AppTheme.rojoPrimario),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: const Text('Pedidos disponibles',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
            ),
          ),
          _buildPendingOrdersList(),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildPendingOrdersList() {
    if (pendingOrders.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Text('No hay pedidos disponibles por ahora', style: TextStyle(color: AppTheme.grisTexto)),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (ctx, i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: _OrderCard(
            order: pendingOrders[i],
            onAddressSelected: onAddressChanged,
          ),
        ),
        childCount: pendingOrders.length,
      ),
    );
  }

  Widget _buildHeader(UserEntity? user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('¡Hola, conductor! 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
                const SizedBox(height: 4),
                Text(user?.phoneNumber ?? 'Driver', style: const TextStyle(fontSize: 14, color: AppTheme.grisTexto)),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.rojoPrimario.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_shipping_rounded, color: AppTheme.rojoPrimario, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isOnline
              ? [AppTheme.verdeOnline, const Color(0xFF28A745)]
              : [AppTheme.grisTexto, const Color(0xFF6C757D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isOnline ? AppTheme.verdeOnline : AppTheme.grisTexto).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOnline ? 'Estás en línea' : 'Estás fuera de línea',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  isOnline ? 'Listo para recibir pedidos' : 'Activa tu estado para comenzar',
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onToggleOnline,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 60,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 300),
                alignment: isOnline ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          _StatCard(label: 'Hoy', value: 'Bs. 47.25', icon: Icons.today_rounded, color: AppTheme.rojoPrimario),
          SizedBox(width: 12),
          _StatCard(label: 'Esta semana', value: 'Bs. 213.80', icon: Icons.calendar_month_rounded, color: AppTheme.naranjaAccento),
          SizedBox(width: 12),
          _StatCard(label: 'Completados', value: '12', icon: Icons.check_circle_rounded, color: AppTheme.verdeOnline),
        ],
      ),
    );
  }
}

// ── Stat Card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.blanco,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.grisTexto)),
          ],
        ),
      ),
    );
  }
}

// ── Order Card ───────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  final ValueChanged<String?> onAddressSelected;

  const _OrderCard({required this.order, required this.onAddressSelected});

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final amount = order.totalAmount;
    
    // Mapeo de colores segun estado
    Color statusColor = AppTheme.amarilloAlerta;
    String statusLabel = 'Pendiente';
    
    if (status == 'accepted') {
      statusColor = AppTheme.naranjaAccento;
      statusLabel = 'En camino';
    } else if (status == 'completed') {
      statusColor = AppTheme.verdeOnline;
      statusLabel = 'Completado';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('#${order.id.substring(0, 6).toUpperCase()}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _LocationRow(icon: Icons.radio_button_checked, color: AppTheme.rojoPrimario, text: order.pickupAddress),
          const SizedBox(height: 6),
          InkWell(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DeliveryMapPage(initialAddress: order.deliveryAddress),
                ),
              );
              if (result != null && result is String) {
                onAddressSelected(result);
              } else {
                onAddressSelected(order.deliveryAddress);
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _LocationRow(
                icon: Icons.location_on_rounded, 
                color: AppTheme.verdeOnline, 
                text: order.deliveryAddress,
                isActionable: true,
              ),
            ),
          ),
          const Divider(height: 20, color: AppTheme.grisBorde),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: AppTheme.grisTexto),
              const SizedBox(width: 6),
              Text(order.customerName, style: const TextStyle(fontSize: 13, color: AppTheme.grisTexto)),
              const Spacer(),
              const Icon(Icons.route_rounded, size: 16, color: AppTheme.grisTexto),
              const SizedBox(width: 4),
              Text(order.distance, style: const TextStyle(fontSize: 13, color: AppTheme.grisTexto)),
              const SizedBox(width: 12),
              Text('Bs. ${amount.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
            ],
          ),
          if (status == 'pending') ...[
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                final authState = context.read<AuthBloc>().state;
                final driverId = authState is Authenticated ? authState.user.uid : 'guest_driver_123';
                
                context.read<OrdersBloc>().add(
                  OrdersAcceptRequested(orderId: order.id, driverId: driverId),
                );
                onAddressSelected(order.deliveryAddress);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.rojoPrimario,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('Aceptar pedido', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final bool isActionable;

  const _LocationRow({
    required this.icon, 
    required this.color, 
    required this.text,
    this.isActionable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text, 
            style: TextStyle(
              fontSize: 13, 
              color: AppTheme.negroTexto,
              decoration: isActionable ? TextDecoration.underline : null,
            ), 
            overflow: TextOverflow.ellipsis
          )
        ),
        if (isActionable)
          const Icon(Icons.map_rounded, size: 14, color: AppTheme.grisTexto),
      ],
    );
  }
}

// ── Orders Page ──────────────────────────────────────────────────────────────

class _OrdersPage extends StatelessWidget {
  final List<OrderEntity> historyOrders;
  final ValueChanged<String?> onAddressChanged;

  const _OrdersPage({required this.historyOrders, required this.onAddressChanged});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Text('Mis Pedidos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
          ),
          Expanded(
            child: historyOrders.isEmpty
                ? const Center(
                    child: Text('Aún no tienes pedidos registrados', style: TextStyle(color: AppTheme.grisTexto)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: historyOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) => _OrderCard(
                      order: historyOrders[i],
                      onAddressSelected: onAddressChanged,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Earnings Page ────────────────────────────────────────────────────────────

class _EarningsPage extends StatelessWidget {
  final List<OrderEntity> historyOrders;

  const _EarningsPage({required this.historyOrders});

  @override
  Widget build(BuildContext context) {
    double total = 0;
    int count = 0;
    
    for (var order in historyOrders) {
      if (order.status == 'completed') {
        total += order.totalAmount;
        count++;
      }
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ganancias', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.rojoPrimario, AppTheme.naranjaAccento],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppTheme.rojoPrimario.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ganancias totales', style: TextStyle(fontSize: 14, color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text('Bs. ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('$count pedidos completados', style: const TextStyle(fontSize: 13, color: Colors.white60)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Resumen', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
            const SizedBox(height: 12),
            _EarningRow(label: 'Total Acumulado', value: 'Bs. ${total.toStringAsFixed(2)}'),
            _EarningRow(label: 'Pedidos Realizados', value: '$count'),
          ],
        ),
      ),
    );
  }
}

class _EarningRow extends StatelessWidget {
  final String label;
  final String value;

  const _EarningRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: AppTheme.grisTexto)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.negroTexto)),
        ],
      ),
    );
  }
}
