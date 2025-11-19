import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ExecutionWallRepository {
  Either<Failure, Map<String, dynamic>> getLocalWallById(String id);
  Future<Either<Failure, void>> updateWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  });
  Either<Failure, List<Map<String, dynamic>>> getLocalPanelsByPanelIds(
    List<String> ids,
  );
  Either<Failure, Map<String, dynamic>> getLocalPanelById(String id);
  Future<Either<Failure, void>> updatePanelLocally({
    required String id,
    required Map<String, dynamic> panel,
  });
  //! API Calls
  Future<Either<Failure, Map<String, dynamic>>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadPanelData({
    required Map<String, dynamic> panelData,
  });
}
