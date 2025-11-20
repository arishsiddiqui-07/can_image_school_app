import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/execution_room_riverpod.dart';
import 'widgets/widgets.dart';

class ExecutionRoomDetailPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> school;
  final String folderAppendedPath;
  const ExecutionRoomDetailPage({
    required this.roomData,
    required this.school,
    required this.folderAppendedPath,
    super.key,
  });

  @override
  ConsumerState<ExecutionRoomDetailPage> createState() =>
      _ExecutionRoomDetailPageState();
}

class _ExecutionRoomDetailPageState
    extends ConsumerState<ExecutionRoomDetailPage> {
  late String roomID;
  late String folderAppendedPath;
  @override
  void initState() {
    super.initState();
    initialize();
  }

  initialize() {
    folderAppendedPath =
        "${widget.folderAppendedPath}/${widget.roomData["mobileRoomCode"]}";
    roomID = widget.roomData["roomId"].toString();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(executionRoomProvider.notifier);
      notifier.getRoomByRoomID(widget.roomData["roomId"].toString());
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isSynced = widget.roomData["isSynced"] ?? false;

    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Class"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: Consumer(
            builder: (context, ref, _) {
              final state = ref.watch(executionRoomProvider);
              final notifier = ref.read(executionRoomProvider.notifier);
              return state.uploadingWall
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
                                        state.wallName,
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.roomData["roomType"],
                                      style: const TextStyle(
                                        fontSize: 16.0,
                                        color: ColorsConst.textBlack,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  SvgPicture.asset(AssetIcons.schoolBuilding),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16.0),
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
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.roomData["roomName"],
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
                            ),
                            const SizedBox(height: 16.0),
                            QuestionText(
                              text: "Pre Room Video",
                              sndWidget: SvgPicture.asset(AssetIcons.video),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16.0,
                              ),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: GestureDetector(
                                  onTap: state.uploadingPreVideo
                                      ? null
                                      : state.preVideoPath.isNotEmpty
                                      ? () => notifier.viewVideo(
                                          path: state.preVideoPath,
                                        )
                                      : () => notifier.pickPreVideo(
                                          id: roomID,
                                          folderAppendedPath:
                                              folderAppendedPath,
                                        ),
                                  child: DottedBorder(
                                    radius: const Radius.circular(10.0),
                                    borderType: BorderType.RRect,
                                    strokeWidth: 0.5,
                                    color: ColorsConst.purple,
                                    dashPattern: const [8, 2],
                                    child: Container(
                                      padding: EdgeInsets.all(
                                        state.preThumbnailPath.isNotEmpty &&
                                                !state.uploadingPreVideo
                                            ? 4.0
                                            : 16.0,
                                      ),
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        image:
                                            state.preThumbnailPath.isNotEmpty &&
                                                !state.uploadingPreVideo
                                            ? DecorationImage(
                                                image: FileImage(
                                                  File(state.preThumbnailPath),
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                        color: ColorsConst.lightPurple,
                                      ),
                                      child:
                                          state.preCompressionProgress != null
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                LinearProgressIndicator(
                                                  value:
                                                      (state
                                                          .preCompressionProgress!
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
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "${state.preCompressionProgress?.toInt()}%",
                                                      style: const TextStyle(
                                                        color:
                                                            ColorsConst.violet,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            )
                                          : state.uploadingPreVideo
                                          ? const CustomLoader()
                                          : state.preThumbnailPath.isNotEmpty
                                          ? isSynced
                                                ? null
                                                : Stack(
                                                    children: [
                                                      Positioned(
                                                        right: 0.0,
                                                        child: IconButton(
                                                          style: IconButton.styleFrom(
                                                            backgroundColor:
                                                                ColorsConst
                                                                    .black
                                                                    .withValues(
                                                                      alpha:
                                                                          0.4,
                                                                    ),
                                                          ),
                                                          onPressed: () => notifier
                                                              .pickPreVideo(
                                                                id: roomID,
                                                                folderAppendedPath:
                                                                    folderAppendedPath,
                                                              ),
                                                          icon: const Icon(
                                                            Icons
                                                                .cached_rounded,
                                                            color: ColorsConst
                                                                .white,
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
                            QuestionText(
                              text: "Post Room Video",
                              sndWidget: SvgPicture.asset(AssetIcons.video),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16.0,
                              ),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: GestureDetector(
                                  onTap: state.uploadingPostVideo
                                      ? null
                                      : state.postVideoPath.isNotEmpty
                                      ? () => notifier.viewVideo(
                                          path: state.postVideoPath,
                                        )
                                      : () => notifier.pickPostVideo(
                                          id: roomID,
                                          folderAppendedPath:
                                              folderAppendedPath,
                                        ),
                                  child: DottedBorder(
                                    radius: const Radius.circular(10.0),
                                    borderType: BorderType.RRect,
                                    strokeWidth: 0.5,
                                    color: ColorsConst.purple,
                                    dashPattern: const [8, 2],
                                    child: Container(
                                      padding: EdgeInsets.all(
                                        state.postThumbnailPath.isNotEmpty &&
                                                !state.uploadingPostVideo
                                            ? 4.0
                                            : 16.0,
                                      ),
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        image:
                                            state
                                                    .postThumbnailPath
                                                    .isNotEmpty &&
                                                !state.uploadingPostVideo
                                            ? DecorationImage(
                                                image: FileImage(
                                                  File(state.postThumbnailPath),
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                        color: ColorsConst.lightPurple,
                                      ),
                                      child:
                                          state.postCompressionProgress != null
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                LinearProgressIndicator(
                                                  value:
                                                      (state
                                                          .postCompressionProgress!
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
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "${state.postCompressionProgress?.toInt()}%",
                                                      style: const TextStyle(
                                                        color:
                                                            ColorsConst.violet,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            )
                                          : state.uploadingPostVideo
                                          ? const CustomLoader()
                                          : state.postThumbnailPath.isNotEmpty
                                          ? isSynced
                                                ? null
                                                : Stack(
                                                    children: [
                                                      Positioned(
                                                        right: 0.0,
                                                        child: IconButton(
                                                          style: IconButton.styleFrom(
                                                            backgroundColor:
                                                                ColorsConst
                                                                    .black
                                                                    .withValues(
                                                                      alpha:
                                                                          0.4,
                                                                    ),
                                                          ),
                                                          onPressed: () => notifier
                                                              .pickPostVideo(
                                                                id: roomID,
                                                                folderAppendedPath:
                                                                    folderAppendedPath,
                                                              ),
                                                          icon: const Icon(
                                                            Icons
                                                                .cached_rounded,
                                                            color: ColorsConst
                                                                .white,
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
                        ),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: state.walls.length,
                          itemBuilder: (context, index) {
                            return WallTile(
                              wall: state.walls[index],
                              onTileTap: () => notifier.goToWallPage(
                                roomData: widget.roomData,
                                school: widget.school,
                                wallData: state.walls[index],
                                folderAppendedPath: folderAppendedPath,
                              ),
                              onUpload: () => notifier.postWallData(
                                room: widget.roomData,
                                schoolData: widget.school,
                                wall: state.walls[index],
                              ),
                            );
                          },
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8.0),
                        ),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}
