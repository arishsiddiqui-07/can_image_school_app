import 'dart:convert';
import '../../../../config/dio/dio_config.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class SignUpDataSource {
  Future<Map<String, dynamic>> signUp(Map<String, dynamic> signUpData);
  Future<Map<String, dynamic>> updateSignUp(
    Map<String, dynamic> updateSignUpData,
  );
  Future<Map<String, dynamic>> uploadProfilePic({required String path});
}

class SignUpDataSourceImpl implements SignUpDataSource {
  final DioClient dioClient;
  SignUpDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> signUp(Map<String, dynamic> signUpData) async {
    var data = json.encode(signUpData);
    final response = await dioClient.dio.request(
      'MobileApp/RegisterPaster',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(response.data["message"] ?? "Failed to sign up");
      }
    } else {
      throw const ServerException('Failed to Signup');
    }
  }

  @override
  Future<Map<String, dynamic>> updateSignUp(
    Map<String, dynamic> updateSignUpData,
  ) async {
    var data = json.encode(updateSignUpData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdatePasterUid',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to update sign up",
        );
      }
    } else {
      throw const ServerException('Failed to update Signup');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadProfilePic({required String path}) async {
    Map<String, dynamic> formData = {
      'File': [
        await MultipartFile.fromFile(path, filename: path.split("/").last),
      ],
    };
    final Map<String, dynamic> postData = {"PasterUID": AppConst.deviceID};
    formData.addAll(postData);
    var data = FormData.fromMap(formData);
    final response = await dioClient.dio.request(
      'Upload/UplodProfilePic',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 201) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload profile image",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Profile Image');
    }
  }
}
