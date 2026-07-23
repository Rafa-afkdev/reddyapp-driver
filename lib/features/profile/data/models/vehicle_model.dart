import '../../domain/entities/vehicle_entity.dart';

class VehicleModel extends VehicleEntity {
  const VehicleModel({
    required super.id,
    required super.driverId,
    required super.vehicleType,
    required super.make,
    required super.model,
    required super.year,
    required super.color,
    required super.licensePlate,
    super.insuranceProvider,
    super.insurancePolicyNumber,
    super.insuranceExpiryDate,
    super.vehicleRegistrationExpiry,
    super.vehiclePhotoUrl,
    super.licensePlatePhotoUrl,
    required super.isActive,
    required super.verifiedStatus,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      driverId: json['driver_id'] is int ? json['driver_id'] : int.parse(json['driver_id'].toString()),
      vehicleType: json['vehicle_type'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'] is int ? json['year'] : int.parse(json['year'].toString()),
      color: json['color'] ?? '',
      licensePlate: json['license_plate'] ?? '',
      insuranceProvider: json['insurance_provider'],
      insurancePolicyNumber: json['insurance_policy_number'],
      insuranceExpiryDate: json['insurance_expiry_date'],
      vehicleRegistrationExpiry: json['vehicle_registration_expiry'],
      vehiclePhotoUrl: json['vehicle_photo_url'],
      licensePlatePhotoUrl: json['license_plate_photo_url'],
      isActive: json['is_active'] is int ? json['is_active'] : int.parse(json['is_active'].toString()),
      verifiedStatus: json['verified_status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'vehicle_type': vehicleType,
      'make': make,
      'model': model,
      'year': year,
      'color': color,
      'license_plate': licensePlate,
      'insurance_provider': insuranceProvider,
      'insurance_policy_number': insurancePolicyNumber,
      'insurance_expiry_date': insuranceExpiryDate,
      'vehicle_registration_expiry': vehicleRegistrationExpiry,
      'vehicle_photo_url': vehiclePhotoUrl,
      'license_plate_photo_url': licensePlatePhotoUrl,
      'is_active': isActive,
      'verified_status': verifiedStatus,
    };
  }
}
