import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../network/api_service.dart';
import '../services/navigation_service.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/sources/auth_remote_source.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/data/sources/dashboard_remote_source.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/data/sources/profile_remote_source.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/scan/data/repositories/scan_repository_impl.dart';
import '../../features/scan/data/sources/scan_remote_source.dart';
import '../../features/scan/domain/repositories/scan_repository.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  sl.registerLazySingleton<http.Client>(() => http.Client());

  sl.registerLazySingleton<ApiService>(
    () => ApiService(client: sl<http.Client>()),
  );
  sl.registerLazySingleton<NavigationService>(() => NavigationService());

  sl.registerLazySingleton<AuthRemoteSource>(
    () => AuthRemoteSource(apiService: sl<ApiService>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteSource: sl<AuthRemoteSource>()),
  );

  sl.registerLazySingleton<DashboardRemoteSource>(
    () => DashboardRemoteSource(apiService: sl<ApiService>()),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(remoteSource: sl<DashboardRemoteSource>()),
  );

  sl.registerLazySingleton<ProfileRemoteSource>(
    () => ProfileRemoteSource(apiService: sl<ApiService>()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(remoteSource: sl<ProfileRemoteSource>()),
  );

  sl.registerLazySingleton<ScanRemoteSource>(
    () => ScanRemoteSource(apiService: sl<ApiService>()),
  );
  sl.registerLazySingleton<ScanRepository>(
    () => ScanRepositoryImpl(remoteSource: sl<ScanRemoteSource>()),
  );
}
