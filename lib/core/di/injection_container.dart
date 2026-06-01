import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../utils/geolocation_service.dart';

// Auth feature
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_mock_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_actions.dart';
import '../../features/auth/domain/usecases/detect_country.dart';
import '../../features/auth/domain/usecases/send_otp.dart';
import '../../features/auth/domain/usecases/sign_in_providers.dart';
import '../../features/auth/domain/usecases/verify_otp.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/otp_bloc.dart';
import '../../features/auth/presentation/bloc/phone_input_bloc.dart';
import '../../features/auth/presentation/bloc/signup_bloc.dart';
import '../../features/auth/presentation/bloc/social_auth_bloc.dart';

// Salesman feature (used by Dealer)
import '../../features/salesman/data/datasources/salesman_remote_datasource.dart';
import '../../features/salesman/data/repositories/salesman_repository_impl.dart';
import '../../features/salesman/domain/repositories/salesman_repository.dart';
import '../../features/salesman/domain/usecases/salesman_usecases.dart';
import '../../features/salesman/presentation/bloc/add_salesman_bloc.dart';
import '../../features/salesman/presentation/bloc/manage_salesmen_bloc.dart';
import '../../features/salesman/presentation/bloc/salesman_quote_bloc.dart';

// Shared / Quote feature
import '../../shared/domain/repositories/quote_repository.dart';
import '../../shared/data/repositories/mock_quote_repository.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ===== External =====
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  // ===== Core services =====
  sl.registerLazySingleton<GeolocationService>(() => GeolocationServiceImpl());

  // ===== SHARED / QUOTE REPOSITORY =====
  sl.registerLazySingleton<QuoteRepository>(() => MockQuoteRepository());

  // ===== AUTH FEATURE =====
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthMockDataSource(geolocationService: sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(storage: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton(() => DetectCountry(sl()));
  sl.registerLazySingleton(() => SendOtp(sl()));
  sl.registerLazySingleton(() => VerifyOtp(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignInWithApple(sl()));
  sl.registerLazySingleton(() => SignInWithEmail(sl()));
  sl.registerLazySingleton(() => CompleteSignup(sl()));
  sl.registerLazySingleton(() => ResendOtp(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => Logout(sl()));

  sl.registerLazySingleton<AuthBloc>(() => AuthBloc(
        getCurrentUser: sl(),
        logoutUseCase: sl(),
      ));
  sl.registerFactory(() => PhoneInputBloc(
        detectCountry: sl(),
        sendOtp: sl(),
      ));
  sl.registerFactory(() => OtpBloc(
        verifyOtp: sl(),
        resendOtpUseCase: sl(),
      ));
  sl.registerFactory(() => SignupBloc(completeSignup: sl()));
  sl.registerFactory(() => SocialAuthBloc(
        signInWithGoogle: sl(),
        signInWithApple: sl(),
        signInWithEmail: sl(),
      ));

  // ===== SALESMAN FEATURE =====
  sl.registerLazySingleton<SalesmanRemoteDataSource>(
    () => SalesmanMockDataSource(),
  );
  sl.registerLazySingleton<SalesmanRepository>(
    () => SalesmanRepositoryImpl(remote: sl()),
  );
  sl.registerLazySingleton(() => GetSalesmen(sl()));
  sl.registerLazySingleton(() => AddSalesman(sl()));
  sl.registerLazySingleton(() => ToggleSalesmanStatus(sl()));
  sl.registerLazySingleton(() => RemoveSalesman(sl()));
  sl.registerLazySingleton(() => ResendInvitation(sl()));

  sl.registerFactory(() => ManageSalesmenBloc(
        getSalesmen: sl(),
        toggleStatus: sl(),
        removeSalesman: sl(),
        resendInvitation: sl(),
      ));
  sl.registerFactory(() => AddSalesmanBloc(addSalesman: sl()));
  sl.registerFactory(() => SalesmanQuoteBloc(quoteRepository: sl()));
}
