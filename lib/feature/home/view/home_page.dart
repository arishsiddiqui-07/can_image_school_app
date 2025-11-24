import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/color_const.dart';
import '../../../config/navigation/navigator.dart';
import '../../../core/appChecker/app_checker.dart';
import '../../../core/const/asset_const.dart';
import '../../../core/const/app_const.dart';
import '../../../core/custom/custom.dart';
import '../presentor/home_riverpod.dart';
import 'widgets/widgets.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  StreamSubscription<List<AppChecks>>? _subscription;
  bool showingPopUp = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void dispose() {
    super.dispose();
    _subscription?.cancel();
  }

  @override
  void initState() {
    super.initState();
    initialize();
    if (kReleaseMode) {
      _subscription = DeviceChecksService.startMonitoring().listen((
        validationList,
      ) async {
        if (showingPopUp) {
          showingPopUp = false;
          Head.back();
        }
        if (validationList.isNotEmpty) {
          await showDialog(
            context: navigatorKey.currentContext ?? context,
            barrierDismissible: false,
            builder: (context) {
              showingPopUp = true;
              return AlertDialog(
                backgroundColor: ColorsConst.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                contentPadding: EdgeInsets.zero,
                content: ValidationErrorDialog(
                  errors: validationList,
                  onOkTap: () {
                    showingPopUp = false;
                    Head.back();
                    SystemNavigator.pop();
                  },
                ),
              );
            },
          );
          showingPopUp = false;
        }
      });
    }
  }

  initialize() async {
    ref.read(homeProvider.notifier).getAllMasterData();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(homeProvider.notifier).uploadLogFile();
    });
  }

  final List<Map<String, dynamic>> services = [
    {
      "name": "Pre-Recce",
      "image": AssetImages.preRecce,
      "pageName": AppPages.preRecceProject,
      "color": ColorsConst.lightPink,
    },
    {
      "name": "Execution",
      "image": AssetImages.execution,
      "pageName": AppPages.executionProject,
      "color": ColorsConst.veryPale,
    },
    {
      "name": "Post-Recce",
      "image": AssetImages.postRecce,
      "pageName": AppPages.postRecceProject,
      "color": ColorsConst.lightPink,
    },
    {
      "name": "Others Project",
      "image": AssetImages.other,
      "pageName": AppPages.otherProject,
      "color": ColorsConst.veryPale,
    },
    {
      "name": "Raise Issue",
      "image": AssetImages.stock,
      "pageName": AppPages.raiseTicket,
      "color": ColorsConst.lightPink,
    },
    {
      "name": "Stock Module",
      "image": AssetImages.stock,
      "pageName": AppPages.stockModule,
      "color": ColorsConst.veryPale,
    },
    {
      "name": "Help & Support",
      "image": AssetImages.help,
      "color": ColorsConst.lightPink,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeProvider);
    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        actions: state.status == ApiStatus.loading
            ? null
            : [
                IconButton(
                  onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
                  icon: const Icon(Icons.menu_rounded),
                ),
              ],
      ),
      endDrawer: state.status == ApiStatus.loading ? null : HomeDrawer(),
      body: SafeArea(
        child: state.status == ApiStatus.loading
            ? const CustomLoader()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20.0,
                      horizontal: 25.0,
                    ),
                    child: Row(
                      spacing: 8.0,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: AssetImage(AssetImages.man),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "Hi, $userName",
                            style: const TextStyle(
                              fontSize: 20.0,
                              color: ColorsConst.textBlack,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      itemCount: services.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: DashBoardCard(
                          name: services[index]["name"],
                          image: services[index]["image"],
                          pageName: services[index]["pageName"],
                          color: services[index]["color"],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
