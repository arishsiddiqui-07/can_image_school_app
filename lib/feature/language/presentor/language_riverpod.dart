import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../injection_container.dart';
import '../../../config/local_storage/app_local_prefs.dart';
import '../../../config/navigation/navigator.dart';
import '../../../core/const/app_const.dart';
import '../../../core/logManager/log_manager.dart';
import 'language_state.dart';

class LanguageStateNotifier extends StateNotifier<LanguageState> {
  final AppLocalPrefs userDBPref;
  LanguageStateNotifier({required this.userDBPref})
    : super(const LanguageState());

  void selectLangugae(Map<String, dynamic> language) {
    state = state.copywith(selectedLangugae: language);
  }

  void onContinueTap({required bool fromHomePage}) async {
    final Locale selectedLocale = state.selectedLangugae["locale"] as Locale;
    LogManager.traceEvent(
      gesture,
      "App language updated based on user selection.",
    );
    await userDBPref.createOrUpdate(userLanguage, <String, dynamic>{
      userLanguage: selectedLocale.languageCode,
    });
    fromHomePage ? Head.back() : Head.off(AppPages.login);
  }
}

final languageProvider =
    StateNotifierProvider<LanguageStateNotifier, LanguageState>(
      (ref) => sl<LanguageStateNotifier>(),
    );
