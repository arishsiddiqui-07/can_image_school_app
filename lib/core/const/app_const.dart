import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'color_const.dart';

// Declare variables that can globally used through out the App.

final GlobalKey<ScaffoldMessengerState> messangerKey =
    GlobalKey<ScaffoldMessengerState>();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

enum ApiStatus { initial, loading, success, error }

double? screenHeight;
double? pendingScreenHeight;
double? screenWidth;
String userID = "";
String userName = "";
String profilePicPath = "";
//! Master DB Data
List<Map<String, dynamic>> roomTypes = [];
List<String> floorTypes = [
  'Ground Floor',
  'First Floor',
  'Second Floor',
  'Third Floor',
  'Fourth Floor',
  'Fifth Floor',
  'Above Fifth Floor',
];
List<Map<String, dynamic>> wallConditions = [];
List<Map<String, dynamic>> billableObjects = [];
List<Map<String, dynamic>> nonBillableObjects = [];
List<Map<String, dynamic>> executionRemarks = [];
const String gesture = "gesture";
//* End

const String masterBox = "masterBox";
//! Keys in master DB
const String roomTypeKey = "roomType";
const String conditionTypeKey = "conditionType";
const String billableObjectTypeKey = "billableObjectType";
const String nonBillableObjectTypeKey = "nonBillableObjectType";
const String executionRemarkKey = "executionRemark";
//* End
const String userBox = "userBox";
const String userLanguage = "userLanguage";
const String userDataKey = "userData";
const String logUploadedAtKey = "logUploadedAt";
//# Pre Recce Table
const String preRecceProjectBox = "preRecceProjectBox";
const String preReccePlanBox = "preReccePlanBox";
const String preRecceWallBox = "preRecceWallBox";
const String preRecceRoomBox = "preRecceRoomBox";
const String preRecceObjectBox = "preRecceObjectBox";
//# Execution Table
const String executionProjectBox = "executionProjectBox";
const String executionPlanBox = "executionPlanBox";
const String executionWallBox = "executionWallBox";
const String executionRoomBox = "executionRoomBox";
const String executionPanelBox = "executionPanelBox";
//# Post Recce Table
const String postRecceProjectBox = "postRecceProjectBox";
const String postReccePlanBox = "postReccePlanBox";
const String postRecceWallBox = "postRecceWallBox";
const String postRecceRoomBox = "postRecceRoomBox";
const String postReccePanelBox = "postReccePanelBox";
//# Other Table
const String otherProjectBox = "otherProjectBox";
const String otherPlanBox = "otherPlanBox";
const String otherRoomBox = "otherRoomBox";
const String otherWallBox = "otherWallBox";
// const String otherPanelBox = "otherPanelBox";

const LinearGradient lightYellowGradient = LinearGradient(
  colors: [ColorsConst.white, ColorsConst.lightYellow],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);
const LinearGradient lightIndigoGradient = LinearGradient(
  colors: [ColorsConst.white, ColorsConst.lightIndigo],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

final OutlineInputBorder borderDeco = OutlineInputBorder(
  borderRadius: BorderRadius.circular(8.0),
  borderSide: const BorderSide(color: ColorsConst.violet, width: 1.0),
);

class AppConst {
  AppConst._();

  static late final String _baseUrl;
  static late final String _deviceID;
  static late final String _appStoragePath;
  static late final int _androidSDK;
  static late final String _imgBaseUrl;
  static late final String _appVersion;

  //! Getter of Application
  static String get baseUrl => _baseUrl;
  static String get deviceID => _deviceID;
  static String get appStoragePath => _appStoragePath;
  static int get androidSDK => _androidSDK;
  static String get imgBaseUrl => _imgBaseUrl;
  static String get appVersion => _appVersion;

  static Future<void> init() async {
    await dotenv.load(fileName: ".env");
    final deviceInfo = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();
    _appVersion = "${packageInfo.version}(${packageInfo.buildNumber})";
    String? appPath;
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      _androidSDK = androidInfo.version.sdkInt;
      _deviceID = _androidSDK < 29 ? androidInfo.fingerprint : androidInfo.id;
      final dir = await getExternalStorageDirectory();
      if (dir != null) {
        print("Def Path : ${dir.path}");
        String tempAppPath = "";
        final List<String> paths = dir.path.split("/");
        for (String p in paths) {
          if (p.isNotEmpty) {
            tempAppPath += "/$p";
          }
          if (p == "0") {
            break;
          }
        }
        appPath = _androidSDK >= 29 && _androidSDK <= 32
            ? "${dir.path}/CanImage"
            : "$tempAppPath/CanImage";
        print("Storage Path : $appPath");
      }
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      _deviceID = iosInfo.identifierForVendor ?? "";
      final dir = await getLibraryDirectory();
      appPath = "${dir.path}/CanImage";
    }
    final envBaseUrl = dotenv.env['BASE_URL'];
    final envImgBaseUrl = dotenv.env['IMG_BASE_URL'];

    if (envBaseUrl == null || envBaseUrl.isEmpty) {
      throw Exception("BASE_URL is not defined in .env file");
    } else if (appPath == null || appPath.isEmpty) {
      throw Exception("Unable to locate the app storage directory.");
    } else if (envImgBaseUrl == null || envImgBaseUrl.isEmpty) {
      throw Exception("IMG_BASE_URL is not defined in .env file");
    }

    _baseUrl = envBaseUrl;
    _appStoragePath = appPath;
    _imgBaseUrl = envImgBaseUrl;
  }
}
