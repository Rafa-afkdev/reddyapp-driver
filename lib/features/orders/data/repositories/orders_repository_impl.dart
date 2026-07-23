import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_datasource.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDataSource remoteDataSource;

  OrdersRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<OrderEntity>> getPendingOrders() {
    return remoteDataSource.getPendingOrders();
  }

  @override
  Stream<List<OrderEntity>> getDriverHistory(String driverId) {
    return remoteDataSource.getDriverHistory(driverId);
  }

  @override
  Future<void> acceptOrder(String orderId, String driverId) {
    return remoteDataSource.acceptOrder(orderId, driverId);
  }
}
