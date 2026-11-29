import 'package:campus_connect/core/entities/user_entity.dart';
import 'package:campus_connect/features/auth/domain/failures/auth_failures.dart';
import 'package:campus_connect/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class ApplyEmailVerificationCodeUsecase {
  final AuthRepository _repository;

  const ApplyEmailVerificationCodeUsecase(this._repository);

  Future<Either<AuthFailures, UserEntity?>> call({required String oobCode}) {
    return _repository.applyEmailVerificationCode(oobCode: oobCode);
  }
}

