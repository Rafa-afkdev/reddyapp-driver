import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.email,
    super.displayName,
    super.phoneNumber,
    super.firstName,
    super.middleName,
    super.lastName,
    super.secondLastName,
    super.vehicleType,
    super.licensePlate,
    super.dni,
    super.dateOfBirth,
    super.gender,
    super.bloodType,
    super.drivingLicenseNumber,
    super.drivingLicenseCategory,
    super.drivingLicenseExpiry,
    super.address,
    super.city,
    super.emergencyContactName,
    super.emergencyContactPhone,
    super.emergencyContactRelation,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? json['phone'] ?? '',
      firstName: json['first_name'] ?? '',
      middleName: json['middle_name'] ?? '',
      lastName: json['last_name'] ?? '',
      secondLastName: json['second_last_name'] ?? '',
      vehicleType: json['vehicle_type'] ?? '',
      licensePlate: json['license_plate'] ?? '',
      dni: json['dni'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      gender: json['gender'] ?? '',
      bloodType: json['blood_type'] ?? '',
      drivingLicenseNumber: json['driving_license_number'] ?? '',
      drivingLicenseCategory: json['driving_license_category'] ?? '',
      drivingLicenseExpiry: json['driving_license_expiry'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      emergencyContactName: json['emergency_contact_name'] ?? '',
      emergencyContactPhone: json['emergency_contact_phone'] ?? '',
      emergencyContactRelation: json['emergency_contact_relation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'first_name': firstName,
      'middle_name': middleName,
      'last_name': lastName,
      'second_last_name': secondLastName,
      'vehicle_type': vehicleType,
      'license_plate': licensePlate,
      'dni': dni,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'blood_type': bloodType,
      'driving_license_number': drivingLicenseNumber,
      'driving_license_category': drivingLicenseCategory,
      'driving_license_expiry': drivingLicenseExpiry,
      'address': address,
      'city': city,
      'emergency_contact_name': emergencyContactName,
      'emergency_contact_phone': emergencyContactPhone,
      'emergency_contact_relation': emergencyContactRelation,
    };
  }
}
