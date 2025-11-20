import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ExecutionRoomState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> rooms;
  final List<Map<String, dynamic>> walls;
  final bool uploadingPreVideo;
  final bool uploadingPostVideo;
  final double? preCompressionProgress;
  final double? postCompressionProgress;
  final String preThumbnailPath;
  final String preVideoPath;
  final String postThumbnailPath;
  final String postVideoPath;
  final bool uploadingRoom;
  final bool uploadingFiles;
  final String roomName;
  final bool uploadingWall;
  final String wallName;
  const ExecutionRoomState({
    this.status = ApiStatus.initial,
    this.rooms = const <Map<String, dynamic>>[],
    this.walls = const <Map<String, dynamic>>[],
    this.uploadingPreVideo = false,
    this.uploadingPostVideo = false,
    this.preCompressionProgress,
    this.postCompressionProgress,
    this.preThumbnailPath = "",
    this.preVideoPath = "",
    this.postThumbnailPath = "",
    this.postVideoPath = "",
    this.uploadingRoom = false,
    this.uploadingFiles = false,
    this.roomName = "",
    this.uploadingWall = false,
    this.wallName = "",
  });

  ExecutionRoomState copywith({
    List<Map<String, dynamic>>? rooms,
    List<Map<String, dynamic>>? walls,
    ApiStatus? status,
    bool? uploadingPreVideo,
    bool? uploadingPostVideo,
    double? preCompressionProgress,
    double? postCompressionProgress,
    String? preThumbnailPath,
    String? preVideoPath,
    String? postThumbnailPath,
    String? postVideoPath,
    bool? uploadingRoom,
    bool? uploadingFiles,
    String? roomName,
    bool? uploadingWall,
    String? wallName,
  }) {
    return ExecutionRoomState(
      status: status ?? this.status,
      rooms: rooms ?? this.rooms,
      walls: walls ?? this.walls,
      uploadingPreVideo: uploadingPreVideo ?? this.uploadingPreVideo,
      uploadingPostVideo: uploadingPostVideo ?? this.uploadingPostVideo,
      preCompressionProgress: preCompressionProgress,
      postCompressionProgress: postCompressionProgress,
      preThumbnailPath: preThumbnailPath ?? this.preThumbnailPath,
      preVideoPath: preVideoPath ?? this.preVideoPath,
      postThumbnailPath: postThumbnailPath ?? this.postThumbnailPath,
      postVideoPath: postVideoPath ?? this.postVideoPath,
      uploadingRoom: uploadingRoom ?? this.uploadingRoom,
      uploadingFiles: uploadingFiles ?? this.uploadingFiles,
      roomName: roomName ?? this.roomName,
      uploadingWall: uploadingWall ?? this.uploadingWall,
      wallName: wallName ?? this.wallName,
    );
  }

  @override
  List<Object?> get props => [
    status,
    rooms,
    walls,
    uploadingPreVideo,
    uploadingPostVideo,
    preCompressionProgress,
    postCompressionProgress,
    preThumbnailPath,
    preVideoPath,
    postThumbnailPath,
    postVideoPath,
    uploadingRoom,
    uploadingFiles,
    roomName,
    uploadingWall,
    wallName,
  ];
}
