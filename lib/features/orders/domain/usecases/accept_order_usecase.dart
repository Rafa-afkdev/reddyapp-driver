import '../repositories/orders_repository.dart';

class AcceptOrderUseCase {
  final OrdersRepository repository;

  AcceptOrderUseCase(this.repository);

  Future<void> call(String orderId, String driverId) {
    return repository.acceptOrder(orderId, driverId);
  }
}
