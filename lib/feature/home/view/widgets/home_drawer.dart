import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../presentor/home_riverpod.dart';

class HomeDrawer extends ConsumerWidget {
  HomeDrawer({super.key});

  final List<Map<String, dynamic>> menu = [
    {"name": "Profile", "pageName": AppPages.profile},
    {
      "name": "Change Language",
      "pageName": AppPages.language,
      "argument": true,
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(homeProvider.notifier);
    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Image.asset(
                      AssetImages.canImageLogo,
                      width: screenWidth! * 0.3,
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Head.back(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              Expanded(
                child: ListView.builder(
                  itemCount: menu.length,
                  itemBuilder: (context, index) => ListTile(
                    onTap: () {
                      Head.back();
                      Head.to(
                        menu[index]["pageName"],
                        arguments: menu[index]["argument"],
                      );
                    },
                    title: Text(
                      menu[index]["name"],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: ColorsConst.textDarkBlack,
                      ),
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              ListTile(
                onTap: notifier.logOut,
                title: const Row(
                  spacing: 8.0,
                  children: [
                    Icon(Icons.logout_rounded, color: ColorsConst.warningRed),
                    Expanded(
                      child: Text(
                        'Log out',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: ColorsConst.warningRed,
                        ),
                      ),
                    ),
                  ],
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
