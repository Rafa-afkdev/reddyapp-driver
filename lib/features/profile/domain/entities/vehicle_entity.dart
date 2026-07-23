import 'package:equatable/equatable.dart';

class VehicleEntity extends Equatable {
  final int id;
  final int driverId;
  final String vehicleType;
  final String make;
  final String model;
  final int year;
  final String color;
  final String licensePlate;
  final String? insuranceProvider;
  final String? insurancePolicyNumber;
  final String? insuranceExpiryDate;
  final String? vehicleRegistrationExpiry;
  final String? vehiclePhotoUrl;
  final String? licensePlatePhotoUrl;
  final int isActive;
  final String verifiedStatus;

  const VehicleEntity({
    required this.id,
    required this.driverId,
    required this.vehicleType,
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.licensePlate,
    this.insuranceProvider,
    this.insurancePolicyNumber,
    this.insuranceExpiryDate,
    this.vehicleRegistrationExpiry,
    this.vehiclePhotoUrl,
    this.licensePlatePhotoUrl,
    required this.isActive,
    required this.verifiedStatus,
  });

  @override
  List<Object?> get props => [
        id,
        driverId,
        vehicleType,
        make,
        model,
        year,
        color,
        licensePlate,
        insuranceProvider,
        insurancePolicyNumber,
        insuranceExpiryDate,
        vehicleRegistrationExpiry,
        vehiclePhotoUrl,
        licensePlatePhotoUrl,
        isActive,
        verifiedStatus,
      ];
}
