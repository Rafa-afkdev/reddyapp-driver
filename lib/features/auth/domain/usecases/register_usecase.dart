import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<UserEntity> call({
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
    return repository.registerDriver(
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
}
