import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:v_video_compressor/v_video_compressor.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'execution_wall_repository.dart';
import 'execution_wall_state.dart';

class ExecutionWallStateNotifier extends StateNotifier<ExecutionWallState> {
  final ExecutionWallRepository repository;
  final ImageVideoPicker picker;
  ExecutionWallStateNotifier({required this.repository, required this.picker})
    : super(const ExecutionWallState());

  StreamSubscription<VVideoProgressEvent>? _subscription;

  void getWallData({required String wallID}) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalWallById(wallID);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (data) {
        final List<Map<String, dynamic>> wallImages =
            ((data["wallPhoto"] ?? []) as List)
                .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
                .toList();
        _getPanelsByIds(List<String>.from(data["panelIDs"]));
        state = state.copywith(
          status: ApiStatus.success,
          wallImages: wallImages,
        );
      },
    );
  }

  Future<void> _updateWallData({
    required String id,
    required Map<String, dynamic> wall,
    bool showSnackBar = true,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = await repository.updateWallLocally(id: id, wall: wall);
    await localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        getWallData(wallID: id);
        state = state.copywith(status: ApiStatus.success);
        if (showSnackBar) {
          showCustomSnackBar(
            message: 'Wall details have been successfully updated.',
          );
        }
      },
    );
  }

  Future<void> updatePanel({required String id, required String wallID}) async {
    state = state.copywith(status: ApiStatus.loading);
    if (state.panelImages.length < 2) {
      showCustomSnackBar(
        message: "Please upload at least 2 panel images to continue.",
      );
      state = state.copywith(status: ApiStatus.initial);
      return;
    }
    final Map<String, dynamic> panelAdditionalData = {
      "remark": state.selectedConditions,
      "panelImages": state.panelImages,
      "isCompleted": true,
    };
    LogManager.traceEvent(
      gesture,
      "User completed and updated panel data in Execution Flow.",
    );
    final storeResult = await repository.updatePanelLocally(
      id: id,
      panel: panelAdditionalData,
    );
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to update panel with ID : $id',
        );
        state = state.copywith(status: ApiStatus.error);
      },
      (_) {
        showCustomSnackBar(
          message: "Panel details have been updated successfully.",
        );
        state = state.copywith(status: ApiStatus.success);
        getWallData(wallID: wallID);
      },
    );
  }

  void _getPanelsByIds(List<String> ids) {
    final storeResult = repository.getLocalPanelsByPanelIds(ids);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get objects data',
        );
      },
      (data) {
        state = state.copywith(panels: data);
      },
    );
  }

  Future<void> pickWallImage({
    required String wallID,
    required String folderAppendedPath,
    required bool isMonitoringRequired,
  }) async {
    if (state.panels.any((p) => (p["isCompleted"] ?? false) == false)) {
      showCustomSnackBar(
        message: "Please complete all panel details before continuing.",
      );
      return;
    }
    try {
      final String? imagePath = await picker.pickAndSaveImage(
        appendedPath: folderAppendedPath,
      );
      if (imagePath != null) {
        final Map<String, dynamic> imageData = {
          "imagePath": imagePath,
          "uploadedAt": "",
          "serverUrl": "",
        };
        List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
          state.wallImages,
        );
        images.add(imageData);
        final bool isCompleted = isMonitoringRequired
            ? state.videoPath.isNotEmpty && images.length >= 2
            : images.length >= 2;
        final Map<String, dynamic> wallData = {
          "wallPhoto": images,
          "isCompleted": isCompleted,
          "completedAt": isCompleted ? DateTime.now().toIso8601String() : null,
        };
        LogManager.traceEvent(
          gesture,
          "User picked and saved wall image within Execution Flow.",
        );
        await _updateWallData(id: wallID, wall: wallData);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> updateLengthOfWire({
    required String id,
    required String wireLength,
  }) async {
    final Map<String, dynamic> wireData = {"wireLength": wireLength};
    await _updateWallData(id: id, wall: wireData);
  }

  Future<void> pickVideo({
    required String id,
    required String folderAppendedPath,
    required bool isMonitoringRequired,
  }) async {
    state = state.copywith(uploadingVideo: true);
    try {
      _subscription = VVideoCompressor.progressStream.listen((progress) {
        state = state.copywith(compressionProgress: progress.progress);
      });
      final videoPath = await picker.pickAndSaveVideo(
        isLargeVideo: true,
        appendedPath: folderAppendedPath,
      );
      if (videoPath != null) {
        final List<String> vPaths = videoPath.split(",");
        if (state.videoPath.isNotEmpty) {
          final File video = File(state.videoPath);
          if (await video.exists()) {
            await video.delete();
          }
        }
        if (state.thumbnailPath.isNotEmpty) {
          final File thumbnail = File(state.thumbnailPath);
          if (await thumbnail.exists()) {
            await thumbnail.delete();
          }
        }
        final bool isCompleted = isMonitoringRequired
            ? state.videoPath.isNotEmpty && state.wallImages.length >= 2
            : state.wallImages.length >= 2;
        final Map<String, dynamic> videoData = {
          "monitoringVideo": {
            "videoPath": vPaths[0],
            "thumbnailPath": vPaths[1],
            "uploadedAt": "",
            "serverUrl": "",
          },
          "isCompleted": isCompleted,
          "completedAt": isCompleted ? DateTime.now().toIso8601String() : null,
        };
        LogManager.traceEvent(
          gesture,
          "User picked and saved monitoring video within Execution Flow.",
        );
        await _updateWallData(id: id, wall: videoData);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
      _subscription?.cancel();
      state = state.copywith(uploadingVideo: false);
    }
  }

  Future<void> pickPanelImage({required String folderAppendedPath}) async {
    try {
      final String? imagePath = await picker.pickAndSaveImage(
        appendedPath: folderAppendedPath,
      );
      if (imagePath != null) {
        final Map<String, dynamic> imageData = {
          "imagePath": imagePath,
          "uploadedAt": "",
          "serverUrl": "",
        };
        List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
          state.panelImages,
        );
        images.add(imageData);
        updatePanelImages(images);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> deleteWallImage({
    required String id,
    required int index,
    required bool isMonitoringRequired,
  }) async {
    try {
      List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
        state.wallImages,
      );
      final File file = File(images[index]["imagePath"]);
      if (await file.exists()) {
        await file.delete();
      }
      images.removeAt(index);
      final bool isCompleted = isMonitoringRequired
          ? state.videoPath.isNotEmpty && images.length >= 2
          : images.length >= 2;
      final Map<String, dynamic> wallData = {
        "wallPhoto": images,
        "isCompleted": isCompleted,
        "completedAt": isCompleted ? DateTime.now().toIso8601String() : null,
      };
      LogManager.traceEvent(
        gesture,
        "User deleted wall image at index $index within Execution Flow.",
      );
      _updateWallData(id: id, wall: wallData);
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> deletePanelImage({required int index}) async {
    try {
      List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
        state.panelImages,
      );
      final File file = File(images[index]["imagePath"]);
      if (await file.exists()) {
        await file.delete();
      }
      images.removeAt(index);
      updatePanelImages(images);
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  void updateSelectedCondition(List<Map<String, dynamic>> conditions) {
    state = state.copywith(selectedConditions: conditions);
  }

  void updatePanelImages(List<Map<String, dynamic>> images) {
    state = state.copywith(panelImages: images);
  }

  Future<void> goToPanelPage({
    required Map<String, dynamic> wallData,
    required Map<String, dynamic> panelData,
    required bool isSynced,
    required String folderAppendedPath,
  }) async {
    if (isSynced || (panelData["isCompleted"] ?? false)) {
      Head.to(
        AppPages.executionPanel,
        arguments: ExecutionPanelPageData(
          wallData: wallData,
          panelData: panelData,
          isSynced: isSynced,
          folderAppendedPath: folderAppendedPath,
        ),
      );
      return;
    }
    final code = await Head.to(AppPages.qrScanner);
    if (code.toString() == panelData["panelCode"]) {
      await Head.to(
        AppPages.executionPanel,
        arguments: ExecutionPanelPageData(
          wallData: wallData,
          panelData: panelData,
          isSynced: isSynced,
          folderAppendedPath: folderAppendedPath,
        ),
      );
      if (wallData["startedAt"] == null) {
        wallData["startedAt"] =
            wallData["startedAt"] ?? DateTime.now().toIso8601String();
        final String wallID = wallData["wallId"].toString();
        await _updateWallData(id: wallID, wall: wallData, showSnackBar: false);
      }
    } else if (code != null) {
      showCustomSnackBar(
        message: "Barcode mismatch — the scanned code doesn't match.",
      );
    }
  }

  void goToImageViewerPage(String imgPath) {
    Head.to(
      AppPages.imageViewer,
      arguments: VideoImageViewerData(path: imgPath),
    );
  }

  void goToVideoViewerPage(String filePath) {
    Head.to(
      AppPages.videoPlayer,
      arguments: VideoImageViewerData(path: filePath),
    );
  }

  //! Uploading Panel Data to server
  //
  Future<void> _uploadAndUpdatePanelFiles({
    required Map<String, dynamic> panel,
    required Map<String, dynamic> postData,
  }) async {
    final String panelID = panel["panelId"].toString();
    List<Map<String, dynamic>> panelImages =
        ((panel["panelImages"] ?? []) as List)
            .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
            .toList();
    for (int i = 0; i < panelImages.length; i++) {
      final String panelImage = panelImages[i]["imagePath"] ?? '';
      final String panelServerUrl = panelImages[i]["serverUrl"] ?? '';
      if (panelServerUrl.isEmpty) {
        final imageResult = await repository.uploadImage(
          path: panelImage,
          postData: postData,
        );
        await imageResult.fold(
          (failure) {
            showCustomSnackBar(
              message: failure.message ?? 'Failed to upload object image',
            );
          },
          (apiData) async {
            final String uploadedAt = DateTime.now().toIso8601String();
            panelImages[i]["uploadedAt"] = uploadedAt;
            panelImages[i]["serverUrl"] = (apiData["data"] as List).first;
            panel["panelImages"] = panelImages;
            await repository.updatePanelLocally(id: panelID, panel: panel);
          },
        );
      } else if (panelImage.isEmpty) {
        showCustomSnackBar(
          message: 'Please upload panel image at index: ${i + 1}',
        );
      }
    }
  }

  Future<void> _uploadRawData({
    required Map<String, dynamic> wall,
    required String panelID,
  }) async {
    final panelResult = repository.getLocalPanelById(panelID);
    await panelResult.fold(
      (planFailure) {
        showCustomSnackBar(
          message: planFailure.message ?? 'Failed to get panel data',
        );
      },
      (panelData) async {
        final bool panelImgNotUploaded =
            ((panelData["panelImages"] ?? []) as List).any(
              (p) => (p["serverUrl"]?.isEmpty ?? true) == true,
            );
        if (panelImgNotUploaded) {
          showCustomSnackBar(
            message:
                "All panel images are not uploaded to server. Please try again.",
          );
          return;
        }
        LogManager.traceEvent(
          gesture,
          "Uploading panel data to server for Panel ID: $panelID within Execution Flow.",
        );
        final List<String> remarkIDs = ((panelData["remark"] ?? []) as List)
            .map<String>((r) => r["id"].toString())
            .toList();
        final Map<String, dynamic> completeRoomData = {
          "panelId": panelID,
          "remakrs": remarkIDs.join(","),
          "panelPhoto": ((panelData["panelImages"] ?? []) as List)
              .map((p) => p["serverUrl"])
              .toList(),
          "wallId": wall["wallId"],
          "userId": userID,
        };
        final result = await repository.uploadPanelData(
          panelData: completeRoomData,
        );
        await result.fold(
          (failure) {
            showCustomSnackBar(
              message: failure.message ?? 'Failed to upload panel data.',
            );
          },
          (apiData) async {
            Map<String, dynamic> updatedPanel = Map<String, dynamic>.from(
              panelData,
            );
            updatedPanel.addAll({"isMobileSync": true});
            await repository.updatePanelLocally(
              id: panelID,
              panel: updatedPanel,
            );
            _getPanelsByIds(List<String>.from(wall["panelIDs"]));
            showCustomSnackBar(
              message:
                  apiData["message"] ?? 'Panel data uploaded successfully.',
            );
          },
        );
      },
    );
  }

  Future<void> postPanelData({
    required Map<String, dynamic> room,
    required Map<String, dynamic> schoolData,
    required Map<String, dynamic> wall,
    required Map<String, dynamic> panel,
  }) async {
    final bool isCompleted = panel["isCompleted"] ?? false;
    if (!isCompleted) {
      showCustomSnackBar(
        message: 'Please complete the panel data to continue with the upload.',
      );
      return;
    }
    final String name = "${panel["panelName"]}";
    state = state.copywith(uploadingPanel: true, panelName: name);
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(uploadingFiles: true);
      final Map<String, dynamic> wallPostData = {
        'SchoolCode': schoolData["schoolCode"],
        'PlanId': schoolData["planId"],
        'ProjectCode': schoolData["projectCode"],
        'UserId': userID,
        'RoomCode': room["mobileRoomCode"],
        'ProjectId': schoolData["projectId"],
        'WallCode': wall["mobileWallCode"],
      };
      await _uploadAndUpdatePanelFiles(panel: panel, postData: wallPostData);
      state = state.copywith(uploadingFiles: false);
      final String panelID = panel["panelId"].toString();
      await _uploadRawData(panelID: panelID, wall: wall);
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    state = state.copywith(uploadingPanel: false, panelName: "");
  }
}

final executionWallProvider =
    StateNotifierProvider<ExecutionWallStateNotifier, ExecutionWallState>(
      (ref) => sl<ExecutionWallStateNotifier>(),
    );
