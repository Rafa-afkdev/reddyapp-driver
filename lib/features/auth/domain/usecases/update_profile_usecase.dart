import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class UpdateProfileUseCase {
  final AuthRepository repository;

  UpdateProfileUseCase(this.repository);

  Future<UserEntity> call({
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
    return repository.updateDriverProfile(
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
}
