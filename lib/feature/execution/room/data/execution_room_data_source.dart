import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class ExecutionRoomDataSource {
  Future<Map<String, dynamic>> uploadVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadLargeVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadRoomData({
    required Map<String, dynamic> roomData,
  });
  Future<Map<String, dynamic>> uploadRawRoomData({
    required Map<String, dynamic> roomData,
  });
  Future<Map<String, dynamic>> uploadWallData({
    required Map<String, dynamic> wallData,
  });
}

class ExecutionRoomDataSourceImpl implements ExecutionRoomDataSource {
  final DioClient dioClient;
  ExecutionRoomDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> uploadVideo({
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
      'Upload/UploadVideo',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload video",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Video');
    }
  }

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
  Future<Map<String, dynamic>> uploadLargeVideo({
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
      'Upload/UploadLargeFile',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload DXF File",
        );
      }
    } else {
      throw const ServerException('Failed to Upload DXF Fild');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadRoomData({
    required Map<String, dynamic> roomData,
  }) async {
    var data = json.encode(roomData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdateExecutionData',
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

  @override
  Future<Map<String, dynamic>> uploadRawRoomData({
    required Map<String, dynamic> roomData,
  }) async {
    var data = json.encode(roomData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdateExecutionRoomDetails',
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

  @override
  Future<Map<String, dynamic>> uploadWallData({
    required Map<String, dynamic> wallData,
  }) async {
    var data = json.encode(wallData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdateExecutionWalls',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload wall data",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Wall Data');
    }
  }
}
