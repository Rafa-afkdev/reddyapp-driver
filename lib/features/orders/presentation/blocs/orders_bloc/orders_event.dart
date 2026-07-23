import 'package:equatable/equatable.dart';
import '../../../domain/entities/order_entity.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class OrdersLoadRequested extends OrdersEvent {
  final String driverId;

  const OrdersLoadRequested({required this.driverId});

  @override
  List<Object?> get props => [driverId];
}

class OrdersStreamUpdated extends OrdersEvent {
  final List<OrderEntity> pendingOrders;
  final List<OrderEntity> historyOrders;

  const OrdersStreamUpdated({
    required this.pendingOrders,
    required this.historyOrders,
  });

  @override
  List<Object?> get props => [pendingOrders, historyOrders];
}

class OrdersToggleOnlineRequested extends OrdersEvent {}

class OrdersAcceptRequested extends OrdersEvent {
  final String orderId;
  final String driverId;

  const OrdersAcceptRequested({required this.orderId, required this.driverId});

  @override
  List<Object?> get props => [orderId, driverId];
}

class OrdersAddressChanged extends OrdersEvent {
  final String? selectedAddress;

  const OrdersAddressChanged(this.selectedAddress);

  @override
  List<Object?> get props => [selectedAddress];
}
