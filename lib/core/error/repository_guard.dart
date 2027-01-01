import 'package:campus_connect/core/error/failures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';

abstract final class RepositoryGuard {
  static Future<Either<F, T>> guardRepository<F extends Failures, T>(
    Future<T> Function() action, {
    required F Function(FirebaseException e) onFirebaseException,
    F Function(FirebaseAuthException e)? onFirebaseAuthException,
    required F Function(Object error) onUnexpectedError,
  }) async {
    try {
      final result = await action();
      return Right(result);
    } on F catch (failure) {
      return Left(failure);
    } on FirebaseAuthException catch (e) {
      if (onFirebaseAuthException != null) {
        return Left(onFirebaseAuthException(e));
      }
      return Left(onFirebaseException(e));
    } on FirebaseException catch (e) {
      return Left(onFirebaseException(e));
    } catch (e) {
      return Left(onUnexpectedError(e));
    }
  }
}
