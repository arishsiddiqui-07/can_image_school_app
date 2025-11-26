import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
// import '../../../../core/custom/custom.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'execution_project_repository.dart';
import 'execution_project_state.dart';

class ExecutionProjectStateNotifier
    extends StateNotifier<ExecutionProjectState> {
  final ExecutionProjectRepository repository;
  final ImageVideoPicker picker;
  ExecutionProjectStateNotifier({
    required this.repository,
    required this.picker,
  }) : super(const ExecutionProjectState());

  void goToRoomPage({required Map<String, dynamic> school}) {
    Head.to(
      AppPages.executionRoom,
      arguments: ExecutionRoomPageData(
        school: school,
        folderAppendedPath:
            "Execution/${school["projectId"]}/${school["planId"]}",
      ),
    );
  }

  void updateSelectedProjectName(String name) {
    state = state.copywith(selectedProjectName: name);
  }

  Future<void> pickImage(Map<String, dynamic> planData) async {
    final String wccImgPath = planData["wccPhoto"]?["imagePath"] ?? "";
    try {
      final imagePath = await picker.pickAndSaveImage(
        appendedPath:
            "Execution/${planData["projectId"]}/${planData["planId"]}",
      );
      if (imagePath != null) {
        if (wccImgPath.isNotEmpty) {
          final File image = File(wccImgPath);
          if (await image.exists()) {
            await image.delete();
          }
        }
        planData["wccPhoto"] = {
          "imagePath": imagePath,
          "uploadedAt": "",
          "serverUrl": "",
        };
        final storeResult = await repository.createPlanLocally(
          id: planData["planId"].toString(),
          plan: planData,
        );
        storeResult.fold(
          (failure) {
            showCustomSnackBar(
              message:
                  failure.message ??
                  'Failed to store plan with ID : ${planData["planId"]}',
            );
          },
          (_) {
            loadPlansByProjectID(projectID: planData["projectId"]);
          },
        );
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  void loadPlansByProjectID({required int projectID}) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalPlans();
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        final List<Map<String, dynamic>> plansByID = apiData
            .where((p) => p["projectId"] == projectID)
            .toList();
        state = state.copywith(status: ApiStatus.success, plans: plansByID);
      },
    );
  }

  Future<void> loadProjectsandPlans({bool isRefreshing = false}) async {
    state = state.copywith(status: ApiStatus.loading);
    await _loadProjects(isRefreshing: isRefreshing);
    await _loadPlans(isRefreshing: isRefreshing);
    state = state.copywith(status: ApiStatus.initial);
  }

  Future<void> _loadProjects({bool isRefreshing = false}) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final result = await repository.getProjects(userID);
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          final List<Map<String, dynamic>> allProjects =
              List<Map<String, dynamic>>.from(apiData["data"]);
          for (Map<String, dynamic> project in allProjects) {
            final storeResult = await repository.createProjectLocally(
              id: project["projectId"].toString(),
              project: project,
            );
            storeResult.fold((failure) {
              showCustomSnackBar(
                message:
                    failure.message ??
                    'Failed to store project with ID : ${project["projectId"]}',
              );
            }, (_) {});
          }
        },
      );
    }
    if (isRefreshing && !isConnected) {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    final localResult = repository.getLocalProjects();
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(projects: apiData);
      },
    );
  }

  Future<void> _loadPlans({bool isRefreshing = false}) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final result = await repository.getPlans(userID);
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          final List<Map<String, dynamic>> allPlans =
              List<Map<String, dynamic>>.from(apiData["data"]);
          for (Map<String, dynamic> plan in allPlans) {
            _storePlan(plan);
          }
        },
      );
    }
    if (isRefreshing && !isConnected) {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
  }

  Future<void> _storePlan(Map<String, dynamic> plan) async {
    final List<Map<String, dynamic>> allRooms = List<Map<String, dynamic>>.from(
      plan["roomDetails"],
    );
    final List<String> roomIDs = allRooms
        .map<String>((r) => r["roomId"].toString())
        .toList();
    for (Map<String, dynamic> room in allRooms) {
      room.addAll({
        "schoolId": plan["schoolId"],
        "isRework": plan["isRework"] ?? false,
      });
      await _storeRoom(room);
    }
    plan.remove("roomDetails");
    plan.addAll({"roomIDs": roomIDs});
    final storeResult = await repository.createPlanLocally(
      id: plan["planId"].toString(),
      plan: plan,
    );
    storeResult.fold((failure) {
      showCustomSnackBar(
        message:
            failure.message ??
            'Failed to store plan with ID : ${plan["planId"]}',
      );
    }, (_) {});
  }

  Future<void> _storeRoom(Map<String, dynamic> room) async {
    final List<Map<String, dynamic>> allWalls = List<Map<String, dynamic>>.from(
      room["wallDetails"],
    );
    final List<String> wallIDs = allWalls
        .map<String>((w) => w["wallId"].toString())
        .toList();
    for (Map<String, dynamic> wall in allWalls) {
      wall.addAll({
        "roomId": room["roomId"],
        "isRework": room["isRework"] ?? false,
      });
      await _storeWall(wall);
    }
    room.remove("wallDetails");
    room.addAll({
      "wallIDs": wallIDs,
      "createdAt": DateTime.now().toIso8601String(),
    });
    final String roomID = room["roomId"].toString();
    final roomResult = repository.getLocalRoomByRoomId(roomID);
    await roomResult.fold(
      (_) async {
        await _addRoomLocally(id: roomID, room: room);
      },
      (oldRoom) async {
        if (oldRoom["isRework"] != room["isRework"]) {
          await repository.deleteLocalRoom(roomID);
        }
        await _addRoomLocally(id: roomID, room: room);
      },
    );
  }

  Future<void> _addRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    final storeResult = await repository.createRoomLocally(id: id, room: room);
    storeResult.fold((failure) {
      showCustomSnackBar(
        message:
            failure.message ??
            'Failed to store room with ID : ${room["roomId"]}',
      );
    }, (_) {});
  }

  Future<void> _storeWall(Map<String, dynamic> wall) async {
    final List<Map<String, dynamic>> allPanels =
        List<Map<String, dynamic>>.from(wall["panelData"]);
    final List<String> panelIDs = allPanels
        .map<String>((p) => p["panelId"].toString())
        .toList();
    for (Map<String, dynamic> panel in allPanels) {
      panel.addAll({
        "wallId": wall["wallId"],
        "isRework": wall["isRework"] ?? false,
      });
      await _storePanel(panel);
    }
    wall.remove("panelData");
    wall.addAll({"panelIDs": panelIDs});
    final String wallID = wall["wallId"].toString();
    final wallResult = repository.getLocalWallByWallId(wallID);
    await wallResult.fold(
      (_) async {
        await _addWallLocally(id: wallID, wall: wall);
      },
      (oldWall) async {
        if (oldWall["isRework"] != wall["isRework"]) {
          await repository.deleteLocalWall(wallID);
        }
        await _addWallLocally(id: wallID, wall: wall);
      },
    );
  }

  Future<void> _addWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    wall.addAll({"isCompleted": wall["isMobileSync"] ?? false});
    final storeResult = await repository.createWallLocally(id: id, wall: wall);
    storeResult.fold((failure) {
      showCustomSnackBar(
        message:
            failure.message ??
            'Failed to store wall with ID : ${wall["wallId"]}',
      );
    }, (_) {});
  }

  Future<void> _storePanel(Map<String, dynamic> panel) async {
    // CustomLogger.p("Visiting Store plan for ID : ${panel["panelId"]}");
    final String panelID = panel["panelId"].toString();
    final panelResult = repository.getLocalPanelByPanelId(panelID);
    await panelResult.fold(
      (_) async {
        await _addPanelLocally(id: panelID, panel: panel);
      },
      (oldPanel) async {
        if (oldPanel["isRework"] != panel["isRework"]) {
          await repository.deleteLocalPanel(panelID);
        }
        await _addPanelLocally(id: panelID, panel: panel);
      },
    );
  }

  Future<void> _addPanelLocally({
    required String id,
    required Map<String, dynamic> panel,
  }) async {
    panel.addAll({"isCompleted": panel["isMobileSync"] ?? false});
    final storeResult = await repository.createPanelLocally(
      id: id,
      panel: panel,
    );
    storeResult.fold((failure) {
      showCustomSnackBar(
        message:
            failure.message ??
            'Failed to store panel with ID : ${panel["panelId"]}',
      );
    }, (_) {});
  }
}

final executionProjectProvider =
    StateNotifierProvider<ExecutionProjectStateNotifier, ExecutionProjectState>(
      (ref) => sl<ExecutionProjectStateNotifier>(),
    );
