import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'other_wall_repository.dart';
import 'other_wall_state.dart';

class OtherWallStateNotifier extends StateNotifier<OtherWallState> {
  final OtherWallRepository repository;
  final ImageVideoPicker picker;
  OtherWallStateNotifier({required this.repository, required this.picker})
    : super(const OtherWallState());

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
        // _getPanelsByIds(List<String>.from(data["panelIDs"]));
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
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    wall["startedAt"] = wall["startedAt"] ?? DateTime.now().toIso8601String();
    final localResult = await repository.updateWallLocally(id: id, wall: wall);
    await localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        getWallData(wallID: id);
        state = state.copywith(status: ApiStatus.success);
        showCustomSnackBar(
          message: 'Wall details have been successfully updated.',
        );
      },
    );
  }

  // Future<void> updatePanel({required String id, required String wallID}) async {
  //   state = state.copywith(status: ApiStatus.loading);
  //   if (state.panelImages.length < 2) {
  //     showCustomSnackBar(
  //       message: "Please upload at least 2 panel images to continue.",
  //     );
  //     state = state.copywith(status: ApiStatus.initial);
  //     return;
  //   }
  //   final Map<String, dynamic> panelAdditionalData = {
  //     "remark": state.selectedConditions,
  //     "panelImagesToUpload": state.panelImages,
  //     "isCompleted": true,
  //   };
  //   final storeResult = await repository.updatePanelLocally(
  //     id: id,
  //     panel: panelAdditionalData,
  //   );
  //   storeResult.fold(
  //     (failure) {
  //       showCustomSnackBar(
  //         message: failure.message ?? 'Failed to update panel with ID : $id',
  //       );
  //       state = state.copywith(status: ApiStatus.error);
  //     },
  //     (_) {
  //       showCustomSnackBar(
  //         message: "Panel details have been updated successfully.",
  //       );
  //       state = state.copywith(status: ApiStatus.success);
  //       getWallData(wallID: wallID);
  //     },
  //   );
  // }

  // void _getPanelsByIds(List<String> ids) {
  //   final storeResult = repository.getLocalPanelsByPanelIds(ids);
  //   storeResult.fold(
  //     (failure) {
  //       showCustomSnackBar(
  //         message: failure.message ?? 'Failed to get objects data',
  //       );
  //     },
  //     (data) {
  //       state = state.copywith(panels: data);
  //     },
  //   );
  // }

  Future<void> pickWallImage({
    required String wallID,
    required String folderAppendedPath,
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
        final bool isCompleted = images.length >= 2;
        final Map<String, dynamic> wallData = {
          "wallPhoto": images,
          "isCompleted": isCompleted,
          "completedAt": isCompleted ? DateTime.now().toIso8601String() : null,
        };
        LogManager.traceEvent(
          gesture,
          "User selected an image of the wall — saved locally under the Other flow.",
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

  Future<void> deleteWallImage({required String id, required int index}) async {
    try {
      List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
        state.wallImages,
      );
      final File file = File(images[index]["imagePath"]);
      if (await file.exists()) {
        await file.delete();
      }
      images.removeAt(index);
      final bool isCompleted = images.length >= 2;
      final Map<String, dynamic> wallData = {
        "wallPhoto": images,
        "isCompleted": isCompleted,
        "completedAt": isCompleted ? DateTime.now().toIso8601String() : null,
      };
      LogManager.traceEvent(
        gesture,
        "User deleted an image of the wall at index $index within the Other flow.",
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

  void updateUploadedPanelImages(List<String> images) {
    state = state.copywith(uploadedPanelImages: images);
  }

  void goToPanelPage({
    required Map<String, dynamic> wallData,
    required Map<String, dynamic> panelData,
    required bool isSynced,
    required String folderAppendedPath,
  }) {
    Head.to(
      AppPages.postReccePanel,
      arguments: CommonPanelPageData(
        wallData: wallData,
        panelData: panelData,
        isSynced: isSynced,
        folderAppendedPath: folderAppendedPath,
      ),
    );
  }

  void goToImageViewerPage(String imgPath, {bool? isNetwork}) {
    Head.to(
      AppPages.imageViewer,
      arguments: VideoImageViewerData(
        path: imgPath,
        isNetwork: isNetwork ?? false,
      ),
    );
  }

  void goToVideoViewerPage(String filePath) {
    Head.to(
      AppPages.videoPlayer,
      arguments: VideoImageViewerData(path: filePath),
    );
  }
}

final postRecceWallProvider =
    StateNotifierProvider<OtherWallStateNotifier, OtherWallState>(
      (ref) => sl<OtherWallStateNotifier>(),
    );
