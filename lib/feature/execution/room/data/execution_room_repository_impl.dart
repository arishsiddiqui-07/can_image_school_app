import 'package:can_image/core/error/exceptions.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../presentor/execution_room_repository.dart';
import 'execution_room_data_source.dart';
import 'execution_room_local_data_source.dart';

class ExecutionRoomRepositoryImpl implements ExecutionRoomRepository {
  final ExecutionRoomDataSource dataSource;
  final ExecutionRoomLocalDataSource localDataSource;
  const ExecutionRoomRepositoryImpl({
    required this.dataSource,
    required this.localDataSource,
  });

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalRoomsByRoomIDs(
    List<String> ids,
  ) {
    try {
      final response = localDataSource.getRoomsByRoomIDs(ids);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalWallsByWallIds(
    List<String> ids,
  ) {
    try {
      final response = localDataSource.getWallByWallIds(ids);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    try {
      await localDataSource.updateRoom(id: id, room: room);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Map<String, dynamic>> getLocalRoomByRoomId(String roomID) {
    try {
      final response = localDataSource.getRoomByRoomID(roomID);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(LocalDBFailure(e.message ?? "Local DB exception occured"));
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    try {
      final response = await dataSource.uploadImage(
        path: path,
        postData: postData,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data['message'] ?? e.message ?? 'Failed to Upload Image';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadLargeVideo({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    try {
      final response = await dataSource.uploadLargeVideo(
        path: path,
        postData: postData,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data['message'] ?? e.message ?? 'Failed to Upload Image';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadVideo({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    try {
      final response = await dataSource.uploadVideo(
        path: path,
        postData: postData,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data['message'] ?? e.message ?? 'Failed to Upload Image';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadRoomData({
    required Map<String, dynamic> roomData,
  }) async {
    try {
      final response = await dataSource.uploadRoomData(roomData: roomData);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data?['message'] ??
          e.message ??
          'Failed to Upload Room Data';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadRawRoomData({
    required Map<String, dynamic> roomData,
  }) async {
    try {
      final response = await dataSource.uploadRawRoomData(roomData: roomData);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data?['message'] ??
          e.message ??
          'Failed to Upload Room Data';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadWallData({
    required Map<String, dynamic> wallData,
  }) async {
    try {
      final response = await dataSource.uploadWallData(wallData: wallData);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data?['message'] ??
          e.message ??
          'Failed to Upload Wall Data';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
