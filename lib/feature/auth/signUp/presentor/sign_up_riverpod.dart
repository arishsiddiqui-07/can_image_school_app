import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'sign_up_repository.dart';
import 'sign_up_state.dart';

class SignUpStateNotifier extends StateNotifier<SignUpState> {
  final SignUpRepository repository;
  final ImageVideoPicker picker;
  SignUpStateNotifier({required this.repository, required this.picker})
    : super(const SignUpState());

  Future<void> gotoImageViewer() async {
    Head.to(
      AppPages.imageViewer,
      arguments: VideoImageViewerData(path: state.profilePicPath),
    );
  }

  Future<void> pickProfileImage() async {
    state = state.copywith(status: ApiStatus.loading);
    final String? imgPath = await picker.pickImage(source: ImageSource.camera);
    if (imgPath == null) {
      showCustomSnackBar(
        message: 'Failed to capture profile picture. Please try again.',
      );
    } else {
      state = state.copywith(profilePicPath: imgPath);
    }
    state = state.copywith(status: ApiStatus.initial);
  }

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required String password,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    if (state.profilePicPath.isEmpty) {
      showCustomSnackBar(message: 'Please upload your profile picture.');
      state = state.copywith(status: ApiStatus.initial);
      return;
    }
    final signUpData = {
      "firstName": firstName,
      "lastName": lastName,
      "phone": mobileNumber,
      "password": password,
      "uid": AppConst.deviceID,
    };
    LogManager.traceEvent(
      gesture,
      "User initiated the account creation process.",
    );
    final profilePicResult = await repository.uploadProfilePic(
      path: state.profilePicPath,
    );
    await profilePicResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (_) async {
        final result = await repository.signUp(signUpData);
        await result.fold(
          (failure) {
            state = state.copywith(status: ApiStatus.error);
            showCustomSnackBar(message: failure.message ?? 'An error occurred');
          },
          (apiData) async {
            final updateSignUpData = {
              "id": apiData["data"]?["id"] ?? "",
              "uid": AppConst.deviceID,
            };
            final updateResult = await repository.updateSignUp(
              updateSignUpData,
            );
            updateResult.fold(
              (failure) {
                state = state.copywith(status: ApiStatus.error);
                showCustomSnackBar(
                  message: failure.message ?? 'An error occurred',
                );
              },
              (apiData) {
                state = state.copywith(status: ApiStatus.success);
                showCustomSnackBar(message: 'Registration successful!');
                Head.offAll(AppPages.login);
              },
            );
          },
        );
      },
    );
  }
}

final signUpProvider = StateNotifierProvider<SignUpStateNotifier, SignUpState>(
  (ref) => sl<SignUpStateNotifier>(),
);
