import '../entities/order_entity.dart';
import '../repositories/orders_repository.dart';

class GetPendingOrdersUseCase {
  final OrdersRepository repository;

  GetPendingOrdersUseCase(this.repository);

  Stream<List<OrderEntity>> call() {
    return repository.getPendingOrders();
  }
}
