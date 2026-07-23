import '../../domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.status,
    required super.pickupAddress,
    required super.deliveryAddress,
    required super.customerName,
    required super.distance,
    required super.totalAmount,
    super.driverId,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    return OrderModel(
      id: id,
      status: map['status'] ?? 'pending',
      pickupAddress: map['pickupAddress'] ?? 'No especificado',
      deliveryAddress: map['deliveryAddress'] ?? 'No especificado',
      customerName: map['customerName'] ?? 'Cliente',
      distance: map['distance'] ?? '0.0 km',
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      driverId: map['driverId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
      'customerName': customerName,
      'distance': distance,
      'totalAmount': totalAmount,
      'driverId': driverId,
    };
  }
}
