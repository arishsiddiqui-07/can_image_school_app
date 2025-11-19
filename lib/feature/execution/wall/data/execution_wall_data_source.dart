import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class ExecutionWallDataSource {
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadPanelData({
    required Map<String, dynamic> panelData,
  });
}

class ExecutionWallDataSourceImpl implements ExecutionWallDataSource {
  final DioClient dioClient;
  ExecutionWallDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    Map<String, dynamic> formData = {
      'File': [
        await MultipartFile.fromFile(path, filename: path.split("/").last),
      ],
    };
    formData.addAll(postData);
    var data = FormData.fromMap(formData);
    final response = await dioClient.dio.request(
      'Upload/UploadImages',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload image",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Image');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadPanelData({
    required Map<String, dynamic> panelData,
  }) async {
    var data = json.encode(panelData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdateExecutionPanels',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload room data",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Room Data');
    }
  }
}
