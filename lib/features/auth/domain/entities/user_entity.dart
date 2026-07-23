import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final String? phoneNumber;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? secondLastName;
  final String? vehicleType;
  final String? licensePlate;
  final String? dni;
  final String? dateOfBirth;
  final String? gender;
  final String? bloodType;
  final String? drivingLicenseNumber;
  final String? drivingLicenseCategory;
  final String? drivingLicenseExpiry;
  final String? address;
  final String? city;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? emergencyContactRelation;

  const UserEntity({
    required this.uid,
    required this.email,
    this.displayName,
    this.phoneNumber,
    this.firstName,
    this.middleName,
    this.lastName,
    this.secondLastName,
    this.vehicleType,
    this.licensePlate,
    this.dni,
    this.dateOfBirth,
    this.gender,
    this.bloodType,
    this.drivingLicenseNumber,
    this.drivingLicenseCategory,
    this.drivingLicenseExpiry,
    this.address,
    this.city,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.emergencyContactRelation,
  });

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        phoneNumber,
        firstName,
        middleName,
        lastName,
        secondLastName,
        vehicleType,
        licensePlate,
        dni,
        dateOfBirth,
        gender,
        bloodType,
        drivingLicenseNumber,
        drivingLicenseCategory,
        drivingLicenseExpiry,
        address,
        city,
        emergencyContactName,
        emergencyContactPhone,
        emergencyContactRelation,
      ];
}
