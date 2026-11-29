import 'package:campus_connect/features/auth/domain/failures/auth_failures.dart';
import 'package:campus_connect/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class VerifyPasswordResetCodeUsecase {
  final AuthRepository _repository;

  const VerifyPasswordResetCodeUsecase(this._repository);

  Future<Either<AuthFailures, String>> call({required String oobCode}) {
    return _repository.verifyPasswordResetCode(oobCode: oobCode);
  }
}

