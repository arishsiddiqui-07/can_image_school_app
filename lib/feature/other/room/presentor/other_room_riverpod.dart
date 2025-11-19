import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:v_video_compressor/v_video_compressor.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
// import '../../../../core/custom/custom.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../project/presentor/other_project_repository.dart';
import 'other_room_repository.dart';
import 'other_room_state.dart';

class OtherRoomStateNotifier extends StateNotifier<OtherRoomState> {
  final OtherRoomRepository repository;
  final OtherProjectRepository projectRepository;
  final ImageVideoPicker picker;
  OtherRoomStateNotifier({
    required this.repository,
    required this.projectRepository,
    required this.picker,
  }) : super(const OtherRoomState());

  StreamSubscription<VVideoProgressEvent>? _subscription;

  void goToRoomDetailPage({
    required Map<String, dynamic> roomData,
    required String folderAppendedPath,
  }) async {
    Head.to(
      AppPages.otherRoomDetail,
      arguments: CommonRoomDetailPageData(
        room: roomData,
        folderAppendedPath: folderAppendedPath,
      ),
    );
  }

  void goToWallPage({
    required Map<String, dynamic> roomData,
    required Map<String, dynamic> wallData,
    required String folderAppendedPath,
  }) async {
    if (state.preVideoPath.isEmpty) {
      showCustomSnackBar(
        message: "Please upload the Room video before proceeding.",
      );
      return;
    }
    await Head.to(
      AppPages.otherWall,
      arguments: PreRecceWallPageData(
        roomData: roomData,
        wallData: wallData,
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
          "User picked a room video — saved locally for later upload to the server within Other flow.",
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
        state = state.copywith(
          preVideoPath: preVideoPath,
          preThumbnailPath: preThumbnailPath,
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
  //       ((panel["panelImagesToUpload"] ?? []) as List)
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
  //           panel["panelImagesToUpload"] = panelImages;
  //           await projectRepository.createPanelLocally(
  //             id: panelID,
  //             panel: panel,
  //           );
  //         },
  //       );
  //     } else {
  //       showCustomSnackBar(message: 'Please upload panel images');
  //     }
  //   }
  // }

  Future<void> _uploadAndUpdateWallFiles({
    required Map<String, dynamic> wall,
    required Map<String, dynamic> schoolData,
    required String roomCode,
  }) async {
    final Map<String, dynamic> wallPostData = {
      'SchoolCode': schoolData["schoolCode"],
      'PlanId': schoolData["planId"],
      'ProjectCode': schoolData["projectCode"],
      'UserId': userID,
      'RoomCode': roomCode,
      'ProjectId': schoolData["projectId"],
      'WallCode': wall["mobileWallCode"],
    };
    final String wallID = wall["wallId"].toString();
    // Uploading Wall Images and Updating server url
    List<Map<String, dynamic>> wallImages = (wall["wallPhoto"] as List)
        .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
        .toList();
    for (int i = 0; i < wallImages.length; i++) {
      final String imagePath = wallImages[i]["imagePath"] ?? '';
      final String imageServerUrl = wallImages[i]["serverUrl"] ?? '';
      if (imageServerUrl.isEmpty && imagePath.isNotEmpty) {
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
            wallImages[i]["serverUrl"] = (wallImageData["data"] as List).first;
            wall["wallPhoto"] = wallImages;
            await projectRepository.createWallLocally(id: wallID, wall: wall);
          },
        );
      } else if (imagePath.isEmpty) {
        showCustomSnackBar(message: 'Wall image not found at index ${i + 1}');
      }
    }
    // Uploading objects images
    // final panelResult = projectRepository.getLocalPanelsByPanelIds(
    //   List<String>.from(wall["panelIDs"]),
    // );
    // await panelResult.fold(
    //   (panelFailure) {
    //     showCustomSnackBar(
    //       message: panelFailure.message ?? 'Failed to get wall panels',
    //     );
    //   },
    //   (panels) async {
    //     if (panels.any((p) => (p["isCompleted"] ?? false) == false)) {
    //       showCustomSnackBar(message: "All panel details are not completed");
    //       return;
    //     }
    //     for (Map<String, dynamic> panel in panels) {
    //       await _uploadAndUpdatePanelFiles(
    //         panel: panel,
    //         postData: wallPostData,
    //       );
    //     }
    //   },
    // );
  }

  Future<void> _uploadAndUpdateRoomFiles({
    required String roomID,
    required Map<String, dynamic> schoolData,
  }) async {
    // final String wccPhoto = schoolData["wccPhoto"]?["imagePath"] ?? "";
    // final String wccPhotoServerUrl = schoolData["wccPhoto"]?["serverUrl"] ?? "";
    // if (wccPhoto.isNotEmpty && wccPhotoServerUrl.isEmpty) {
    //   final Map<String, dynamic> planPostData = {
    //     'SchoolCode': schoolData["schoolCode"],
    //     'PlanId': schoolData["planId"],
    //     'ProjectCode': schoolData["projectCode"],
    //     'UserId': userID,
    //     'ProjectId': schoolData["projectId"],
    //   };
    //   final planImgResult = await repository.uploadImage(
    //     path: wccPhoto,
    //     postData: planPostData,
    //   );
    //   await planImgResult.fold(
    //     (imgFailure) {
    //       showCustomSnackBar(
    //         message: imgFailure.message ?? 'Failed to upload wcc image',
    //       );
    //     },
    //     (planImgData) async {
    //       final String uploadedAt = DateTime.now().toIso8601String();
    //       schoolData["wccPhoto"]["uploadedAt"] = uploadedAt;
    //       schoolData["wccPhoto"]["serverUrl"] =
    //           (planImgData["data"] as List).first;
    //       await projectRepository.createPlanLocally(
    //         id: schoolData["planId"].toString(),
    //         plan: schoolData,
    //       );
    //     },
    //   );
    // }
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
        if (preRoomVid.isEmpty) {
          showCustomSnackBar(message: "Room video has not been uploaded.");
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
        final wallResult = repository.getLocalWallsByWallIds(
          List<String>.from(room["wallIDs"]),
        );
        await wallResult.fold(
          (wallFailure) {
            showCustomSnackBar(
              message: wallFailure.message ?? 'Failed to get Walls',
            );
          },
          (walls) async {
            if (walls.any((w) => (w["isCompleted"] ?? false) == false)) {
              showCustomSnackBar(message: "All wall details are not completed");
              return;
            }
            for (Map<String, dynamic> wall in walls) {
              await _uploadAndUpdateWallFiles(
                wall: wall,
                schoolData: schoolData,
                roomCode: room["mobileRoomCode"],
              );
            }
          },
        );
      },
    );
  }

  Future<void> _uploadRawData({
    required String roomID,
    required Map<String, dynamic> schoolData,
  }) async {
    List<Map<String, dynamic>> completeRoomData = <Map<String, dynamic>>[];
    bool hasError = false;
    final String planID = schoolData["planId"].toString();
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
        final String preVideoServerUrl =
            data["preRoomVideo"]?["serverUrl"] ?? "";
        if (preVideoServerUrl.isEmpty) {
          showCustomSnackBar(
            message: "Room video is not uploaded to server. Please try again.",
          );
          hasError = true;
          return;
        }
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
            for (Map<String, dynamic> wall in walls) {
              final bool imageNotUploaded = ((wall["wallPhoto"] ?? []) as List)
                  .any((p) => (p["serverUrl"]?.isEmpty ?? true) == true);
              if (imageNotUploaded) {
                showCustomSnackBar(
                  message:
                      "All images are not uploaded to server. Please try again.",
                );
                hasError = true;
                break;
              }
              Map<String, dynamic> wallData = {
                "planId": planID,
                "roomId": roomID,
                "wallId": wall["wallId"],
                "wallPhoto": ((wall["wallPhoto"] ?? []) as List)
                    .map((p) => p["serverUrl"])
                    .toList(),
                "wallVideo": preVideoServerUrl,
                "userId": userID,
                // "legthofWire": wall["wireLength"] ?? 0,
              };
              completeRoomData.add(wallData);
            }
          },
        );
        if (!hasError) {
          // CustomLogger.pP(completeRoomData);
          LogManager.traceEvent(
            gesture,
            "Sharing complete room data to server for Room ID: $roomID within Other Flow.",
          );
          final result = await repository.uploadRoomData(
            roomData: completeRoomData,
          );
          await result.fold(
            (failure) {
              showCustomSnackBar(
                message: failure.message ?? 'Failed to upload room data.',
              );
            },
            (apiData) async {
              final String syncedAt = DateTime.now().toIso8601String();
              Map<String, dynamic> updatedRoom = Map<String, dynamic>.from(
                data,
              );
              updatedRoom.addAll({"syncedAt": syncedAt, "isSynced": true});
              await repository.updateRoomLocally(id: roomID, room: updatedRoom);
              getRoomsByRoomIDs(List<String>.from(schoolData["roomIDs"]));
              showCustomSnackBar(
                message:
                    apiData["message"] ?? 'Room data uploaded successfully.',
              );
            },
          );
        }
      },
    );
  }

  Future<void> postCompleteData({
    required Map<String, dynamic> room,
    required Map<String, dynamic> schoolData,
  }) async {
    final String name = "${room["roomName"]}";
    state = state.copywith(uploadingRoom: true, roomName: name);
    final String roomID = room["roomId"].toString();
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(uploadingFiles: true);
      await _uploadAndUpdateRoomFiles(roomID: roomID, schoolData: schoolData);
      state = state.copywith(uploadingFiles: false);
      await _uploadRawData(roomID: roomID, schoolData: schoolData);
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    state = state.copywith(uploadingRoom: false, roomName: "");
  }
}

final postRecceRoomProvider =
    StateNotifierProvider<OtherRoomStateNotifier, OtherRoomState>(
      (ref) => sl<OtherRoomStateNotifier>(),
    );
