import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class SignUpRepository {
  Future<Either<Failure, Map<String, dynamic>>> signUp(
    Map<String, dynamic> signUpData,
  );
  Future<Either<Failure, Map<String, dynamic>>> updateSignUp(
    Map<String, dynamic> updateSignUpData,
  );
  Future<Either<Failure, Map<String, dynamic>>> uploadProfilePic({
    required String path,
  });
}
