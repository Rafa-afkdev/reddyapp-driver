import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/config/app_config.dart';
import '../models/order_model.dart';

abstract class OrdersRemoteDataSource {
  Stream<List<OrderModel>> getPendingOrders();
  Stream<List<OrderModel>> getDriverHistory(String driverId);
  Future<void> acceptOrder(String orderId, String driverId);
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  final http.Client client;

  // Listas locales para simular el comportamiento interactivo en modo prueba (sin Firebase)
  static final List<OrderModel> _mockOrders = [
    const OrderModel(
      id: 'order_1',
      status: 'pending',
      pickupAddress: 'Av. Las Américas #123, Zona Central',
      deliveryAddress: 'Calle Muñecas #456, Sopocachi',
      customerName: 'Juan Pérez',
      distance: '2.5 km',
      totalAmount: 25.50,
    ),
    const OrderModel(
      id: 'order_2',
      status: 'pending',
      pickupAddress: 'Calle Calacoto #789, Zona Sur',
      deliveryAddress: 'Av. Arce #1012, San Jorge',
      customerName: 'María Gomez',
      distance: '5.8 km',
      totalAmount: 42.00,
    ),
    const OrderModel(
      id: 'order_3',
      status: 'completed',
      pickupAddress: 'Av. Busch #555, Miraflores',
      deliveryAddress: 'Calle Comercio #888, Centro',
      customerName: 'Carlos Choque',
      distance: '3.2 km',
      totalAmount: 18.00,
      driverId: 'guest_driver_123',
    ),
  ];

  static final _pendingController = StreamController<List<OrderModel>>.broadcast();
  static final _historyController = StreamController<List<OrderModel>>.broadcast();

  OrdersRemoteDataSourceImpl({required this.client}) {
    _emitMockUpdates();
  }

  void _emitMockUpdates() {
    final pending = _mockOrders.where((o) => o.status == 'pending').toList();
    final history = _mockOrders.where((o) => o.driverId == 'guest_driver_123' || o.status == 'accepted').toList();
    _pendingController.add(pending);
    _historyController.add(history);
  }

  @override
  Stream<List<OrderModel>> getPendingOrders() {
    final controller = StreamController<List<OrderModel>>();
    _getPendingOrdersAsync(controller);
    return controller.stream;
  }

  void _getPendingOrdersAsync(StreamController<List<OrderModel>> controller) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionStr = prefs.getString('user_session');
    final isGuest = sessionStr == null || json.decode(sessionStr)['uid'] == 'guest_driver_123';

    if (isGuest) {
      final pending = _mockOrders.where((o) => o.status == 'pending').toList();
      controller.add(pending);
      
      final sub = _pendingController.stream.listen((data) {
        if (!controller.isClosed) controller.add(data);
      });
      
      controller.onCancel = () {
        sub.cancel();
        controller.close();
      };
    } else {
      Timer? timer;
      
      void fetchData() async {
        try {
          final response = await client.get(Uri.parse('${AppConfig.baseUrl}/orders_api.php?action=pending')).timeout(const Duration(seconds: 10));
          if (response.statusCode == 200) {
            final List jsonList = json.decode(response.body);
            final orders = jsonList.map((x) => OrderModel.fromMap(x['id']?.toString() ?? '', x)).toList();
            if (!controller.isClosed) {
              controller.add(orders);
            }
          } else {
            throw Exception('Error del servidor: ${response.statusCode}');
          }
        } catch (e) {
          if (!controller.isClosed) {
            controller.addError(e);
          }
        }
      }

      fetchData();
      timer = Timer.periodic(const Duration(seconds: 10), (_) => fetchData());

      controller.onCancel = () {
        timer?.cancel();
        controller.close();
      };
    }
  }

  @override
  Stream<List<OrderModel>> getDriverHistory(String driverId) {
    final controller = StreamController<List<OrderModel>>();
    _getDriverHistoryAsync(controller, driverId);
    return controller.stream;
  }

  void _getDriverHistoryAsync(StreamController<List<OrderModel>> controller, String driverId) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionStr = prefs.getString('user_session');
    final isGuest = sessionStr == null || json.decode(sessionStr)['uid'] == 'guest_driver_123';

    if (isGuest) {
      final history = _mockOrders.where((o) => o.driverId == driverId || o.status == 'accepted').toList();
      controller.add(history);
      
      final sub = _historyController.stream.listen((data) {
        if (!controller.isClosed) controller.add(data);
      });
      
      controller.onCancel = () {
        sub.cancel();
        controller.close();
      };
    } else {
      Timer? timer;
      
      void fetchData() async {
        try {
          final response = await client.get(Uri.parse('${AppConfig.baseUrl}/orders_api.php?action=history&driver_id=$driverId')).timeout(const Duration(seconds: 10));
          if (response.statusCode == 200) {
            final List jsonList = json.decode(response.body);
            final orders = jsonList.map((x) => OrderModel.fromMap(x['id']?.toString() ?? '', x)).toList();
            if (!controller.isClosed) {
              controller.add(orders);
            }
          } else {
            throw Exception('Error del servidor: ${response.statusCode}');
          }
        } catch (e) {
          if (!controller.isClosed) {
            controller.addError(e);
          }
        }
      }

      fetchData();
      timer = Timer.periodic(const Duration(seconds: 10), (_) => fetchData());

      controller.onCancel = () {
        timer?.cancel();
        controller.close();
      };
    }
  }

  @override
  Future<void> acceptOrder(String orderId, String driverId) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionStr = prefs.getString('user_session');
    final isGuest = sessionStr == null || json.decode(sessionStr)['uid'] == 'guest_driver_123';

    if (isGuest) {
      final index = _mockOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        final order = _mockOrders[index];
        _mockOrders[index] = OrderModel(
          id: order.id,
          status: 'accepted',
          pickupAddress: order.pickupAddress,
          deliveryAddress: order.deliveryAddress,
          customerName: order.customerName,
          distance: order.distance,
          totalAmount: order.totalAmount,
          driverId: driverId,
        );
        _emitMockUpdates();
      }
      return;
    }

    final response = await client.post(
      Uri.parse('${AppConfig.baseUrl}/orders_api.php'),
      body: json.encode({
        'action': 'accept_order',
        'order_id': orderId,
        'driver_id': driverId,
      }),
      headers: {'Content-Type': 'application/json'},
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('No se pudo aceptar el pedido');
    }
  }
}
