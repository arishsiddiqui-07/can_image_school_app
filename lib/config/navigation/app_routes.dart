import 'package:can_image/feature/pre-recce/project/view/upload_vri_images_page.dart';
import 'package:flutter/material.dart';

import '../../core/custom/custom.dart';
import '../../feature/auth/forgot_password/view/forgot_password_page.dart';
import '../../feature/auth/login/view/login_page.dart';
import '../../feature/auth/set_password/view/set_password_page.dart';
import '../../feature/auth/signUp/view/sign_up_page.dart';
import '../../feature/auth/verify_otp/view/verify_otp_page.dart';
import '../../feature/execution/project/view/execution_project_page.dart';
import '../../feature/execution/room/view/execution_room_detail_page.dart';
import '../../feature/execution/room/view/execution_room_page.dart';
import '../../feature/execution/wall/view/execution_panel_page.dart';
import '../../feature/execution/wall/view/execution_wall_page.dart';
import '../../feature/execution/wall/view/qr_scanner_page.dart';
import '../../feature/home/view/home_page.dart';
import '../../feature/home/view/profile_page.dart';
import '../../feature/language/view/language_page.dart';
import '../../feature/other/project/view/other_project_page.dart';
import '../../feature/other/room/view/other_room_detail_page.dart';
import '../../feature/other/room/view/other_room_page.dart';
// import '../../feature/other/wall/view/other_panel_page.dart';
import '../../feature/other/wall/view/other_wall_page.dart';
import '../../feature/post_recce/project/view/post_recce_project_page.dart';
import '../../feature/post_recce/room/view/post_recce_room_detail_page.dart';
import '../../feature/post_recce/room/view/post_recce_room_page.dart';
import '../../feature/post_recce/wall/view/post_recce_panel_page.dart';
import '../../feature/post_recce/wall/view/post_recce_wall_page.dart';
import '../../feature/pre-recce/project/view/consent_form_page.dart';
import '../../feature/pre-recce/project/view/project_page.dart';
import '../../feature/pre-recce/room/view/room_detail_page.dart';
import '../../feature/pre-recce/room/view/room_page.dart';
import '../../feature/pre-recce/wall/view/add_object_page.dart';
import '../../feature/pre-recce/wall/view/wall_page.dart';
import '../../feature/raise_issue/view/raise_issue_form_page.dart';
import '../../feature/raise_issue/view/raise_issue_history_page.dart';
import '../../feature/splash_screen/view/splash_page.dart';
import '../../feature/stock_module/view/stock_detail_page.dart';
import '../../feature/stock_module/view/stock_module_page.dart';
import '../../feature/video_image_viewer/image_viewer.dart';
import '../../feature/video_image_viewer/video_player.dart';
import 'app_navigation.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppPages.splash => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const SplashPage(),
      ),
      AppPages.login => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const LoginPage(),
      ),
      AppPages.signUp => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          return const SignUpPage();
        },
      ),
      AppPages.forgotPassword => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const ForgotPasswordPage(),
      ),
      AppPages.setPassword => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) =>
            SetPasswordPage(userId: settings.arguments as String),
      ),
      AppPages.verifyOtp => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final data = settings.arguments as VerifyOtpPageData;
          return VerifyOtpPage(mobileNo: data.mobileNo, userID: data.userID);
        },
      ),
      AppPages.home => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const HomePage(),
      ),
      AppPages.language => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) =>
            LanguagePage(fromHomePage: (settings.arguments ?? false) as bool),
      ),
      // Pre Recce Navigations
      AppPages.preRecceProject => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const ProjectPage(),
      ),
      AppPages.consentForm => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => ConsentFormPage(
          schoolData: settings.arguments as Map<String, dynamic>,
        ),
      ),
      AppPages.uploadVriImages => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => UploadVriImagesPage(
          schoolData: settings.arguments as Map<String, dynamic>,
        ),
      ),
      AppPages.preRecceWall => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceWallPageData data =
              settings.arguments as PreRecceWallPageData;
          return WallPage(
            roomData: data.roomData,
            wallData: data.wallData,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.addWallObject => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceAddObjectPageData data =
              settings.arguments as PreRecceAddObjectPageData;
          return AddObjectPage(
            wallData: data.wallData,
            isSynced: data.isSynced,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.preRecceRoom => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceRoomPageData data =
              settings.arguments as PreRecceRoomPageData;
          return RoomPage(school: data.school);
        },
      ),
      AppPages.preRecceRoomDetail => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceRoomDetailPageData data =
              settings.arguments as PreRecceRoomDetailPageData;
          return RoomDetailPage(
            roomData: data.roomData,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.videoPlayer => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final VideoImageViewerData data =
              settings.arguments as VideoImageViewerData;
          return VideoPlayerPage(path: data.path, isNetwork: data.isNetwork);
        },
      ),
      AppPages.imageViewer => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final VideoImageViewerData data =
              settings.arguments as VideoImageViewerData;
          return ImageViewerPage(path: data.path, isNetwork: data.isNetwork);
        },
      ),
      // Execution Navigations
      AppPages.executionProject => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const ExecutionProjectPage(),
      ),
      AppPages.executionRoom => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final ExecutionRoomPageData data =
              settings.arguments as ExecutionRoomPageData;
          return ExecutionRoomPage(
            school: data.school,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.executionRoomDetail => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final ExecutionRoomDetailPageData data =
              settings.arguments as ExecutionRoomDetailPageData;
          return ExecutionRoomDetailPage(
            roomData: data.room,
            school: data.school,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.executionWall => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final ExecutionWallPageData data =
              settings.arguments as ExecutionWallPageData;
          return ExecutionWallPage(
            roomData: data.roomData,
            school: data.school,
            wallData: data.wallData,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.qrScanner => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const QrScannerPage(),
      ),
      AppPages.executionPanel => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final ExecutionPanelPageData data =
              settings.arguments as ExecutionPanelPageData;
          return ExecutionPanelPage(
            isSynced: data.isSynced,
            panelData: data.panelData,
            wallData: data.wallData,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      // Post Recce Navigations
      AppPages.postRecceProject => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const PostRecceProjectPage(),
      ),
      AppPages.postRecceRoom => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final ExecutionRoomPageData data =
              settings.arguments as ExecutionRoomPageData;
          return PostRecceRoomPage(
            school: data.school,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.postRecceRoomDetail => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final CommonRoomDetailPageData data =
              settings.arguments as CommonRoomDetailPageData;
          return PostRecceRoomDetailPage(
            roomData: data.room,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.postRecceWall => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceWallPageData data =
              settings.arguments as PreRecceWallPageData;
          return PostRecceWallPage(
            roomData: data.roomData,
            wallData: data.wallData,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.postReccePanel => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final CommonPanelPageData data =
              settings.arguments as CommonPanelPageData;
          return PostReccePanelPage(
            isSynced: data.isSynced,
            panelData: data.panelData,
            wallData: data.wallData,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      // Other Navigations
      AppPages.otherProject => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const OtherProjectPage(),
      ),
      AppPages.otherRoom => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final ExecutionRoomPageData data =
              settings.arguments as ExecutionRoomPageData;
          return OtherRoomPage(
            school: data.school,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.otherRoomDetail => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final CommonRoomDetailPageData data =
              settings.arguments as CommonRoomDetailPageData;
          return OtherRoomDetailPage(
            roomData: data.room,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      AppPages.otherWall => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) {
          final PreRecceWallPageData data =
              settings.arguments as PreRecceWallPageData;
          return OtherWallPage(
            roomData: data.roomData,
            wallData: data.wallData,
            folderAppendedPath: data.folderAppendedPath,
          );
        },
      ),
      // AppPages.otherPanel => MaterialPageRoute(
      //   settings: settings,
      //   builder: (BuildContext context) {
      //     final CommonPanelPageData data =
      //         settings.arguments as CommonPanelPageData;
      //     return OtherPanelPage(
      //       isSynced: data.isSynced,
      //       panelData: data.panelData,
      //       wallData: data.wallData,
      //       folderAppendedPath: data.folderAppendedPath,
      //     );
      //   },
      // ),
      // Extra Navigations
      AppPages.raiseTicket => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const RaiseIssueFormPage(),
      ),
      AppPages.raiseTicketHistory => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const RaiseIssueHistoryPage(),
      ),
      AppPages.stockModule => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const StockModulePage(),
      ),
      AppPages.inventoryDetail => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) =>
            StockDetailPage(id: settings.arguments as String),
      ),
      AppPages.profile => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const ProfilePage(),
      ),
      _ => MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => const CustomNoPageWidget(),
      ),
    };
  }
}

