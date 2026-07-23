import '../entities/order_entity.dart';

abstract class OrdersRepository {
  Stream<List<OrderEntity>> getPendingOrders();
  Stream<List<OrderEntity>> getDriverHistory(String driverId);
  Future<void> acceptOrder(String orderId, String driverId);
}
