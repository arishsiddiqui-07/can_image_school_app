import 'package:flutter/material.dart';

import '../../core/const/app_const.dart';
import '../../core/logManager/log_manager.dart';

class AppPages {
  static const String splash = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String signUp = '/signUp';
  static const String forgotPassword = '/forgotPassword';
  static const String setPassword = '/setPassword';
  static const String verifyOtp = '/verifyOtp';
  static const String language = '/language';
  static const String videoPlayer = '/videoPlayer';
  static const String imageViewer = '/imageViewer';
  //* Pre Recce
  static const String preRecceProject = '/preRecceProject';
  static const String consentForm = '/consentForm';
  static const String uploadVriImages = '/uploadVriImages';
  static const String preRecceRoom = '/preRecceRoom';
  static const String preRecceRoomDetail = '/preRecceRoomDetail';
  static const String preRecceWall = '/preRecceWall';
  static const String addWallObject = '/addWallObject';
  //* Execution
  static const String executionProject = '/executionProject';
  static const String executionRoom = '/executionRoom';
  static const String executionRoomDetail = '/executionRoomDetail';
  static const String executionWall = '/executionWall';
  static const String qrScanner = '/qrScanner';
  static const String executionPanel = '/executionPanel';
  //* Post Recce
  static const String postRecceProject = '/postRecceProject';
  static const String postRecceRoom = '/postRecceRoom';
  static const String postRecceRoomDetail = '/postRecceRoomDetail';
  static const String postRecceWall = '/postRecceWall';
  static const String postReccePanel = '/postReccePanel';
  //* Other
  static const String otherProject = '/otherProject';
  static const String otherRoom = '/otherRoom';
  static const String otherRoomDetail = '/otherRoomDetail';
  static const String otherWall = '/otherWall';
  // static const String otherPanel = '/otherPanel';
  //* Extra
  static const String raiseTicket = '/raiseTicket';
  static const String raiseTicketHistory = '/raiseTicketHistory';
  static const String stockModule = '/stockModule';
  static const String inventoryDetail = '/inventoryDetail';
  static const String profile = '/profile';
}

class Head {
  static final String _event = "navigation";

  static Future<Object?> to(String pageName, {Object? arguments}) {
    LogManager.traceEvent(_event, 'Navigated to $pageName');
    return navigatorKey.currentState!.pushNamed(pageName, arguments: arguments);
  }

  static Future<Object?> off(String pageName, {Object? arguments}) {
    LogManager.traceEvent(_event, "Replaced current page with $pageName");
    return navigatorKey.currentState!.pushReplacementNamed(
      pageName,
      arguments: arguments,
    );
  }

  static Future<Object?> offAll(String pageName, {Object? arguments}) {
    LogManager.traceEvent(
      _event,
      "Cleared navigation stack and navigated to $pageName",
    );
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      pageName,
      (_) => false,
      arguments: arguments,
    );
  }

  static void back([Object? result]) {
    LogManager.traceEvent(_event, "Navigated back to previous page");
    return navigatorKey.currentState!.pop(result);
  }

  static void backUntil(String pageName) {
    LogManager.traceEvent(_event, "Navigated back until reaching $pageName");
    return navigatorKey.currentState!.popUntil(ModalRoute.withName(pageName));
  }
}
