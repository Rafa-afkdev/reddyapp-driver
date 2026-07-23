import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../features/auth/data/datasources/auth_remote_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/domain/usecases/register_usecase.dart';
import '../features/auth/domain/usecases/update_profile_usecase.dart';
import '../features/auth/presentation/blocs/auth_bloc/auth_bloc.dart';

import '../features/orders/data/datasources/orders_remote_datasource.dart';
import '../features/orders/data/repositories/orders_repository_impl.dart';
import '../features/orders/domain/repositories/orders_repository.dart';
import '../features/orders/domain/usecases/get_pending_orders_usecase.dart';
import '../features/orders/domain/usecases/get_driver_history_usecase.dart';
import '../features/orders/domain/usecases/accept_order_usecase.dart';
import '../features/orders/presentation/blocs/orders_bloc/orders_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ── Capa de Presentación (BLoCs) ──────────────────────────────────────────
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      registerUseCase: sl(),
      updateProfileUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => OrdersBloc(
      getPendingOrdersUseCase: sl(),
      getDriverHistoryUseCase: sl(),
      acceptOrderUseCase: sl(),
    ),
  );

  // ── Capa de Dominio (Casos de Uso) ─────────────────────────────────────────
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));
  sl.registerLazySingleton(() => GetPendingOrdersUseCase(sl()));
  sl.registerLazySingleton(() => GetDriverHistoryUseCase(sl()));
  sl.registerLazySingleton(() => AcceptOrderUseCase(sl()));

  // ── Capa de Datos (Repositorio) ────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<OrdersRepository>(
    () => OrdersRepositoryImpl(remoteDataSource: sl()),
  );

  // ── Capa de Datos (DataSources) ────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<OrdersRemoteDataSource>(
    () => OrdersRemoteDataSourceImpl(client: sl()),
  );

  // ── Cliente HTTP Global ───────────────────────────────────────────────────
  sl.registerLazySingleton(() => http.Client());
}
