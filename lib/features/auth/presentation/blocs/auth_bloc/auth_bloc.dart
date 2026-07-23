import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/login_usecase.dart';
import '../../../domain/usecases/logout_usecase.dart';
import '../../../domain/usecases/get_current_user_usecase.dart';
import '../../../domain/usecases/register_usecase.dart';
import '../../../domain/usecases/update_profile_usecase.dart';
import '../../../../profile/domain/entities/vehicle_entity.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final RegisterUseCase registerUseCase;
  final UpdateProfileUseCase updateProfileUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required this.registerUseCase,
    required this.updateProfileUseCase,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthProfileUpdateRequested>(_onAuthProfileUpdateRequested);
    on<AuthVehicleFetchRequested>(_onAuthVehicleFetchRequested);
    on<AuthVehicleUpdateRequested>(_onAuthVehicleUpdateRequested);
    on<AuthVehiclesListFetchRequested>(_onAuthVehiclesListFetchRequested);
    on<AuthVehicleActivateRequested>(_onAuthVehicleActivateRequested);
    on<AuthVehicleDeleteRequested>(_onAuthVehicleDeleteRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final user = await getCurrentUserUseCase();
      if (user != null) {
        VehicleEntity? vehicle;
        List<VehicleEntity>? vehicles;
        try {
          vehicle = await updateProfileUseCase.repository.getVehicle(user.uid);
          vehicles = await updateProfileUseCase.repository.getVehicles(user.uid);
        } catch (_) {}
        emit(Authenticated(user: user, vehicle: vehicle, vehicles: vehicles));
      } else {
        emit(Unauthenticated());
      }
    } catch (_) {
      emit(Unauthenticated());
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final normalizedEmail = event.email.trim().toLowerCase();
    // ── MODO PRUEBA / INVITADO ──────────────────────────────────────────
    if ((normalizedEmail == 'driver@reddy.com' || normalizedEmail == 'rafaeltestdriver@gmail.com') && event.password == '123456') {
      await Future.delayed(const Duration(seconds: 1));
      emit(Authenticated(
        user: UserEntity(
          uid: 'guest_driver_123',
          email: event.email,
          displayName: 'Conductor Reddy Invitado',
          phoneNumber: '+123456789',
        ),
      ));
      return;
    }

    try {
      final user = await loginUseCase(event.email, event.password);
      VehicleEntity? vehicle;
      List<VehicleEntity>? vehicles;
      try {
        vehicle = await updateProfileUseCase.repository.getVehicle(user.uid);
        vehicles = await updateProfileUseCase.repository.getVehicles(user.uid);
      } catch (_) {}
      emit(Authenticated(user: user, vehicle: vehicle, vehicles: vehicles));
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception:', '').trim();
      emit(AuthError(message: errorMessage));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await logoutUseCase();
      emit(Unauthenticated());
    } catch (e) {
      emit(Unauthenticated());
    }
  }

  Future<void> _onAuthRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await registerUseCase(
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        middleName: event.middleName,
        lastName: event.lastName,
        secondLastName: event.secondLastName,
        phone: event.phone,
        vehicleType: event.vehicleType,
        licensePlate: event.licensePlate,
        dni: event.dni,
        dateOfBirth: event.dateOfBirth,
        gender: event.gender,
        bloodType: event.bloodType,
        drivingLicenseNumber: event.drivingLicenseNumber,
        drivingLicenseCategory: event.drivingLicenseCategory,
        drivingLicenseExpiry: event.drivingLicenseExpiry,
        address: event.address,
        city: event.city,
        emergencyContactName: event.emergencyContactName,
        emergencyContactPhone: event.emergencyContactPhone,
        emergencyContactRelation: event.emergencyContactRelation,
      );
      emit(Authenticated(user: user));
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception:', '').trim();
      emit(AuthError(message: errorMessage));
    }
  }

  Future<void> _onAuthProfileUpdateRequested(
    AuthProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    emit(AuthLoading());
    try {
      final updatedUser = await updateProfileUseCase(
        id: event.id,
        name: event.name,
        email: event.email,
        phone: event.phone,
        firstName: event.firstName,
        middleName: event.middleName,
        lastName: event.lastName,
        secondLastName: event.secondLastName,
        vehicleType: event.vehicleType,
        licensePlate: event.licensePlate,
        dni: event.dni,
        dateOfBirth: event.dateOfBirth,
        gender: event.gender,
        bloodType: event.bloodType,
        drivingLicenseNumber: event.drivingLicenseNumber,
        drivingLicenseCategory: event.drivingLicenseCategory,
        drivingLicenseExpiry: event.drivingLicenseExpiry,
        address: event.address,
        city: event.city,
        emergencyContactName: event.emergencyContactName,
        emergencyContactPhone: event.emergencyContactPhone,
        emergencyContactRelation: event.emergencyContactRelation,
      );
      
      final currentVehicle = currentState is Authenticated ? currentState.vehicle : null;
      final currentVehicles = currentState is Authenticated ? currentState.vehicles : null;
      emit(Authenticated(user: updatedUser, vehicle: currentVehicle, vehicles: currentVehicles));
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception:', '').trim();
      emit(AuthError(message: errorMessage));
      if (currentState is Authenticated) {
        emit(currentState);
      }
    }
  }

  Future<void> _onAuthVehicleFetchRequested(
    AuthVehicleFetchRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is Authenticated) {
      emit(AuthLoading());
      try {
        final vehicle = await updateProfileUseCase.repository.getVehicle(event.userId);
        final vehicles = await updateProfileUseCase.repository.getVehicles(event.userId);
        emit(Authenticated(user: currentState.user, vehicle: vehicle, vehicles: vehicles));
      } catch (e) {
        final errorMessage = e.toString().replaceAll('Exception:', '').trim();
        emit(AuthError(message: errorMessage));
        emit(currentState);
      }
    }
  }

  Future<void> _onAuthVehicleUpdateRequested(
    AuthVehicleUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is Authenticated) {
      emit(AuthLoading());
      try {
        final vehicle = await updateProfileUseCase.repository.saveVehicle(
          vehicleId: event.vehicleId,
          userId: event.userId,
          vehicleType: event.vehicleType,
          make: event.make,
          model: event.model,
          year: event.year,
          color: event.color,
          licensePlate: event.licensePlate,
          insuranceProvider: event.insuranceProvider,
          insurancePolicyNumber: event.insurancePolicyNumber,
          insuranceExpiryDate: event.insuranceExpiryDate,
          vehicleRegistrationExpiry: event.vehicleRegistrationExpiry,
          vehiclePhotoUrl: event.vehiclePhotoUrl,
          licensePlatePhotoUrl: event.licensePlatePhotoUrl,
        );

        final vehicles = await updateProfileUseCase.repository.getVehicles(event.userId);

        final user = currentState.user;
        final updatedUser = UserEntity(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          phoneNumber: user.phoneNumber,
          firstName: user.firstName,
          middleName: user.middleName,
          lastName: user.lastName,
          secondLastName: user.secondLastName,
          vehicleType: event.vehicleType,
          licensePlate: event.licensePlate,
          dni: user.dni,
          dateOfBirth: user.dateOfBirth,
          gender: user.gender,
          bloodType: user.bloodType,
          drivingLicenseNumber: user.drivingLicenseNumber,
          drivingLicenseCategory: user.drivingLicenseCategory,
          drivingLicenseExpiry: user.drivingLicenseExpiry,
          address: user.address,
          city: user.city,
          emergencyContactName: user.emergencyContactName,
          emergencyContactPhone: user.emergencyContactPhone,
          emergencyContactRelation: user.emergencyContactRelation,
        );

        emit(Authenticated(user: updatedUser, vehicle: vehicle, vehicles: vehicles));
      } catch (e) {
        final errorMessage = e.toString().replaceAll('Exception:', '').trim();
        emit(AuthError(message: errorMessage));
        emit(currentState);
      }
    }
  }

  Future<void> _onAuthVehiclesListFetchRequested(
    AuthVehiclesListFetchRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is Authenticated) {
      emit(AuthLoading());
      try {
        final vehicles = await updateProfileUseCase.repository.getVehicles(event.userId);
        final vehicle = await updateProfileUseCase.repository.getVehicle(event.userId);
        emit(Authenticated(user: currentState.user, vehicle: vehicle, vehicles: vehicles));
      } catch (e) {
        final errorMessage = e.toString().replaceAll('Exception:', '').trim();
        emit(AuthError(message: errorMessage));
        emit(currentState);
      }
    }
  }

  Future<void> _onAuthVehicleActivateRequested(
    AuthVehicleActivateRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is Authenticated) {
      emit(AuthLoading());
      try {
        await updateProfileUseCase.repository.activateVehicle(event.userId, event.vehicleId);
        final vehicles = await updateProfileUseCase.repository.getVehicles(event.userId);
        final vehicle = await updateProfileUseCase.repository.getVehicle(event.userId);
        
        final user = currentState.user;
        final updatedUser = UserEntity(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          phoneNumber: user.phoneNumber,
          firstName: user.firstName,
          middleName: user.middleName,
          lastName: user.lastName,
          secondLastName: user.secondLastName,
          vehicleType: vehicle?.vehicleType,
          licensePlate: vehicle?.licensePlate,
          dni: user.dni,
          dateOfBirth: user.dateOfBirth,
          gender: user.gender,
          bloodType: user.bloodType,
          drivingLicenseNumber: user.drivingLicenseNumber,
          drivingLicenseCategory: user.drivingLicenseCategory,
          drivingLicenseExpiry: user.drivingLicenseExpiry,
          address: user.address,
          city: user.city,
          emergencyContactName: user.emergencyContactName,
          emergencyContactPhone: user.emergencyContactPhone,
          emergencyContactRelation: user.emergencyContactRelation,
        );

        emit(Authenticated(user: updatedUser, vehicle: vehicle, vehicles: vehicles));
      } catch (e) {
        final errorMessage = e.toString().replaceAll('Exception:', '').trim();
        emit(AuthError(message: errorMessage));
        emit(currentState);
      }
    }
  }

  Future<void> _onAuthVehicleDeleteRequested(
    AuthVehicleDeleteRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is Authenticated) {
      emit(AuthLoading());
      try {
        await updateProfileUseCase.repository.deleteVehicle(event.userId, event.vehicleId);
        final vehicles = await updateProfileUseCase.repository.getVehicles(event.userId);
        final vehicle = await updateProfileUseCase.repository.getVehicle(event.userId);
        
        final user = currentState.user;
        final updatedUser = UserEntity(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          phoneNumber: user.phoneNumber,
          firstName: user.firstName,
          middleName: user.middleName,
          lastName: user.lastName,
          secondLastName: user.secondLastName,
          vehicleType: vehicle?.vehicleType,
          licensePlate: vehicle?.licensePlate,
          dni: user.dni,
          dateOfBirth: user.dateOfBirth,
          gender: user.gender,
          bloodType: user.bloodType,
          drivingLicenseNumber: user.drivingLicenseNumber,
          drivingLicenseCategory: user.drivingLicenseCategory,
          drivingLicenseExpiry: user.drivingLicenseExpiry,
          address: user.address,
          city: user.city,
          emergencyContactName: user.emergencyContactName,
          emergencyContactPhone: user.emergencyContactPhone,
          emergencyContactRelation: user.emergencyContactRelation,
        );

        emit(Authenticated(user: updatedUser, vehicle: vehicle, vehicles: vehicles));
      } catch (e) {
        final errorMessage = e.toString().replaceAll('Exception:', '').trim();
        emit(AuthError(message: errorMessage));
        emit(currentState);
      }
    }
  }
}
