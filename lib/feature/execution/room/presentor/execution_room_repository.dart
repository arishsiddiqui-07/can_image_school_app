import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ExecutionRoomRepository {
  Future<Either<Failure, Map<String, dynamic>>> uploadVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadLargeVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadRoomData({
    required Map<String, dynamic> roomData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadRawRoomData({
    required Map<String, dynamic> roomData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadWallData({
    required Map<String, dynamic> wallData,
  });
  Either<Failure, Map<String, dynamic>> getLocalRoomByRoomId(String roomID);
  Either<Failure, List<Map<String, dynamic>>> getLocalRoomsByRoomIDs(
    List<String> ids,
  );
  Either<Failure, List<Map<String, dynamic>>> getLocalWallsByWallIds(
    List<String> ids,
  );
  Future<Either<Failure, void>> updateRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  });
}
