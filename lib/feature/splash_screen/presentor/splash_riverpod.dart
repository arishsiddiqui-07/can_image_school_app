import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../injection_container.dart';
import '../../../config/local_storage/app_local_prefs.dart';
import '../../../core/const/app_const.dart';

class SplashStateNotifier extends StateNotifier<void> {
  final AppLocalPrefs userDBPref;
  SplashStateNotifier({required this.userDBPref}) : super(null);

  String? getStoredLanguage() {
    final data = userDBPref.read(userLanguage);
    return data?[userLanguage];
  }

  void goToNextPage() async {
    await Future.delayed(const Duration(seconds: 2));
    final data = userDBPref.read(userLanguage);
    final userData = userDBPref.read(userDataKey);
    if (data == null) {
      Head.offAll(AppPages.language);
      return;
    } else if (userData != null && userData.isNotEmpty) {
      final DateTime loggedInDate = DateTime.parse(userData["loggedInAt"]);
      final DateTime now = DateTime.now();
      final difference = now.difference(loggedInDate);
      if (difference.inDays > 30) {
        Head.offAll(AppPages.login);
        return;
      }
      userID = userData["id"].toString();
      userName = "${userData["firstName"]} ${userData["lastName"]}";
      profilePicPath = userData["profilePic"] ?? "";
      Head.offAll(AppPages.home);
      return;
    } else {
      Head.offAll(AppPages.login);
      return;
    }
  }
}

final splashProvider = StateNotifierProvider<SplashStateNotifier, void>(
  (ref) => sl<SplashStateNotifier>(),
);
