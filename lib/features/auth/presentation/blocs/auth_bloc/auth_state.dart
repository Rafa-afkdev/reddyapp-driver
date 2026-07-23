import 'package:equatable/equatable.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../../profile/domain/entities/vehicle_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserEntity user;
  final VehicleEntity? vehicle;
  final List<VehicleEntity>? vehicles;

  const Authenticated({required this.user, this.vehicle, this.vehicles});

  @override
  List<Object?> get props => [user, vehicle, vehicles];
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
