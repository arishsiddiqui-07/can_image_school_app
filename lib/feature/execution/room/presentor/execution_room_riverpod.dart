import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:v_video_compressor/v_video_compressor.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../project/presentor/execution_project_repository.dart';
import '../../wall/presentor/execution_wall_repository.dart';
import 'execution_room_repository.dart';
import 'execution_room_state.dart';

class ExecutionRoomStateNotifier extends StateNotifier<ExecutionRoomState> {
  final ExecutionRoomRepository repository;
  final ExecutionProjectRepository projectRepository;
  final ExecutionWallRepository wallRepository;
  final ImageVideoPicker picker;
  ExecutionRoomStateNotifier({
    required this.repository,
    required this.projectRepository,
    required this.wallRepository,
    required this.picker,
  }) : super(const ExecutionRoomState());

  StreamSubscription<VVideoProgressEvent>? _subscription;

  void goToRoomDetailPage({
    required Map<String, dynamic> roomData,
    required Map<String, dynamic> school,
    required String folderAppendedPath,
  }) async {
    Head.to(
      AppPages.executionRoomDetail,
      arguments: ExecutionRoomDetailPageData(
        room: roomData,
        school: school,
        folderAppendedPath: folderAppendedPath,
      ),
    );
  }

  void goToWallPage({
    required Map<String, dynamic> roomData,
    required Map<String, dynamic> wallData,
    required Map<String, dynamic> school,
    required String folderAppendedPath,
  }) async {
    if (state.preVideoPath.isEmpty) {
      showCustomSnackBar(
        message: "Please upload the Pre Room video before proceeding.",
      );
      return;
    }
    await Head.to(
      AppPages.executionWall,
      arguments: ExecutionWallPageData(
        roomData: roomData,
        wallData: wallData,
        school: school,
        folderAppendedPath: folderAppendedPath,
      ),
    );
    _getWalls(roomData["wallIDs"] as List<String>);
  }

  void viewVideo({required String path}) {
    Head.to(AppPages.videoPlayer, arguments: VideoImageViewerData(path: path));
  }

