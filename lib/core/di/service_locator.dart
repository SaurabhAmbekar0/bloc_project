import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';
import '../storage/token_storage.dart';
import '../../features/auth/data/auth_remote_data_source.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/orders/data/orders_remote_data_source.dart';
import '../../features/orders/data/orders_repository_impl.dart';
import '../../features/orders/domain/orders_repository.dart';
import '../../features/orders/presentation/bloc/orders_bloc.dart';

final GetIt sl = GetIt.instance;

/// Registers every shared instance once at app start. The same [Dio]
/// (with the auth interceptor attached) is reused by both features so
/// there is exactly one interceptor handling tokens app-wide.
void setupServiceLocator() {
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());

  sl.registerLazySingleton<Dio>(() => buildDioClient(sl<TokenStorage>()));

  // Auth
  sl.registerLazySingleton(() => AuthRemoteDataSource(sl<Dio>()));
  sl.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      tokenStorage: sl<TokenStorage>(),
    ),
  );

  // Orders
  sl.registerLazySingleton(() => OrdersRemoteDataSource(sl<Dio>()));
  sl.registerLazySingleton<OrdersRepository>(
        () => OrdersRepositoryImpl(sl<OrdersRemoteDataSource>()),
  );

  // Fresh Bloc instance per screen visit.
  sl.registerFactory(() => OrdersBloc(sl<OrdersRepository>()));
}