import 'package:campus_connect/features/auth/domain/failures/auth_failures.dart';
import 'package:campus_connect/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class ConfirmPasswordResetUsecase {
  final AuthRepository _repository;

  const ConfirmPasswordResetUsecase(this._repository);

  Future<Either<AuthFailures, Unit>> call({
    required String oobCode,
    required String newPassword,
  }) {
    return _repository.confirmPasswordReset(
      oobCode: oobCode,
      newPassword: newPassword,
    );
  }
}

