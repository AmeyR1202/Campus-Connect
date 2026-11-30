import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:campus_connect/core/entities/user_entity.dart';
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
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AppleSignInUsecase _appleSignInUsecase;
  final ApplyEmailVerificationCodeUsecase _applyEmailVerificationCodeUsecase;
  final CheckEmailVerifiedUsecase _checkEmailVerifiedUsecase;
  final ConfirmPasswordResetUsecase _confirmPasswordResetUsecase;
  final DeleteAccountUsecase _deleteAccountUsecase;
  final GetCurrentUserUsecase _getCurrentUserUsecase;
  final GoogleSignInUsecase _googleSignInUsecase;
  final LogInUsecase _logInUsecase;
  final LogOutUsecase _logOutUsecase;
  final SendEmailVerificationUsecase _sendEmailVerificationUsecase;
  final SendPasswordResetEmailUsecase _sendPasswordResetEmailUsecase;
  final SignUpUsecase _signUpUsecase;
  final VerifyPasswordResetCodeUsecase _verifyPasswordResetCodeUsecase;
  final AuthRepository _authRepository;
  StreamSubscription<UserEntity?>? _authSubscription;

  AuthBloc({
    required this._appleSignInUsecase,
    required this._applyEmailVerificationCodeUsecase,
    required this._checkEmailVerifiedUsecase,
    required this._confirmPasswordResetUsecase,
    required this._deleteAccountUsecase,
    required this._getCurrentUserUsecase,
    required this._googleSignInUsecase,
    required this._logInUsecase,
    required this._logOutUsecase,
    required this._sendEmailVerificationUsecase,
    required this._sendPasswordResetEmailUsecase,
    required this._signUpUsecase,
    required this._verifyPasswordResetCodeUsecase,
    required this._authRepository,
  }) : super(const AuthState.initial()) {
    // 1. Splash Check
    on<AuthCheckRequested>(_onAuthCheckRequested);

    // 2. Forms with droppable to eliminate double taps
    on<LoginSubmitted>(_onLoginSubmitted, transformer: droppable());
    on<SignUpSubmitted>(_onSignUpSubmitted, transformer: droppable());
    on<GoogleSignInSubmitted>(
      _onGoogleSignInSubmitted,
      transformer: droppable(),
    );
    on<AppleSignInSubmitted>(_onAppleSignInSubmitted, transformer: droppable());
    // 3. Verification & Recovery
    on<SendEmailVerificationSubmitted>(_onSendEmailVerificationSubmitted);
    on<CheckEmailVerifiedSubmitted>(
      _onCheckEmailVerifiedSubmitted,
      transformer: droppable(),
    );
    on<SendPasswordResetSubmitted>(_onSendPasswordResetSubmitted);
    on<VerifyEmailCodeSubmitted>(
      _onVerifyEmailCodeSubmitted,
      transformer: droppable(),
    );
    on<VerifyPasswordResetCodeSubmitted>(
      _onVerifyPasswordResetCodeSubmitted,
      transformer: droppable(),
    );
    on<ConfirmPasswordResetSubmitted>(
      _onConfirmPasswordResetSubmitted,
      transformer: droppable(),
    );
    // 4. Session & Stream
    on<LogoutSubmitted>(_onLogoutSubmitted);
    on<AuthStateChanged>(_onAuthStateChanged);

    on<DeleteAccountSubmitted>(_onDeleteAccountSubmitted);

    // Subscribe to Firebase realtime stream
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      add(AuthEvent.authStateChanged(user));
    });
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _getCurrentUserUsecase();
    result.fold(
      (failure) => emit(const AuthState.unauthenticated()),
      (user) => _handleUserRouting(user, emit),
    );
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _logInUsecase(
      email: event.email,
      password: event.password,
    );
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (user) => _handleUserRouting(user, emit),
    );
  }

  Future<void> _onSignUpSubmitted(
    SignUpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _signUpUsecase(
      username: event.username,
      email: event.email,
      password: event.password,
    );
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (user) => _handleUserRouting(user, emit),
    );
  }

  Future<void> _onGoogleSignInSubmitted(
    GoogleSignInSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _googleSignInUsecase();
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (user) => _handleUserRouting(user, emit),
    );
  }

  Future<void> _onAppleSignInSubmitted(
    AppleSignInSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _appleSignInUsecase();
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (user) => _handleUserRouting(user, emit),
    );
  }

  Future<void> _onSendEmailVerificationSubmitted(
    SendEmailVerificationSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _sendEmailVerificationUsecase();
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (_) {},
    );
  }

  Future<void> _onCheckEmailVerifiedSubmitted(
    CheckEmailVerifiedSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final unverifiedUser = state.whenOrNull(unverified: (user) => user);
    if (unverifiedUser == null) return;

    emit(const AuthState.loading());
    final result = await _checkEmailVerifiedUsecase();
    result.fold((_) => emit(AuthState.unverified(unverifiedUser)), (
      isVerified,
    ) {
      if (isVerified) {
        emit(
          AuthState.authenticated(
            unverifiedUser.copyWith(isEmailVerified: true),
          ),
        );
      } else {
        emit(AuthState.unverified(unverifiedUser));
      }
    });
  }

  Future<void> _onSendPasswordResetSubmitted(
    SendPasswordResetSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _sendPasswordResetEmailUsecase(email: event.email);
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (_) => emit(const AuthState.unauthenticated()),
    );
  }

  Future<void> _onVerifyEmailCodeSubmitted(
    VerifyEmailCodeSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _applyEmailVerificationCodeUsecase(
      oobCode: event.oobCode,
    );
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (user) => emit(AuthState.emailVerified(user)),
    );
  }

  Future<void> _onVerifyPasswordResetCodeSubmitted(
    VerifyPasswordResetCodeSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _verifyPasswordResetCodeUsecase(
      oobCode: event.oobCode,
    );
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (email) => emit(
        AuthState.passwordResetCodeVerified(
          oobCode: event.oobCode,
          email: email,
        ),
      ),
    );
  }

  Future<void> _onConfirmPasswordResetSubmitted(
    ConfirmPasswordResetSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _confirmPasswordResetUsecase(
      oobCode: event.oobCode,
      newPassword: event.newPassword,
    );
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (_) => emit(AuthState.passwordResetSuccess(email: event.email)),
    );
  }

  Future<void> _onLogoutSubmitted(
    LogoutSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    await _logOutUsecase();
    emit(const AuthState.unauthenticated());
  }

  void _onAuthStateChanged(AuthStateChanged event, Emitter<AuthState> emit) {
    _handleUserRouting(event.user, emit);
  }

  void _handleUserRouting(UserEntity? user, Emitter<AuthState> emit) {
    if (user == null) {
      emit(const AuthState.unauthenticated());
    } else if (!user.isEmailVerified) {
      emit(AuthState.unverified(user));
    } else {
      emit(AuthState.authenticated(user));
    }
  }

  Future<void> _onDeleteAccountSubmitted(
    DeleteAccountSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _deleteAccountUsecase();
    result.fold(
      (failure) => emit(AuthState.failure(failure)),
      (_) => emit(const AuthState.unauthenticated()),
    );
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
