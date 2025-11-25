import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'login_repository.dart';
import 'login_state.dart';

class LoginStateNotifier extends StateNotifier<LoginState> {
  final LoginRepository repository;
  LoginStateNotifier({required this.repository}) : super(const LoginState());

  void updateRememberMe(bool? val) {
    state = state.copywith(rememberMe: val);
  }

  Future<void> login({required String cred, required String password}) async {
    state = state.copywith(status: ApiStatus.loading);
    final loginData = {
      "loginid": cred,
      "password": password,
      "uid": AppConst.deviceID,
    };
    LogManager.traceEvent(gesture, "User attempted to log in.");
    final result = await repository.login(loginData);
    await result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        Map<String, dynamic> userData = Map<String, dynamic>.from(
          apiData["data"],
        );
        userID = userData["id"].toString();
        userName = "${userData["firstName"]} ${userData["lastName"]}";
        profilePicPath = userData["profilePic"] ?? "";
        final String loggedInAt = DateTime.now().toIso8601String();
        userData.addAll({"loggedInAt": loggedInAt});
        final localResult = await repository.updateLocalUserData(userData);
        localResult.fold((failure) {
          showCustomSnackBar(
            message: failure.message ?? 'Failed to update user data locally',
          );
        }, (_) {});
        state = state.copywith(status: ApiStatus.success);
        Head.offAll(AppPages.home);
      },
    );
  }
}

final loginProvider = StateNotifierProvider<LoginStateNotifier, LoginState>(
  (ref) => sl<LoginStateNotifier>(),
);
