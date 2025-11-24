import 'package:can_image/core/custom/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/color_const.dart';
import '../../../config/multi_language/multi_language.dart';
import '../presentor/language_riverpod.dart';

class LanguagePage extends ConsumerStatefulWidget {
  final bool fromHomePage;
  const LanguagePage({this.fromHomePage = false, super.key});

  @override
  ConsumerState<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends ConsumerState<LanguagePage> {
  final availableLanguages = <Map<String, dynamic>>[
    {"name": "English", "locale": const Locale('en')},
    {"name": "हिन्दी", "locale": const Locale('hi')}, // Hindi
    {"name": "मराठी", "locale": const Locale('mr')}, // Marathi
    {"name": "বাংলা", "locale": const Locale('bn')}, // Bengali
    {"name": "தமிழ்", "locale": const Locale('ta')}, // Tamil
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer(
          builder: (context, ref, _) {
            final loc = ref.watch(localizationProvider);
            final state = ref.watch(languageProvider);
            final notifier = ref.read(languageProvider.notifier);
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    loc.translate(TranslationConst.chooseLan),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.w600,
                      color: ColorsConst.black,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      itemCount: availableLanguages.length,
                      itemBuilder: (context, index) {
                        final bool isSelected =
                            state.selectedLangugae["name"].toString() ==
                            availableLanguages[index]["name"].toString();
                        return ListTile(
                          onTap: () {
                            notifier.selectLangugae(availableLanguages[index]);
                            ref.read(localeProvider.notifier).state =
                                availableLanguages[index]["locale"] as Locale;
                          },
                          title: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                color: isSelected
                                    ? ColorsConst.violet
                                    : ColorsConst.iconGrey,
                                size: 20.0,
                              ),
                              const SizedBox(width: 16.0),
                              Expanded(
                                child: Text(
                                  availableLanguages[index]["name"].toString(),
                                  style: const TextStyle(
                                    color: ColorsConst.textBlack,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  CustomButton(
                    disable: state.selectedLangugae.isEmpty,
                    name: "Continue",
                    onTap: () => notifier.onContinueTap(
                      fromHomePage: widget.fromHomePage,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
