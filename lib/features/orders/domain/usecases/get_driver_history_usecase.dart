import '../entities/order_entity.dart';
import '../repositories/orders_repository.dart';

class GetDriverHistoryUseCase {
  final OrdersRepository repository;

  GetDriverHistoryUseCase(this.repository);

  Stream<List<OrderEntity>> call(String driverId) {
    return repository.getDriverHistory(driverId);
  }
}
