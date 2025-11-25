import 'package:flutter/material.dart';

import '../../../core/const/app_const.dart';
import '../../../core/const/asset_const.dart';
import '../../../core/const/color_const.dart';
import '../../../core/custom/custom.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Profile"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Container(
                width: screenWidth! * 0.4,
                height: screenWidth! * 0.4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: profilePicPath.isNotEmpty
                        ? NetworkImage(profilePicPath)
                        : const AssetImage(AssetImages.man),
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              _KeyValueText(heading: "Username", value: userName),
              const SizedBox(height: 16.0),
              _KeyValueText(heading: "User ID", value: userID),
              const SizedBox(height: 16.0),
              _KeyValueText(heading: "Device ID", value: AppConst.deviceID),
              const SizedBox(height: 16.0),
              _KeyValueText(heading: "App Version", value: AppConst.appVersion),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyValueText extends StatelessWidget {
  final String heading;
  final String value;
  const _KeyValueText({required this.heading, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        border: const Border(
          bottom: BorderSide(color: ColorsConst.purple, width: 2.0),
        ),
        color: ColorsConst.lightPurple,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$heading : ",
            style: const TextStyle(
              fontSize: 16.0,
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16.0,
                color: ColorsConst.textBlack,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