class VideoImageViewerData {
  final String path;
  final bool isNetwork;
  const VideoImageViewerData({required this.path, this.isNetwork = false});
}

class VerifyOtpPageData {
  final String mobileNo;
  final String userID;
  const VerifyOtpPageData({required this.mobileNo, required this.userID});
}

class PreRecceRoomDetailPageData {
  final Map<String, dynamic> roomData;
  final String folderAppendedPath;
  const PreRecceRoomDetailPageData({
    required this.roomData,
    required this.folderAppendedPath,
  });
}

class PreRecceAddObjectPageData {
  final Map<String, dynamic> wallData;
  final bool isSynced;
  final String folderAppendedPath;
  const PreRecceAddObjectPageData({
    required this.wallData,
    required this.isSynced,
    required this.folderAppendedPath,
  });
}

class PreRecceRoomPageData {
  final Map<String, dynamic> school;
  const PreRecceRoomPageData({required this.school});
}

class PreRecceWallPageData {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> wallData;
  final String folderAppendedPath;
  const PreRecceWallPageData({
    required this.roomData,
    required this.wallData,
    required this.folderAppendedPath,
  });
}

class ExecutionRoomPageData {
  final Map<String, dynamic> school;
  final String folderAppendedPath;
  const ExecutionRoomPageData({
    required this.school,
    required this.folderAppendedPath,
  });
}

class ExecutionRoomDetailPageData {
  final Map<String, dynamic> room;
  final Map<String, dynamic> school;
  final String folderAppendedPath;
  const ExecutionRoomDetailPageData({
    required this.room,
    required this.school,
    required this.folderAppendedPath,
  });
}

class ExecutionWallPageData {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> wallData;
  final Map<String, dynamic> school;
  final String folderAppendedPath;
  const ExecutionWallPageData({
    required this.roomData,
    required this.wallData,
    required this.school,
    required this.folderAppendedPath,
  });
}

class ExecutionPanelPageData {
  final Map<String, dynamic> wallData;
  final Map<String, dynamic> panelData;
  final bool isSynced;
  final String folderAppendedPath;
  const ExecutionPanelPageData({
    required this.wallData,
    required this.panelData,
    required this.isSynced,
    required this.folderAppendedPath,
  });
}

class CommonRoomDetailPageData {
  final Map<String, dynamic> room;
  final String folderAppendedPath;
  const CommonRoomDetailPageData({
    required this.room,
    required this.folderAppendedPath,
  });
}

class CommonPanelPageData {
  final Map<String, dynamic> wallData;
  final Map<String, dynamic> panelData;
  final bool isSynced;
  final String folderAppendedPath;
  const CommonPanelPageData({
    required this.wallData,
    required this.panelData,
    required this.isSynced,
    required this.folderAppendedPath,
  });
}