  Future<void> pickPreVideo({
    required String id,
    required String folderAppendedPath,
  }) async {
    state = state.copywith(uploadingPreVideo: true);
    try {
      _subscription = VVideoCompressor.progressStream.listen((progress) {
        state = state.copywith(preCompressionProgress: progress.progress);
      });
      final videoPath = await picker.pickAndSaveVideo(
        appendedPath: folderAppendedPath,
      );
      if (videoPath != null) {
        final List<String> vPaths = videoPath.split(",");
        if (state.preVideoPath.isNotEmpty) {
          final File video = File(state.preVideoPath);
          if (await video.exists()) {
            await video.delete();
          }
        }
        if (state.preThumbnailPath.isNotEmpty) {
          final File thumbnail = File(state.preThumbnailPath);
          if (await thumbnail.exists()) {
            await thumbnail.delete();
          }
        }
        final Map<String, dynamic> preVideoData = {
          "preRoomVideo": {
            "videoPath": vPaths[0],
            "thumbnailPath": vPaths[1],
            "uploadedAt": "",
            "serverUrl": "",
          },
        };
        LogManager.traceEvent(
          gesture,
          "User picked a pre room video — saved locally for later upload to the server within Execution flow.",
        );
        await _updateRoom(id: id, room: preVideoData);
        getRoomByRoomID(id);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
      _subscription?.cancel();
      state = state.copywith(uploadingPreVideo: false);
    }
  }

  Future<void> pickPostVideo({
    required String id,
    required String folderAppendedPath,
  }) async {
    state = state.copywith(uploadingPostVideo: true);
    final bool isDataMissing = state.walls.any(
      (w) => (w["isCompleted"] ?? false) == false,
    );
    final Map<String, dynamic> missingWall = state.walls.firstWhere(
      (w) => (w["isCompleted"] ?? false) == false,
      orElse: () => <String, dynamic>{},
    );
    if (isDataMissing) {
      showCustomSnackBar(
        message:
            "Please upload ${missingWall["direction"] ?? "all"} wall details before proceeding.",
      );
      state = state.copywith(uploadingPostVideo: false);
      return;
    }
    try {
      _subscription = VVideoCompressor.progressStream.listen((progress) {
        state = state.copywith(postCompressionProgress: progress.progress);
      });
      final videoPath = await picker.pickAndSaveVideo(
        appendedPath: folderAppendedPath,
      );
      if (videoPath != null) {
        final List<String> vPaths = videoPath.split(",");
        if (state.postVideoPath.isNotEmpty) {
          final File video = File(state.postVideoPath);
          if (await video.exists()) {
            await video.delete();
          }
        }
        if (state.postThumbnailPath.isNotEmpty) {
          final File thumbnail = File(state.postThumbnailPath);
          if (await thumbnail.exists()) {
            await thumbnail.delete();
          }
        }
        final Map<String, dynamic> postVideoData = {
          "postRoomVideo": {
            "videoPath": vPaths[0],
            "thumbnailPath": vPaths[1],
            "uploadedAt": "",
            "serverUrl": "",
          },
        };
        LogManager.traceEvent(
          gesture,
          "User picked a post room video — saved locally for later upload to the server within Execution flow.",
        );
        await _updateRoom(id: id, room: postVideoData);
        getRoomByRoomID(id);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
      _subscription?.cancel();
      state = state.copywith(uploadingPostVideo: false);
    }
  }

  void getRoomByRoomID(String id) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalRoomByRoomId(id);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        _getWalls(apiData["wallIDs"] as List<String>);
        final String preVideoPath = apiData["preRoomVideo"]?["videoPath"] ?? "";
        final String preThumbnailPath =
            apiData["preRoomVideo"]?["thumbnailPath"] ?? "";
        final String postVideoPath =
            apiData["postRoomVideo"]?["videoPath"] ?? "";
        final String postThumbnailPath =
            apiData["postRoomVideo"]?["thumbnailPath"] ?? "";
        state = state.copywith(
          preVideoPath: preVideoPath,
          preThumbnailPath: preThumbnailPath,
          postVideoPath: postVideoPath,
          postThumbnailPath: postThumbnailPath,
          status: ApiStatus.success,
        );
      },
    );
  }

  void getRoomsByRoomIDs(List<String> ids) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalRoomsByRoomIDs(ids);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(rooms: apiData, status: ApiStatus.success);
      },
    );
  }

  void _getWalls(List<String> ids) {
    final storeResult = repository.getLocalWallsByWallIds(ids);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get walls data',
        );
      },
      (data) {
        state = state.copywith(walls: data);
      },
    );
  }

  Future<void> _updateRoom({
    required String id,
    required Map<String, dynamic> room,
    String? successMessage,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final storeResult = await repository.updateRoomLocally(id: id, room: room);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to store room with ID : $id',
        );
        state = state.copywith(status: ApiStatus.error);
      },
      (_) {
        state = state.copywith(status: ApiStatus.success);
        showCustomSnackBar(
          message: successMessage ?? "Room updated successfully.",
        );
      },
    );
  }

  /// Method to uploading complete data to Server

  // Future<void> _uploadAndUpdatePanelFiles({
  //   required Map<String, dynamic> panel,
  //   required Map<String, dynamic> postData,
  // }) async {
  //   final String panelID = panel["panelId"].toString();
  //   List<Map<String, dynamic>> panelImages =
  //       ((panel["panelImages"] ?? []) as List)
  //           .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
  //           .toList();
  //   for (int i = 0; i < panelImages.length; i++) {
  //     final String panelImage = panelImages[i]["imagePath"] ?? '';
  //     final String panelServerUrl = panelImages[i]["serverUrl"] ?? '';
  //     if (panelServerUrl.isEmpty && panelImage.isNotEmpty) {
  //       final imageResult = await repository.uploadImage(
  //         path: panelImage,
  //         postData: postData,
  //       );
  //       await imageResult.fold(
  //         (failure) {
  //           showCustomSnackBar(
  //             message: failure.message ?? 'Failed to upload object image',
  //           );
  //         },
  //         (apiData) async {
  //           final String uploadedAt = DateTime.now().toIso8601String();
  //           panelImages[i]["uploadedAt"] = uploadedAt;
  //           panelImages[i]["serverUrl"] = (apiData["data"] as List).first;
  //           panel["panelImages"] = panelImages;
  //           await projectRepository.createPanelLocally(
  //             id: panelID,
  //             panel: panel,
  //           );
  //         },
  //       );
  //     } else {
  //       showCustomSnackBar(message: 'Please upload object image');
  //     }
  //   }
  // }

  // Future<void> _uploadAndUpdateWallFiles({
  //   required Map<String, dynamic> wall,
  //   required Map<String, dynamic> schoolData,
  //   required String roomCode,
  // }) async {
  //   final String wallID = wall["wallId"].toString();
  //   final Map<String, dynamic> wallPostData = {
  //     'SchoolCode': schoolData["schoolCode"],
  //     'PlanId': schoolData["planId"],
  //     'ProjectCode': schoolData["projectCode"],
  //     'UserId': userID,
  //     'RoomCode': roomCode,
  //     'ProjectId': schoolData["projectId"],
  //     'WallCode': wall["mobileWallCode"],
  //   };
  //   // Uploading Wall Images and Updating server url
  //   List<Map<String, dynamic>> wallImages = (wall["wallPhoto"] as List)
  //       .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
  //       .toList();
  //   for (int i = 0; i < wallImages.length; i++) {
  //     final String imagePath = wallImages[i]["imagePath"] ?? '';
  //     final String imageServerUrl = wallImages[i]["serverUrl"] ?? '';
  //     if (imageServerUrl.isEmpty && imagePath.isNotEmpty) {
  //       final wallImageResult = await repository.uploadImage(
  //         path: imagePath,
  //         postData: wallPostData,
  //       );
  //       await wallImageResult.fold(
  //         (wallImageFailure) {
  //           showCustomSnackBar(
  //             message:
  //                 wallImageFailure.message ??
  //                 'Failed to upload wall image at ${i + 1}',
  //           );
  //         },
  //         (wallImageData) async {
  //           final String uploadedAt = DateTime.now().toIso8601String();
  //           wallImages[i]["uploadedAt"] = uploadedAt;
  //           wallImages[i]["serverUrl"] = (wallImageData["data"] as List).first;
  //           wall["wallPhoto"] = wallImages;
  //           await projectRepository.createWallLocally(id: wallID, wall: wall);
  //         },
  //       );
  //     } else {
  //       showCustomSnackBar(message: 'Wall image not found at index ${i + 1}');
  //     }
  //   }
  //   // Uploading objects images
  //   final panelResult = projectRepository.getLocalPanelsByPanelIds(
  //     List<String>.from(wall["panelIDs"]),
  //   );
  //   await panelResult.fold(
  //     (panelFailure) {
  //       showCustomSnackBar(
  //         message: panelFailure.message ?? 'Failed to get wall panels',
  //       );
  //     },
  //     (panels) async {
  //       if (panels.any((p) => (p["isCompleted"] ?? false) == false)) {
  //         showCustomSnackBar(message: "All panel details are not completed");
  //         return;
  //       }
  //       for (Map<String, dynamic> panel in panels) {
  //         await _uploadAndUpdatePanelFiles(
  //           panel: panel,
  //           postData: wallPostData,
  //         );
  //       }
  //     },
  //   );
  // }

  // Future<void> _uploadAndUpdateRoomFiles({
  //   required String roomID,
  //   required Map<String, dynamic> schoolData,
  // }) async {
  //   final String wccPhoto = schoolData["wccPhoto"]?["imagePath"] ?? "";
  //   final String wccPhotoServerUrl = schoolData["wccPhoto"]?["serverUrl"] ?? "";
  //   if (wccPhoto.isNotEmpty && wccPhotoServerUrl.isEmpty) {
  //     final Map<String, dynamic> planPostData = {
  //       'SchoolCode': schoolData["schoolCode"],
  //       'PlanId': schoolData["planId"],
  //       'ProjectCode': schoolData["projectCode"],
  //       'UserId': userID,
  //       'ProjectId': schoolData["projectId"],
  //     };
  //     final planImgResult = await repository.uploadImage(
  //       path: wccPhoto,
  //       postData: planPostData,
  //     );
  //     await planImgResult.fold(
  //       (imgFailure) {
  //         showCustomSnackBar(
  //           message: imgFailure.message ?? 'Failed to upload wcc image',
  //         );
  //       },
  //       (planImgData) async {
  //         final String uploadedAt = DateTime.now().toIso8601String();
  //         schoolData["wccPhoto"]["uploadedAt"] = uploadedAt;
  //         schoolData["wccPhoto"]["serverUrl"] =
  //             (planImgData["data"] as List).first;
  //         await projectRepository.createPlanLocally(
  //           id: schoolData["planId"].toString(),
  //           plan: schoolData,
  //         );
  //       },
  //     );
  //   }
  //   // else {
  //   //   showCustomSnackBar(message: "School WCC Photo has not been uploaded.");
  //   //   return;
  //   // }
  //   final storeResult = repository.getLocalRoomByRoomId(roomID);
  //   await storeResult.fold(
  //     (failure) {
  //       showCustomSnackBar(
  //         message: failure.message ?? 'Failed to get room data',
  //       );
  //     },
  //     (room) async {
  //       final Map<String, dynamic> postData = {
  //         'SchoolCode': schoolData["schoolCode"],
  //         'PlanId': schoolData["planId"],
  //         'ProjectCode': schoolData["projectCode"],
  //         'UserId': userID,
  //         'RoomCode': room["mobileRoomCode"],
  //         'ProjectId': schoolData["projectId"],
  //       };
  //       final String preRoomVid = room["preRoomVideo"]?["videoPath"] ?? "";
  //       final String preRoomVidServerUrl =
  //           room["preRoomVideo"]?["serverUrl"] ?? "";
  //       final String postRoomVid = room["postRoomVideo"]?["videoPath"] ?? "";
  //       final String postRoomVidServerUrl =
  //           room["postRoomVideo"]?["serverUrl"] ?? "";
  //       if (preRoomVid.isEmpty || postRoomVid.isEmpty) {
  //         showCustomSnackBar(
  //           message: "Pre-video or Post-video has not been uploaded.",
  //         );
  //         return;
  //       }
  //       if (preRoomVidServerUrl.isEmpty) {
  //         final roomVidResult = await repository.uploadVideo(
  //           path: preRoomVid,
  //           postData: postData,
  //         );
  //         await roomVidResult.fold(
  //           (vidFailure) {
  //             showCustomSnackBar(
  //               message:
  //                   vidFailure.message ?? 'Failed to upload pre room video',
  //             );
  //           },
  //           (roomVidData) async {
  //             final String uploadedAt = DateTime.now().toIso8601String();
  //             room["preRoomVideo"]["uploadedAt"] = uploadedAt;
  //             room["preRoomVideo"]["serverUrl"] =
  //                 (roomVidData["data"] as List).first;
  //             await repository.updateRoomLocally(id: roomID, room: room);
  //           },
  //         );
  //       }
  //       if (postRoomVidServerUrl.isEmpty) {
  //         final roomVidResult = await repository.uploadVideo(
  //           path: postRoomVid,
  //           postData: postData,
  //         );
  //         await roomVidResult.fold(
  //           (vidFailure) {
  //             showCustomSnackBar(
  //               message:
  //                   vidFailure.message ?? 'Failed to upload post room video',
  //             );
  //           },
  //           (roomVidData) async {
  //             final String uploadedAt = DateTime.now().toIso8601String();
  //             room["postRoomVideo"]["uploadedAt"] = uploadedAt;
  //             room["postRoomVideo"]["serverUrl"] =
  //                 (roomVidData["data"] as List).first;
  //             await repository.updateRoomLocally(id: roomID, room: room);
  //           },
  //         );
  //       }
  //       final wallResult = repository.getLocalWallsByWallIds(
  //         List<String>.from(room["wallIDs"]),
  //       );
  //       await wallResult.fold(
  //         (wallFailure) {
  //           showCustomSnackBar(
  //             message: wallFailure.message ?? 'Failed to get Walls',
  //           );
  //         },
  //         (walls) async {
  //           if (walls.any((w) => (w["isCompleted"] ?? false) == false)) {
  //             showCustomSnackBar(message: "All wall details are not completed");
  //             return;
  //           }
  //           for (Map<String, dynamic> wall in walls) {
  //             await _uploadAndUpdateWallFiles(
  //               wall: wall,
  //               schoolData: schoolData,
  //               roomCode: room["mobileRoomCode"],
  //             );
  //           }
  //         },
  //       );
  //     },
  //   );
  // }

  // Future<void> _uploadRawData({
  //   required String roomID,
  //   required String planID,
  // }) async {
  //   Map<String, dynamic> completeRoomData = {};
  //   bool hasError = false;
  //   final planResult = projectRepository.getLocalPlanByID(planID);
  //   await planResult.fold(
  //     (planFailure) {
  //       showCustomSnackBar(
  //         message: planFailure.message ?? 'Failed to get school data',
  //       );
  //     },
  //     (schoolData) async {
  //       final String wccUrl = schoolData["wccPhoto"]?["serverUrl"] ?? "";
  //       // if (wccUrl.isEmpty) {
  //       //   showCustomSnackBar(
  //       //     message:
  //       //         "School WCC Photo is not uploaded to server. Please try again.",
  //       //   );
  //       //   hasError = true;
  //       //   return;
  //       // }
  //       final storeResult = repository.getLocalRoomByRoomId(roomID);
  //       await storeResult.fold(
  //         (failure) {
  //           showCustomSnackBar(
  //             message: failure.message ?? 'Failed to get room data',
  //           );
  //         },
  //         (data) async {
  //           final String preVideoServerUrl =
  //               data["preRoomVideo"]?["serverUrl"] ?? "";
  //           final String postVideoServerUrl =
  //               data["postRoomVideo"]?["serverUrl"] ?? "";
  //           if (preVideoServerUrl.isEmpty || postVideoServerUrl.isEmpty) {
  //             showCustomSnackBar(
  //               message:
  //                   "Pre Room video or Post Room video is not uploaded to server. Please try again.",
  //             );
  //             hasError = true;
  //             return;
  //           }
  //           final Map<String, dynamic> roomData = {
  //             "roomId": roomID,
  //             "prevideo": preVideoServerUrl,
  //             "postVideo": postVideoServerUrl,
  //             "schoolId": planID,
  //             "wccPhoto": wccUrl,
  //             "userId": userID,
  //           };
  //           completeRoomData.addAll(roomData);
  //           final storeWallsResult = repository.getLocalWallsByWallIds(
  //             List<String>.from(data["wallIDs"]),
  //           );
  //           storeWallsResult.fold(
  //             (failure) {
  //               showCustomSnackBar(
  //                 message: failure.message ?? 'Failed to get walls data',
  //               );
  //             },
  //             (walls) {
  //               if (walls.any((w) => (w["isCompleted"] ?? false) == false)) {
  //                 showCustomSnackBar(
  //                   message:
  //                       "All wall details are not completed. Please try again.",
  //                 );
  //                 hasError = true;
  //                 return;
  //               }
  //               List<Map<String, dynamic>> wallsData = [];
  //               for (Map<String, dynamic> wall in walls) {
  //                 final bool imageNotUploaded =
  //                     ((wall["wallPhoto"] ?? []) as List).any(
  //                       (p) => (p["serverUrl"]?.isEmpty ?? true) == true,
  //                     );
  //                 final String monitoringUrl =
  //                     wall["monitoringVideo"]?["serverUrl"] ?? "";
  //                 if (imageNotUploaded) {
  //                   showCustomSnackBar(
  //                     message:
  //                         "All images are not uploaded to server. Please try again.",
  //                   );
  //                   hasError = true;
  //                   break;
  //                 } else if (wall["wallMonitoring"] && monitoringUrl.isEmpty) {
  //                   showCustomSnackBar(
  //                     message:
  //                         "Wall monitoring video is not uploaded. Please try again.",
  //                   );
  //                   hasError = true;
  //                   break;
  //                 }
  //                 Map<String, dynamic> wallData = {
  //                   "wallId": wall["wallId"],
  //                   "wallPhoto": ((wall["wallPhoto"] ?? []) as List)
  //                       .map((p) => p["serverUrl"])
  //                       .toList(),
  //                   "wallMonitoring": monitoringUrl,
  //                   "legthofWire": wall["wireLength"] ?? 0,
  //                 };
  //                 final storeObjectResult = projectRepository
  //                     .getLocalPanelsByPanelIds(
  //                       List<String>.from(wall["panelIDs"]),
  //                     );
  //                 storeObjectResult.fold(
  //                   (failure) {
  //                     showCustomSnackBar(
  //                       message: failure.message ?? 'Failed to get panels data',
  //                     );
  //                   },
  //                   (objects) {
  //                     if (objects.any(
  //                       (o) => (o["isCompleted"] ?? false) == false,
  //                     )) {
  //                       showCustomSnackBar(
  //                         message:
  //                             "All object details are not completed. Please try again.",
  //                       );
  //                       hasError = true;
  //                       return;
  //                     }
  //                     List<Map<String, dynamic>> objectsData = [];
  //                     for (Map<String, dynamic> object in objects) {
  //                       final bool panelImgNotUploaded =
  //                           ((object["panelImages"] ?? []) as List).any(
  //                             (p) => (p["serverUrl"]?.isEmpty ?? true) == true,
  //                           );
  //                       if (panelImgNotUploaded) {
  //                         showCustomSnackBar(
  //                           message:
  //                               "All panel images are not uploaded to server. Please try again.",
  //                         );
  //                         hasError = true;
  //                         break;
  //                       }
  //                       final List<String> remarkIDs =
  //                           ((object["remark"] ?? []) as List)
  //                               .map<String>((r) => r["id"].toString())
  //                               .toList();
  //                       Map<String, dynamic> objectData = {
  //                         "panelId": object["panelId"],
  //                         "remakrs": remarkIDs.join(","),
  //                         "panelPhoto": ((object["panelImages"] ?? []) as List)
  //                             .map((p) => p["serverUrl"])
  //                             .toList(),
  //                       };
  //                       objectsData.add(objectData);
  //                     }
  //                     wallData["panelDetails"] = objectsData;
  //                   },
  //                 );
  //                 wallsData.add(wallData);
  //               }
  //               completeRoomData["wallDetails"] = wallsData;
  //             },
  //           );
  //           if (!hasError) {
  //             LogManager.traceEvent(
  //               gesture,
  //               "Sharing complete room data to server for Room ID: $roomID within Execution Flow.",
  //             );
  //             final result = await repository.uploadRoomData(
  //               roomData: completeRoomData,
  //             );
  //             await result.fold(
  //               (failure) {
  //                 showCustomSnackBar(
  //                   message: failure.message ?? 'Failed to upload room data.',
  //                 );
  //               },
  //               (apiData) async {
  //                 final String syncedAt = DateTime.now().toIso8601String();
  //                 Map<String, dynamic> updatedRoom = Map<String, dynamic>.from(
  //                   data,
  //                 );
  //                 updatedRoom.addAll({"syncedAt": syncedAt, "isSynced": true});
  //                 await repository.updateRoomLocally(
  //                   id: roomID,
  //                   room: updatedRoom,
  //                 );
  //                 getRoomsByRoomIDs(List<String>.from(schoolData["roomIDs"]));
  //                 showCustomSnackBar(
  //                   message:
  //                       apiData["message"] ??
  //                       'Room data uploaded successfully.',
  //                 );
  //               },
  //             );
  //           }
  //         },
  //       );
  //     },
  //   );
  // }

  Future<void> postCompleteData({
    required Map<String, dynamic> room,
    required Map<String, dynamic> schoolData,
  }) async {
    final String name = "${room["roomType"]} - ${room["roomName"]}";
    state = state.copywith(uploadingRoom: true, roomName: name);
    final String roomID = room["roomId"].toString();
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(uploadingFiles: true);
      await _uploadAndUpdateSingleRoomFiles(
        roomID: roomID,
        schoolData: schoolData,
      );
      // await _uploadAndUpdateRoomFiles(roomID: roomID, schoolData: schoolData);
      state = state.copywith(uploadingFiles: false);
      // final String planID = schoolData["planId"].toString();
      await _uploadRoomRawData(roomID: roomID, schoolData: schoolData);
      // await _uploadRawData(roomID: roomID, planID: planID);
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    state = state.copywith(uploadingRoom: false, roomName: "");
  }

  Future<void> shareCompleteData({
    required Map<String, dynamic> room,
    required Map<String, dynamic> schoolData,
    required String appendedPath,
  }) async {
    state = state.copywith(uploadingRoom: true, roomName: room["roomName"]);
    final String roomID = room["roomId"].toString();
    final String roomFolderID = room["mobileRoomCode"];
    final String planID = schoolData["planId"].toString();
    final bool failed = await _createRawData(
      roomID: roomID,
      planID: planID,
      appendedPath: "$appendedPath/$roomFolderID",
    );
    if (!failed) {
      String? zipFilePath;
      try {
        zipFilePath = await zipFolder("$appendedPath/$roomFolderID");
      } on LocalDBException catch (e) {
        showCustomSnackBar(message: e.message ?? "Failed to create ZIP file.");
      } catch (_) {
        showCustomSnackBar(
          message: "Failed to create ZIP file. Please try again.",
        );
      }
      final isConnected = await NetworkChecker.hasInternetConnection();
      if (isConnected) {
        if (zipFilePath != null) {
          LogManager.traceEvent(
            gesture,
            "Sharing complete room data for ID $roomID in ZIP format within Execution Flow.",
          );
          await ShareUtil.shareFile(zipFilePath);
        } else {
          showCustomSnackBar(message: "Zip file missing. Kindly try again.");
        }
      } else {
        showCustomSnackBar(
          message: 'No internet. Please check your connection.',
        );
      }
    }
    state = state.copywith(uploadingRoom: false, roomName: "");
  }

  Future<bool> _createRawData({
    required String roomID,
    required String appendedPath,
    required String planID,
  }) async {
    Map<String, dynamic> completeRoomData = {};
    bool hasError = false;
    final planResult = projectRepository.getLocalPlanByID(planID);
    await planResult.fold(
      (planFailure) {
        showCustomSnackBar(
          message: planFailure.message ?? 'Failed to get school data',
        );
        hasError = true;
        return;
      },
      (schoolData) async {
        final String wccUrl = schoolData["wccPhoto"]?["serverUrl"] ?? "";
        // if (wccUrl.isEmpty) {
        //   showCustomSnackBar(
        //     message:
        //         "School WCC Photo is not uploaded to server. Please try again.",
        //   );
        //   hasError = true;
        //   return;
        // }
        final storeResult = repository.getLocalRoomByRoomId(roomID);
        await storeResult.fold(
          (failure) {
            showCustomSnackBar(
              message: failure.message ?? 'Failed to get room data',
            );
            hasError = true;
            return;
          },
          (data) async {
            final String preVideoPath =
                data["preRoomVideo"]?["videoPath"] ?? "";
            final String postVideoPath =
                data["postRoomVideo"]?["videoPath"] ?? "";
            if (preVideoPath.isEmpty || postVideoPath.isEmpty) {
              showCustomSnackBar(
                message:
                    "Pre Room video or Post Room video is not captured. Please try again.",
              );
              hasError = true;
              return;
            }
            final Map<String, dynamic> roomData = {
              "roomId": roomID,
              "prevideo": preVideoPath,
              "postVideo": postVideoPath,
              "schoolId": planID,
              "wccPhoto": wccUrl,
              "userId": userID,
            };
            completeRoomData.addAll(roomData);
            final storeWallsResult = repository.getLocalWallsByWallIds(
              List<String>.from(data["wallIDs"]),
            );
            storeWallsResult.fold(
              (failure) {
                showCustomSnackBar(
                  message: failure.message ?? 'Failed to get walls data',
                );
                hasError = true;
                return;
              },
              (walls) {
                if (walls.any((w) => (w["isCompleted"] ?? false) == false)) {
                  showCustomSnackBar(
                    message:
                        "All wall details are not completed. Please try again.",
                  );
                  hasError = true;
                  return;
                }
                List<Map<String, dynamic>> wallsData = [];
                for (Map<String, dynamic> wall in walls) {
                  final bool imageNotUploaded =
                      ((wall["wallPhoto"] ?? []) as List).any(
                        (p) => (p["imagePath"]?.isEmpty ?? true) == true,
                      );
                  final String monitoringUrl =
                      wall["monitoringVideo"]?["videoPath"] ?? "";
                  if (imageNotUploaded) {
                    showCustomSnackBar(
                      message: "All images are not uploaded. Please try again.",
                    );
                    hasError = true;
                    break;
                  } else if (wall["wallMonitoring"] && monitoringUrl.isEmpty) {
                    showCustomSnackBar(
                      message:
                          "Wall monitoring video is not captured. Please try again.",
                    );
                    hasError = true;
                    break;
                  }
                  Map<String, dynamic> wallData = {
                    "wallId": wall["wallId"],
                    "wallPhoto": ((wall["wallPhoto"] ?? []) as List)
                        .map((p) => p["imagePath"])
                        .toList(),
                    "wallMonitoring": monitoringUrl,
                    "legthofWire": wall["wireLength"] ?? 0,
                  };
                  final storeObjectResult = projectRepository
                      .getLocalPanelsByPanelIds(
                        List<String>.from(wall["panelIDs"]),
                      );
                  storeObjectResult.fold(
                    (failure) {
                      showCustomSnackBar(
                        message: failure.message ?? 'Failed to get panels data',
                      );
                      hasError = true;
                      return;
                    },
                    (objects) {
                      if (objects.any(
                        (o) => (o["isCompleted"] ?? false) == false,
                      )) {
                        showCustomSnackBar(
                          message:
                              "All panel details are not captured. Please try again.",
                        );
                        hasError = true;
                        return;
                      }
                      List<Map<String, dynamic>> objectsData = [];
                      for (Map<String, dynamic> object in objects) {
                        final bool panelImgNotUploaded =
                            ((object["panelImages"] ?? []) as List).any(
                              (p) => (p["imagePath"]?.isEmpty ?? true) == true,
                            );
                        if (panelImgNotUploaded) {
                          showCustomSnackBar(
                            message:
                                "All panel images are not captured. Please try again.",
                          );
                          hasError = true;
                          break;
                        }
                        final List<String> remarkIDs =
                            ((object["remark"] ?? []) as List)
                                .map<String>((r) => r["id"].toString())
                                .toList();
                        Map<String, dynamic> objectData = {
                          "panelId": object["panelId"],
                          "remakrs": remarkIDs.join(","),
                          "panelPhoto": ((object["panelImages"] ?? []) as List)
                              .map((p) => p["imagePath"])
                              .toList(),
                        };
                        objectsData.add(objectData);
                      }
                      wallData["panelDetails"] = objectsData;
                    },
                  );
                  wallsData.add(wallData);
                }
                completeRoomData["wallDetails"] = wallsData;
              },
            );
            if (!hasError) {
              // CustomLogger.pP(completeRoomData);
              await picker.saveJsonFile(
                data: completeRoomData,
                appendedPath: appendedPath,
              );
            }
          },
        );
      },
    );
    return hasError;
  }

  //! Uploading Room Data to server
  //
  Future<void> _uploadAndUpdateSingleRoomFiles({
    required String roomID,
    required Map<String, dynamic> schoolData,
  }) async {
    final storeResult = repository.getLocalRoomByRoomId(roomID);
    await storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get room data',
        );
      },
      (room) async {
        final Map<String, dynamic> postData = {
          'SchoolCode': schoolData["schoolCode"],
          'PlanId': schoolData["planId"],
          'ProjectCode': schoolData["projectCode"],
          'UserId': userID,
          'RoomCode': room["mobileRoomCode"],
          'ProjectId': schoolData["projectId"],
        };
        final String preRoomVid = room["preRoomVideo"]?["videoPath"] ?? "";
        final String preRoomVidServerUrl =
            room["preRoomVideo"]?["serverUrl"] ?? "";
        final String postRoomVid = room["postRoomVideo"]?["videoPath"] ?? "";
        final String postRoomVidServerUrl =
            room["postRoomVideo"]?["serverUrl"] ?? "";
        if (preRoomVid.isEmpty || postRoomVid.isEmpty) {
          showCustomSnackBar(
            message: "Pre-video or Post-video has not been uploaded.",
          );
          return;
        }
        if (preRoomVidServerUrl.isEmpty) {
          final roomVidResult = await repository.uploadVideo(
            path: preRoomVid,
            postData: postData,
          );
          await roomVidResult.fold(
            (vidFailure) {
              showCustomSnackBar(
                message:
                    vidFailure.message ?? 'Failed to upload pre room video',
              );
            },
            (roomVidData) async {
              final String uploadedAt = DateTime.now().toIso8601String();
              room["preRoomVideo"]["uploadedAt"] = uploadedAt;
              room["preRoomVideo"]["serverUrl"] =
                  (roomVidData["data"] as List).first;
              await repository.updateRoomLocally(id: roomID, room: room);
            },
          );
        }
        if (postRoomVidServerUrl.isEmpty) {
          final roomVidResult = await repository.uploadVideo(
            path: postRoomVid,
            postData: postData,
          );
          await roomVidResult.fold(
            (vidFailure) {
              showCustomSnackBar(
                message:
                    vidFailure.message ?? 'Failed to upload post room video',
              );
            },
            (roomVidData) async {
              final String uploadedAt = DateTime.now().toIso8601String();
              room["postRoomVideo"]["uploadedAt"] = uploadedAt;
              room["postRoomVideo"]["serverUrl"] =
                  (roomVidData["data"] as List).first;
              await repository.updateRoomLocally(id: roomID, room: room);
            },
          );
        }
      },
    );
  }

  Future<void> _uploadRoomRawData({
    required String roomID,
    required Map<String, dynamic> schoolData,
  }) async {
    final storeResult = repository.getLocalRoomByRoomId(roomID);
    await storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get room data',
        );
      },
      (data) async {
        final String preVideoServerUrl =
            data["preRoomVideo"]?["serverUrl"] ?? "";
        final String postVideoServerUrl =
            data["postRoomVideo"]?["serverUrl"] ?? "";
        if (preVideoServerUrl.isEmpty || postVideoServerUrl.isEmpty) {
          showCustomSnackBar(
            message:
                "Pre Room video or Post Room video is not uploaded to server. Please try again.",
          );
          return;
        }
        final Map<String, dynamic> roomData = {
          "roomId": roomID,
          "prevideo": preVideoServerUrl,
          "postVideo": postVideoServerUrl,
          "userId": userID,
        };
        LogManager.traceEvent(
          gesture,
          "Sharing complete room data to server for Room ID: $roomID within Execution Flow.",
        );
        final result = await repository.uploadRawRoomData(roomData: roomData);
        await result.fold(
          (failure) {
            showCustomSnackBar(
              message: failure.message ?? 'Failed to upload room data.',
            );
          },
          (apiData) async {
            Map<String, dynamic> updatedRoom = Map<String, dynamic>.from(data);
            updatedRoom.addAll({"isMobileSync": true});
            await repository.updateRoomLocally(id: roomID, room: updatedRoom);
            getRoomsByRoomIDs(List<String>.from(schoolData["roomIDs"]));
            showCustomSnackBar(
              message: apiData["message"] ?? 'Room data uploaded successfully.',
            );
          },
        );
      },
    );
  }

  //! Uploading Wall Data to server
  //
  Future<void> _uploadAndUpdateSingleWallFiles({
    required Map<String, dynamic> wallData,
    required Map<String, dynamic> schoolData,
    required String roomCode,
  }) async {
    final String wallID = wallData["wallId"].toString();
    final wallResult = wallRepository.getLocalWallById(wallID);
    await wallResult.fold(
      (wallFailure) {
        showCustomSnackBar(
          message:
              wallFailure.message ?? 'Failed to get wall with wall id: $wallID',
        );
      },
      (wall) async {
        final bool isCompleted = wall["isCompleted"] ?? false;
        if (!isCompleted) {
          showCustomSnackBar(
            message:
                'Please complete the wall data to continue with the upload.',
          );
          return;
        }
        final Map<String, dynamic> wallPostData = {
          'SchoolCode': schoolData["schoolCode"],
          'PlanId': schoolData["planId"],
          'ProjectCode': schoolData["projectCode"],
          'UserId': userID,
          'RoomCode': roomCode,
          'ProjectId': schoolData["projectId"],
          'WallCode': wall["mobileWallCode"],
        };
        // Uploading Wall Images and Updating server url
        List<Map<String, dynamic>> wallImages = (wall["wallPhoto"] as List)
            .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
            .toList();
        for (int i = 0; i < wallImages.length; i++) {
          final String imagePath = wallImages[i]["imagePath"] ?? '';
          final String imageServerUrl = wallImages[i]["serverUrl"] ?? '';
          if (imageServerUrl.isEmpty) {
            final wallImageResult = await repository.uploadImage(
              path: imagePath,
              postData: wallPostData,
            );
            await wallImageResult.fold(
              (wallImageFailure) {
                showCustomSnackBar(
                  message:
                      wallImageFailure.message ??
                      'Failed to upload wall image at ${i + 1}',
                );
              },
              (wallImageData) async {
                final String uploadedAt = DateTime.now().toIso8601String();
                wallImages[i]["uploadedAt"] = uploadedAt;
                wallImages[i]["serverUrl"] =
                    (wallImageData["data"] as List).first;
                wall["wallPhoto"] = wallImages;
                await projectRepository.createWallLocally(
                  id: wallID,
                  wall: wall,
                );
              },
            );
          } else if (imagePath.isEmpty) {
            showCustomSnackBar(
              message: 'Wall image not found at index ${i + 1}',
            );
          }
        }
      },
    );
  }

  Future<void> _uploadWallRawData({
    required Map<String, dynamic> wall,
    required Map<String, dynamic> roomData,
    required String wallID,
  }) async {
    final wallResult = wallRepository.getLocalWallById(wallID);
    await wallResult.fold(
      (wallFailure) {
        showCustomSnackBar(
          message: wallFailure.message ?? 'Failed to get panel data',
        );
      },
      (wallData) async {
        final bool isCompleted = wallData["isCompleted"] ?? false;
        if (!isCompleted) {
          return;
        }
        final bool wallImgNotUploaded = ((wallData["wallPhoto"] ?? []) as List)
            .any((p) => (p["serverUrl"]?.isEmpty ?? true) == true);
        final String monitoringUrl =
            wallData["monitoringVideo"]?["videoPath"] ?? "";
        if (wallImgNotUploaded) {
          showCustomSnackBar(
            message:
                "All wall images are not uploaded to server. Please try again.",
          );
          return;
        } else if (wallData["wallMonitoring"] && monitoringUrl.isEmpty) {
          showCustomSnackBar(
            message: "Wall monitoring video is not captured. Please try again.",
          );
          return;
        }
        LogManager.traceEvent(
          gesture,
          "Uploading wall data to server for Wall ID: $wallID within Execution Flow.",
        );

        final Map<String, dynamic> completeWallData = {
          "wallId": wallData["wallId"],
          "wallPhoto": ((wallData["wallPhoto"] ?? []) as List)
              .map((p) => p["serverUrl"])
              .toList(),
          "lengthOfWire": wallData["wireLength"] ?? 0,
          "wallMonitoring": monitoringUrl,
          "userId": userID,
        };
        final result = await repository.uploadWallData(
          wallData: completeWallData,
        );
        await result.fold(
          (failure) {
            showCustomSnackBar(
              message: failure.message ?? 'Failed to upload panel data.',
            );
          },
          (apiData) async {
            Map<String, dynamic> updatedWall = Map<String, dynamic>.from(
              wallData,
            );
            updatedWall.addAll({"isMobileSync": true});
            await wallRepository.updateWallLocally(
              id: wallID,
              wall: updatedWall,
            );
            _getWalls(roomData["wallIDs"] as List<String>);
            showCustomSnackBar(
              message:
                  apiData["message"] ?? 'Panel data uploaded successfully.',
            );
          },
        );
      },
    );
  }

  Future<void> postWallData({
    required Map<String, dynamic> room,
    required Map<String, dynamic> schoolData,
    required Map<String, dynamic> wall,
  }) async {
    final String name = "${wall["direction"]}";
    state = state.copywith(uploadingWall: true, wallName: name);
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(uploadingFiles: true);
      await _uploadAndUpdateSingleWallFiles(
        roomCode: room["mobileRoomCode"],
        schoolData: schoolData,
        wallData: wall,
      );
      state = state.copywith(uploadingFiles: false);
      final String wallID = wall["wallId"].toString();
      await _uploadWallRawData(roomData: room, wall: wall, wallID: wallID);
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    state = state.copywith(uploadingWall: false, wallName: "");
  }
}

final executionRoomProvider =
    StateNotifierProvider<ExecutionRoomStateNotifier, ExecutionRoomState>(
      (ref) => sl<ExecutionRoomStateNotifier>(),
    );
