import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/config/app_config.dart';
import '../models/user_model.dart';
import '../../../profile/data/models/vehicle_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Future<UserModel> registerDriver({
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
  Future<UserModel> updateDriverProfile({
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
  Future<VehicleModel?> getVehicle(String userId);
  Future<List<VehicleModel>> getVehicles(String userId);
  Future<void> activateVehicle(String userId, int vehicleId);
  Future<void> deleteVehicle(String userId, int vehicleId);
  Future<VehicleModel> saveVehicle({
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

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<UserModel> signInWithEmailAndPassword(String email, String password) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/login.php'),
        body: json.encode({
          'action': 'login',
          'email': email,
          'password': password,
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final userModel = UserModel.fromJson(jsonResponse['user']);
        
        // Guardar sesión de usuario de forma persistente
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_session', json.encode(userModel.toJson()));
        
        return userModel;
      } else {
        throw Exception(jsonResponse['message'] ?? 'Error de inicio de sesión');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_session');
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionStr = prefs.getString('user_session');
    if (sessionStr == null) return null;
    try {
      return UserModel.fromJson(json.decode(sessionStr));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserModel> registerDriver({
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
  }) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/register_user.php'),
        body: json.encode({
          'email': email,
          'password': password,
          'role': 'driver',
          'name': '$firstName $lastName'.trim(),
          'first_name': firstName,
          'middle_name': middleName,
          'last_name': lastName,
          'second_last_name': secondLastName,
          'phone': phone,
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
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if ((response.statusCode == 200 || response.statusCode == 201) && jsonResponse['success'] == true) {
        // Si el registro fue exitoso, iniciamos sesión de inmediato
        return await signInWithEmailAndPassword(email, password);
      } else {
        throw Exception(jsonResponse['message'] ?? 'Error al registrar el repartidor');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }

  @override
  Future<UserModel> updateDriverProfile({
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
  }) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/update_driver_profile.php'),
        body: json.encode({
          'id': id,
          'name': name,
          'email': email,
          'phone': phone,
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
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final userModel = UserModel.fromJson(jsonResponse['user']);
        
        // Actualizar sesión guardada
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_session', json.encode(userModel.toJson()));
        
        return userModel;
      } else {
        throw Exception(jsonResponse['message'] ?? 'Error al actualizar el perfil');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }

  @override
  Future<VehicleModel?> getVehicle(String userId) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/get_driver_vehicle.php'),
        body: json.encode({
          'user_id': userId,
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        if (jsonResponse['vehicle'] != null) {
          return VehicleModel.fromJson(jsonResponse['vehicle']);
        }
        return null;
      } else {
        throw Exception(jsonResponse['message'] ?? 'Error al obtener vehículo');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }

  @override
  Future<VehicleModel> saveVehicle({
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
  }) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/save_driver_vehicle.php'),
        body: json.encode({
          'user_id': userId,
          'vehicle_id': vehicleId,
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
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        return VehicleModel.fromJson(jsonResponse['vehicle']);
      } else {
        throw Exception(jsonResponse['message'] ?? 'Error al guardar vehículo');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }

  @override
  Future<List<VehicleModel>> getVehicles(String userId) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/get_driver_vehicles.php'),
        body: json.encode({
          'user_id': userId,
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final List<dynamic> list = jsonResponse['vehicles'] ?? [];
        return list.map((item) => VehicleModel.fromJson(item)).toList();
      } else {
        throw Exception(jsonResponse['message'] ?? 'Error al obtener vehículos');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }

  @override
  Future<void> activateVehicle(String userId, int vehicleId) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/activate_driver_vehicle.php'),
        body: json.encode({
          'user_id': userId,
          'vehicle_id': vehicleId,
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if (response.statusCode != 200 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Error al activar el vehículo');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }

  @override
  Future<void> deleteVehicle(String userId, int vehicleId) async {
    try {
      final response = await client.post(
        Uri.parse('${AppConfig.baseUrl}/delete_driver_vehicle.php'),
        body: json.encode({
          'user_id': userId,
          'vehicle_id': vehicleId,
        }),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final jsonResponse = json.decode(response.body);
      if (response.statusCode != 200 || jsonResponse['success'] != true) {
        throw Exception(jsonResponse['message'] ?? 'Error al eliminar el vehículo');
      }
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) {
        rethrow;
      }
      throw Exception('No se pudo conectar con el servidor: $e');
    }
  }
}
