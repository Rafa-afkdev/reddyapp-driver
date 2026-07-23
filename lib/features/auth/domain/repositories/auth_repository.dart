import '../entities/user_entity.dart';
import '../../../profile/domain/entities/vehicle_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> loginWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<UserEntity?> getCurrentUser();
  Future<UserEntity> registerDriver({
    required String email,
    required String password,
    required String firstName,
    required String middleName,
    required String lastName,
    required String secondLastName,
    required String phone,
    required String vehicleType,
    required String licensePlate,
    required String dni,
    required String dateOfBirth,
    required String gender,
    required String bloodType,
    required String drivingLicenseNumber,
    required String drivingLicenseCategory,
    required String drivingLicenseExpiry,
    required String address,
    required String city,
    required String emergencyContactName,
    required String emergencyContactPhone,
    required String emergencyContactRelation,
  });
  Future<UserEntity> updateDriverProfile({
    required String id,
    required String name,
    required String email,
    required String phone,
    String? firstName,
    String? middleName,
    String? lastName,
    String? secondLastName,
    String? vehicleType,
    String? licensePlate,
    String? dni,
    String? dateOfBirth,
    String? gender,
    String? bloodType,
    String? drivingLicenseNumber,
    String? drivingLicenseCategory,
    String? drivingLicenseExpiry,
    String? address,
    String? city,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelation,
  });
  Future<VehicleEntity?> getVehicle(String userId);
  Future<List<VehicleEntity>> getVehicles(String userId);
  Future<void> activateVehicle(String userId, int vehicleId);
  Future<void> deleteVehicle(String userId, int vehicleId);
  Future<VehicleEntity> saveVehicle({
    int? vehicleId,
    required String userId,
    required String vehicleType,
    required String make,
    required String model,
    required int year,
    required String color,
    required String licensePlate,
    String? insuranceProvider,
    String? insurancePolicyNumber,
    String? insuranceExpiryDate,
    String? vehicleRegistrationExpiry,
    String? vehiclePhotoUrl,
    String? licensePlatePhotoUrl,
  });
}
