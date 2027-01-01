import 'package:campus_connect/core/database/app_database.dart';
import 'package:campus_connect/core/database/daos/timetable_dao.dart';
import 'package:campus_connect/core/routes/app_router.dart';
import 'package:campus_connect/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:campus_connect/features/auth/data/datasources/firestore_user_datasource.dart';
import 'package:campus_connect/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:campus_connect/features/auth/domain/repositories/auth_repository.dart';
import 'package:campus_connect/features/auth/domain/usecases/apple_sign_in_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/apply_email_verification_code_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/check_email_verified_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/confirm_password_reset_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/google_sign_in_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/log_in_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/log_out_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/send_email_verification_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/send_password_reset_email_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:campus_connect/features/auth/domain/usecases/verify_password_reset_code_usecase.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/timetable/data/datasources/timetable_local_datasource.dart';
import 'package:campus_connect/features/timetable/data/datasources/timetable_remote_datasource.dart';
import 'package:campus_connect/features/timetable/data/repositories/timetable_repository_impl.dart';
import 'package:campus_connect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:campus_connect/features/timetable/domain/usecases/add_lecture_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/delete_lecture_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/sync_timetable_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/update_lecture_usecase.dart';
import 'package:campus_connect/features/timetable/domain/usecases/watch_lectures_usecase.dart';
import 'package:campus_connect/features/timetable/presentation/bloc/timetable_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  /// 01. FEATURE AUTH

  /// 1. External dependencies (Firebase & Social Auth SDKs)
  await GoogleSignIn.instance.initialize();

  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => GoogleSignIn.instance);

  sl.registerLazySingleton(() => AppRouter()); // Flutter Auto Router
  // 2. DataSources
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSourceImpl(sl(), sl()),
  );

  sl.registerLazySingleton<FirestoreUserDatasource>(
    () => FirestoreUserDatasourceImpl(sl()),
  );

  // 3. Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),

    /// LEARNED: forgot to give generic <AuthRepository> and app crashes with error
    /// "Object with type AuthRepository is not registered inside GetIt".
    /// As all the usecases request domain contract with AuthRepository
    /// Getit registers it under the concrete class AuthRepositoryImpl
    /// Critical Dependency Inversion Catch it is
    /// That is Dependency Inversion (the D in SOLID) in action:
    /// high-level use cases depend on the abstraction (AuthRepository),
    /// not the concrete implementation (AuthRepositoryImpl).
  );

  // 4. Usecases
  sl.registerLazySingleton(() => AppleSignInUsecase(sl()));
  sl.registerLazySingleton(() => ApplyEmailVerificationCodeUsecase(sl()));
  sl.registerLazySingleton(() => CheckEmailVerifiedUsecase(sl()));
  sl.registerLazySingleton(() => ConfirmPasswordResetUsecase(sl()));
  sl.registerLazySingleton(() => DeleteAccountUsecase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUsecase(sl()));
  sl.registerLazySingleton(() => GoogleSignInUsecase(sl()));
  sl.registerLazySingleton(() => LogInUsecase(sl()));
  sl.registerLazySingleton(() => LogOutUsecase(sl()));
  sl.registerLazySingleton(() => SendEmailVerificationUsecase(sl()));
  sl.registerLazySingleton(() => SendPasswordResetEmailUsecase(sl()));
  sl.registerLazySingleton(() => SignUpUsecase(sl()));
  sl.registerLazySingleton(() => VerifyPasswordResetCodeUsecase(sl()));

  // 5. Presentation
  sl.registerFactory(
    () => AuthBloc(
      appleSignInUsecase: sl(),
      applyEmailVerificationCodeUsecase: sl(),
      checkEmailVerifiedUsecase: sl(),
      confirmPasswordResetUsecase: sl(),
      deleteAccountUsecase: sl(),
      getCurrentUserUsecase: sl(),
      googleSignInUsecase: sl(),
      logInUsecase: sl(),
      logOutUsecase: sl(),
      sendEmailVerificationUsecase: sl(),
      sendPasswordResetEmailUsecase: sl(),
      signUpUsecase: sl(),
      verifyPasswordResetCodeUsecase: sl(),
      authRepository: sl(),
    ),
  );

  /// 02. FEATURE TIMETABLE

  /// 2.1 Core DB and DAO
  sl.registerLazySingleton(() => AppDatabase());
  sl.registerLazySingleton<TimetableDao>(() => sl<AppDatabase>().timetableDao);

  /// 2.2 Datasources
  sl.registerLazySingleton<TimetableLocalDatasource>(
    () => TimetableLocalDatasourceImpl(sl()),
  );

  sl.registerLazySingleton<TimetableRemoteDatasource>(
    () => TimetableRemoteDatasourceImpl(sl()),
  );

  /// 2.3 Repositories
  sl.registerLazySingleton<TimetableRepository>(
    () => TimetableRepositoryImpl(sl(), sl()),
  );

  /// 2.4 Bloc
  sl.registerFactory(
    () => TimetableBloc(
      addLectureUsecase: sl(),
      deleteLectureUsecase: sl(),
      syncTimetableUsecase: sl(),
      updateLectureUsecase: sl(),
      watchLecturesUsecase: sl(),
    ),
  );

  /// 2.5 Usecases
  sl.registerLazySingleton(() => WatchLecturesUsecase(sl()));
  sl.registerLazySingleton(() => AddLectureUsecase(sl()));
  sl.registerLazySingleton(() => UpdateLectureUsecase(sl()));
  sl.registerLazySingleton(() => DeleteLectureUsecase(sl()));
  sl.registerLazySingleton(() => SyncTimetableUsecase(sl()));

  /// LEARNED: registerLazySingleton vs registerFactory in GetIt
  /// 1. registerLazySingleton -> TimetableRepository / AppDatabase / UseCases:
  ///    - Creates ONE shared instance on first use and reuses it for the app's lifetime.
  ///    - Why: Repository & UseCases are stateless (extra copies waste memory);
  ///      AppDatabase holds ONE SQLite connection (extra instances cause Drift locks & duplicate connections).
  /// 2. registerFactory -> TimetableBloc:
  ///    - Creates a FRESH instance every time sl<TimetableBloc>() is called.
  ///    - Why (2 things break if a BLoC is a singleton):
  ///      a) Crash after close(): BlocProvider calls bloc.close() on screen dispose;
  ///         reopening with a closed singleton throws "Cannot add new events after calling close".
  ///      b) Stale user state on logout/login: BLoC holds mutable UI state (lectures, selectedDay, failure);
  ///         a factory gives a fresh initial state instead of leaking User A's lectures to User B.
}
