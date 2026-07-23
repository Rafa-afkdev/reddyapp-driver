import 'package:equatable/equatable.dart';
import '../../../domain/entities/order_entity.dart';

abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<OrderEntity> pendingOrders;
  final List<OrderEntity> historyOrders;
  final bool isOnline;
  final String? selectedAddress;

  const OrdersLoaded({
    required this.pendingOrders,
    required this.historyOrders,
    required this.isOnline,
    this.selectedAddress,
  });

  OrdersLoaded copyWith({
    List<OrderEntity>? pendingOrders,
    List<OrderEntity>? historyOrders,
    bool? isOnline,
    String? selectedAddress,
    bool clearSelectedAddress = false,
  }) {
    return OrdersLoaded(
      pendingOrders: pendingOrders ?? this.pendingOrders,
      historyOrders: historyOrders ?? this.historyOrders,
      isOnline: isOnline ?? this.isOnline,
      selectedAddress: clearSelectedAddress ? null : (selectedAddress ?? this.selectedAddress),
    );
  }

  @override
  List<Object?> get props => [pendingOrders, historyOrders, isOnline, selectedAddress];
}

class OrdersError extends OrdersState {
  final String message;

  const OrdersError({required this.message});

  @override
  List<Object?> get props => [message];
}
