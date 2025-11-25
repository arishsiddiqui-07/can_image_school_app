import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class SignUpState extends Equatable {
  final ApiStatus status;
  final bool isAccepted;
  final String profilePicPath;
  const SignUpState({
    this.status = ApiStatus.initial,
    this.isAccepted = false,
    this.profilePicPath = "",
  });

  SignUpState copywith({
    ApiStatus? status,
    bool? isAccepted,
    String? profilePicPath,
  }) {
    return SignUpState(
      status: status ?? this.status,
      isAccepted: isAccepted ?? this.isAccepted,
      profilePicPath: profilePicPath ?? this.profilePicPath,
    );
  }

  @override
  List<Object?> get props => [status, isAccepted, profilePicPath];
}
