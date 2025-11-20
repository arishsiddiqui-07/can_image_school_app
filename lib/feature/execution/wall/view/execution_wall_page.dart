import 'dart:async';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/execution_wall_riverpod.dart';
import 'widgets/widgets.dart';

class ExecutionWallPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> wallData;
  final Map<String, dynamic> school;
  final String folderAppendedPath;
  const ExecutionWallPage({
    required this.roomData,
    required this.wallData,
    required this.school,
    required this.folderAppendedPath,
    super.key,
  });

  @override
  ConsumerState<ExecutionWallPage> createState() => ExecutionWallPageState();
}

class ExecutionWallPageState extends ConsumerState<ExecutionWallPage> {
  final TextEditingController wireLengthController = TextEditingController();
  late String wallID;
  Timer? _timer;
  late String folderAppendedPath;
  @override
  initState() {
    super.initState();
    initialize();
  }

  initialize() {
    folderAppendedPath =
        "${widget.folderAppendedPath}/${widget.wallData["mobileWallCode"]}";
    wireLengthController.text = widget.wallData["wireLength"] ?? "";
    wallID = widget.wallData["wallId"].toString();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(executionWallProvider.notifier);
      notifier.getWallData(wallID: wallID);
    });
  }

  @override
  void deactivate() {
    super.deactivate();
    ref.invalidate(executionWallProvider);
  }

  @override
  Widget build(BuildContext context) {
    final bool isSynced = widget.roomData["isSynced"] ?? false;
    final bool isMonitoringRequired =
        widget.wallData["wallMonitoring"] ?? false;
    final state = ref.watch(executionWallProvider);
    final notifier = ref.read(executionWallProvider.notifier);
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "${widget.wallData["direction"]} Wall",
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : state.uploadingPanel
              ? Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12.0,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ColorsConst.indigo.withValues(alpha: 0.15),
                        ),
                        child: const Icon(
                          Icons.file_upload_outlined,
                          color: ColorsConst.indigo,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          spacing: 12.0,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    state.panelName,
                                    style: const TextStyle(
                                      color: ColorsConst.textDarkBlack,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.0,
                                    ),
                                  ),
                                ),
                                Text(
                                  "Uploading ${state.uploadingFiles ? "Files" : "Data"}",
                                  style: const TextStyle(
                                    color: ColorsConst.textGrey2,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const LinearProgressIndicator(
                              color: ColorsConst.indigo,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.0),
                        border: const Border(
                          bottom: BorderSide(
                            color: ColorsConst.purple,
                            width: 2.0,
                          ),
                        ),
                        color: ColorsConst.lightPurple,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${widget.wallData["direction"]}",
                                  style: const TextStyle(
                                    fontSize: 20.0,
                                    color: ColorsConst.textDarkBlack,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SvgPicture.asset(AssetIcons.wall),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${widget.roomData["roomType"]} - ${widget.roomData["roomName"]}",
                                  style: const TextStyle(
                                    fontSize: 16.0,
                                    color: ColorsConst.textBlack,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              SvgPicture.asset(AssetIcons.classRoom),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    CustomTextField(
                      label: "Length of wire (meter)",
                      controller: wireLengthController,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        _timer?.cancel();
                        _timer = Timer(
                          const Duration(milliseconds: 500),
                          () => notifier.updateLengthOfWire(
                            id: wallID,
                            wireLength: val,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16.0),
                    if (isMonitoringRequired) ...[
                      QuestionText(
                        text: "Wall Monitoring",
                        sndWidget: SvgPicture.asset(AssetIcons.video),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: GestureDetector(
                            onTap: state.uploadingVideo
                                ? null
                                : state.videoPath.isNotEmpty
                                ? () => notifier.goToVideoViewerPage(
                                    widget.roomData["roomvideo"],
                                  )
                                : () => notifier.pickVideo(
                                    id: wallID,
                                    isMonitoringRequired: isMonitoringRequired,
                                    folderAppendedPath: folderAppendedPath,
                                  ),
                            child: DottedBorder(
                              radius: const Radius.circular(10.0),
                              borderType: BorderType.RRect,
                              strokeWidth: 0.5,
                              color: ColorsConst.purple,
                              dashPattern: const [8, 2],
                              child: Container(
                                padding: EdgeInsets.all(
                                  state.thumbnailPath.isNotEmpty &&
                                          !state.uploadingVideo
                                      ? 4.0
                                      : 16.0,
                                ),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  image:
                                      state.thumbnailPath.isNotEmpty &&
                                          !state.uploadingVideo
                                      ? DecorationImage(
                                          image: FileImage(
                                            File(state.thumbnailPath),
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(10.0),
                                  color: ColorsConst.lightPurple,
                                ),
                                child: state.compressionProgress != null
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          LinearProgressIndicator(
                                            value:
                                                (state.compressionProgress!
                                                    .toInt()) /
                                                100,
                                            color: ColorsConst.violet,
                                          ),
                                          const SizedBox(height: 8.0),
                                          Row(
                                            children: [
                                              const Expanded(
                                                child: Text(
                                                  "Compressing...",
                                                  style: TextStyle(
                                                    color: ColorsConst
                                                        .textDarkBlack,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "${state.compressionProgress?.toInt()}%",
                                                style: const TextStyle(
                                                  color: ColorsConst.violet,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      )
                                    : state.uploadingVideo
                                    ? const CustomLoader()
                                    : state.thumbnailPath.isNotEmpty
                                    ? isSynced
                                          ? null
                                          : Stack(
                                              children: [
                                                Positioned(
                                                  right: 0.0,
                                                  child: IconButton(
                                                    style: IconButton.styleFrom(
                                                      backgroundColor:
                                                          ColorsConst.black
                                                              .withValues(
                                                                alpha: 0.4,
                                                              ),
                                                    ),
                                                    onPressed: () =>
                                                        notifier.pickVideo(
                                                          id: wallID,
                                                          isMonitoringRequired:
                                                              isMonitoringRequired,
                                                          folderAppendedPath:
                                                              folderAppendedPath,
                                                        ),
                                                    icon: const Icon(
                                                      Icons.cached_rounded,
                                                      color: ColorsConst.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SvgPicture.asset(
                                            AssetIcons.uploadVieo,
                                          ),
                                          const SizedBox(height: 8.0),
                                          const Text(
                                            "Upload Video",
                                            style: TextStyle(
                                              color: ColorsConst.violet,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    QuestionText(
                      text: "Wall Photos",
                      sndWidget: SvgPicture.asset(AssetIcons.images),
                    ),
                    const SizedBox(height: 16.0),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: !isSynced
                          ? state.wallImages.length + 1
                          : state.wallImages.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 4.0,
                            mainAxisSpacing: 4.0,
                          ),
                      itemBuilder: (context, index) =>
                          index == state.wallImages.length
                          ? GestureDetector(
                              onTap: () => notifier.pickWallImage(
                                wallID: wallID,
                                isMonitoringRequired: isMonitoringRequired,
                                folderAppendedPath: folderAppendedPath,
                              ),
                              child: DottedBorder(
                                radius: const Radius.circular(8.0),
                                borderType: BorderType.RRect,
                                strokeWidth: 0.5,
                                color: ColorsConst.purple,
                                dashPattern: const [8, 2],
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8.0),
                                    color: ColorsConst.lightPurple,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add,
                                        color: ColorsConst.violet.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                      Text(
                                        "Add Photo",
                                        style: TextStyle(
                                          color: ColorsConst.violet.withValues(
                                            alpha: 0.5,
                                          ),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : GestureDetector(
                              onTap: () => notifier.goToImageViewerPage(
                                state.wallImages[index]["imagePath"],
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.0),
                                  border: Border.all(
                                    color: ColorsConst.violet.withValues(
                                      alpha: 0.15,
                                    ),
                                  ),
                                  image: DecorationImage(
                                    image: FileImage(
                                      File(
                                        state.wallImages[index]["imagePath"],
                                      ),
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: isSynced
                                    ? null
                                    : Stack(
                                        children: [
                                          Positioned(
                                            right: 0.0,
                                            child: IconButton(
                                              style: IconButton.styleFrom(
                                                backgroundColor: ColorsConst
                                                    .black
                                                    .withValues(alpha: 0.4),
                                              ),
                                              onPressed: () =>
                                                  notifier.deleteWallImage(
                                                    id: wallID,
                                                    index: index,
                                                    isMonitoringRequired:
                                                        isMonitoringRequired,
                                                  ),
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: ColorsConst.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 16.0),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.panels.length,
                      itemBuilder: (context, index) {
                        return PanelTile(
                          panel: state.panels[index],
                          onTileTap: () => notifier.goToPanelPage(
                            panelData: state.panels[index],
                            wallData: widget.wallData,
                            isSynced: isSynced,
                            folderAppendedPath: folderAppendedPath,
                          ),
                          onUpload: () => notifier.postPanelData(
                            panel: state.panels[index],
                            room: widget.roomData,
                            schoolData: widget.school,
                            wall: widget.wallData,
                          ),
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
