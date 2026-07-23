import 'package:equatable/equatable.dart';

class OrderEntity extends Equatable {
  final String id;
  final String status;
  final String pickupAddress;
  final String deliveryAddress;
  final String customerName;
  final String distance;
  final double totalAmount;
  final String? driverId;

  const OrderEntity({
    required this.id,
    required this.status,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.customerName,
    required this.distance,
    required this.totalAmount,
    this.driverId,
  });

  @override
  List<Object?> get props => [
        id,
        status,
        pickupAddress,
        deliveryAddress,
        customerName,
        distance,
        totalAmount,
        driverId,
      ];
}
