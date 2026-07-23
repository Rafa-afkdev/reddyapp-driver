import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String middleName;
  final String lastName;
  final String secondLastName;
  final String phone;
  final String vehicleType;
  final String licensePlate;
  final String dni;
  final String dateOfBirth;
  final String gender;
  final String bloodType;
  final String drivingLicenseNumber;
  final String drivingLicenseCategory;
  final String drivingLicenseExpiry;
  final String address;
  final String city;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String emergencyContactRelation;

  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.secondLastName,
    required this.phone,
    required this.vehicleType,
    required this.licensePlate,
    required this.dni,
    required this.dateOfBirth,
    required this.gender,
    required this.bloodType,
    required this.drivingLicenseNumber,
    required this.drivingLicenseCategory,
    required this.drivingLicenseExpiry,
    required this.address,
    required this.city,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.emergencyContactRelation,
  });

  @override
  List<Object?> get props => [
        email,
        password,
        firstName,
        middleName,
        lastName,
        secondLastName,
        phone,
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

class AuthProfileUpdateRequested extends AuthEvent {
  final String id;
  final String name;
  final String email;
  final String phone;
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

  const AuthProfileUpdateRequested({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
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
        id,
        name,
        email,
        phone,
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

class AuthVehicleFetchRequested extends AuthEvent {
  final String userId;
  const AuthVehicleFetchRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AuthVehicleUpdateRequested extends AuthEvent {
  final int? vehicleId;
  final String userId;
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

  const AuthVehicleUpdateRequested({
    this.vehicleId,
    required this.userId,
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
  });

  @override
  List<Object?> get props => [
        vehicleId,
        userId,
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
      ];
}

class AuthVehicleDeleteRequested extends AuthEvent {
  final String userId;
  final int vehicleId;
  const AuthVehicleDeleteRequested({required this.userId, required this.vehicleId});

  @override
  List<Object?> get props => [userId, vehicleId];
}

class AuthVehiclesListFetchRequested extends AuthEvent {
  final String userId;
  const AuthVehiclesListFetchRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AuthVehicleActivateRequested extends AuthEvent {
  final String userId;
  final int vehicleId;
  const AuthVehicleActivateRequested({required this.userId, required this.vehicleId});

  @override
  List<Object?> get props => [userId, vehicleId];
}
