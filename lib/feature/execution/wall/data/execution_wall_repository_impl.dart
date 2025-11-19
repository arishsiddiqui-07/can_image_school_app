import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/execution_wall_repository.dart';
import 'execution_wall_data_source.dart';
import 'execution_wall_local_data_source.dart';

class ExecutionWallRepositoryImpl implements ExecutionWallRepository {
  final ExecutionWallLocalDataSource localDataSource;
  final ExecutionWallDataSource dataSource;
  const ExecutionWallRepositoryImpl({
    required this.localDataSource,
    required this.dataSource,
  });

  @override
  Either<Failure, Map<String, dynamic>> getLocalWallById(String id) {
    try {
      final response = localDataSource.getWallById(id);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(
        LocalDBFailure(e.message ?? "Failed to get wall from Local DB"),
      );
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    try {
      final response = localDataSource.updateWall(id: id, wall: wall);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(LocalDBFailure(e.message ?? "Failed to update wall"));
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalPanelsByPanelIds(
    List<String> ids,
  ) {
    try {
      final response = localDataSource.getPanelByPanelIds(ids);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePanelLocally({
    required String id,
    required Map<String, dynamic> panel,
  }) async {
    try {
      await localDataSource.updatePanel(id: id, panel: panel);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Map<String, dynamic>> getLocalPanelById(String id) {
    try {
      final response = localDataSource.getPanelById(id);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(
        LocalDBFailure(e.message ?? "Failed to get wall from Local DB"),
      );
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
  Future<Either<Failure, Map<String, dynamic>>> uploadPanelData({
    required Map<String, dynamic> panelData,
  }) async {
    try {
      final response = await dataSource.uploadPanelData(panelData: panelData);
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
}
