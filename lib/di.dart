import 'package:get_it/get_it.dart';
import 'service/AuthService.dart';
import 'service/CompteService.dart';
import 'service/TransactionService.dart';
import 'core/api_service.dart';
import 'core/config.dart';

// New imports for clean architecture wiring
import 'data/repositories/auth_repository_impl.dart';
import 'domain/usecases/login_usecase.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/register_cubit.dart';
import 'domain/repositories/auth_repository.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Initialiser la configuration
  Config.initialize();

  // Existing services
  getIt.registerSingleton<AuthService>(AuthService());
  getIt.registerSingleton<CompteService>(CompteService());
  getIt.registerSingleton<TransactionService>(TransactionService());
  getIt.registerSingleton<ApiService>(ApiService());

  // Clean architecture dependencies (simple wiring)
  // register repository using existing AuthService
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt<AuthService>()));
  getIt.registerLazySingleton(() => LoginUseCase(getIt()));
  getIt.registerFactory(() => AuthBloc(loginUseCase: getIt()));
  // Register cubit for registration flows
  getIt.registerFactory(() => RegisterCubit(getIt()));
}
