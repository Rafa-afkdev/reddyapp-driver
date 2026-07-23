import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../profile/domain/entities/vehicle_entity.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserEntity> loginWithEmailAndPassword(String email, String password) {
    return remoteDataSource.signInWithEmailAndPassword(email, password);
  }

  @override
  Future<void> signOut() {
    return remoteDataSource.signOut();
  }

  @override
  Future<UserEntity?> getCurrentUser() {
    return remoteDataSource.getCurrentUser();
  }

  @override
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
  }) {
    return remoteDataSource.registerDriver(
      email: email,
      password: password,
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      secondLastName: secondLastName,
      phone: phone,
      vehicleType: vehicleType,
      licensePlate: licensePlate,
      dni: dni,
      dateOfBirth: dateOfBirth,
      gender: gender,
      bloodType: bloodType,
      drivingLicenseNumber: drivingLicenseNumber,
      drivingLicenseCategory: drivingLicenseCategory,
      drivingLicenseExpiry: drivingLicenseExpiry,
      address: address,
      city: city,
      emergencyContactName: emergencyContactName,
      emergencyContactPhone: emergencyContactPhone,
      emergencyContactRelation: emergencyContactRelation,
    );
  }

  @override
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
  }) {
    return remoteDataSource.updateDriverProfile(
      id: id,
      name: name,
      email: email,
      phone: phone,
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      secondLastName: secondLastName,
      vehicleType: vehicleType,
      licensePlate: licensePlate,
      dni: dni,
      dateOfBirth: dateOfBirth,
      gender: gender,
      bloodType: bloodType,
      drivingLicenseNumber: drivingLicenseNumber,
      drivingLicenseCategory: drivingLicenseCategory,
      drivingLicenseExpiry: drivingLicenseExpiry,
      address: address,
      city: city,
      emergencyContactName: emergencyContactName,
      emergencyContactPhone: emergencyContactPhone,
      emergencyContactRelation: emergencyContactRelation,
    );
  }

  @override
  Future<VehicleEntity?> getVehicle(String userId) {
    return remoteDataSource.getVehicle(userId);
  }

  @override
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
  }) {
    return remoteDataSource.saveVehicle(
      vehicleId: vehicleId,
      userId: userId,
      vehicleType: vehicleType,
      make: make,
      model: model,
      year: year,
      color: color,
      licensePlate: licensePlate,
      insuranceProvider: insuranceProvider,
      insurancePolicyNumber: insurancePolicyNumber,
      insuranceExpiryDate: insuranceExpiryDate,
      vehicleRegistrationExpiry: vehicleRegistrationExpiry,
      vehiclePhotoUrl: vehiclePhotoUrl,
      licensePlatePhotoUrl: licensePlatePhotoUrl,
    );
  }

  @override
  Future<List<VehicleEntity>> getVehicles(String userId) {
    return remoteDataSource.getVehicles(userId);
  }

  @override
  Future<void> activateVehicle(String userId, int vehicleId) {
    return remoteDataSource.activateVehicle(userId, vehicleId);
  }

  @override
  Future<void> deleteVehicle(String userId, int vehicleId) {
    return remoteDataSource.deleteVehicle(userId, vehicleId);
  }
}
