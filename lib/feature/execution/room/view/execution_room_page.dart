import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/execution_room_riverpod.dart';
import 'widgets/widgets.dart';

class ExecutionRoomPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> school;
  final String folderAppendedPath;
  const ExecutionRoomPage({
    required this.school,
    required this.folderAppendedPath,
    super.key,
  });

  @override
  ConsumerState<ExecutionRoomPage> createState() => _ExecutionRoomPageState();
}

class _ExecutionRoomPageState extends ConsumerState<ExecutionRoomPage> {
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(executionRoomProvider.notifier)
          .getRoomsByRoomIDs(widget.school["roomIDs"]),
    );
  }

  @override
  void deactivate() {
    super.deactivate();
    ref.invalidate(executionRoomProvider);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(executionRoomProvider);
    final notifier = ref.read(executionRoomProvider.notifier);
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Class"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : state.rooms.isEmpty
              ? const NoRoomWidget()
              : state.uploadingRoom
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
                                    state.roomName,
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
              : ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: state.rooms.length,
                  itemBuilder: (context, index) {
                    return RoomTile(
                      room: state.rooms[index],
                      onTileTap: () => notifier.goToRoomDetailPage(
                        roomData: state.rooms[index],
                        school: widget.school,
                        folderAppendedPath: widget.folderAppendedPath,
                      ),
                      onUploadTap: () => notifier.postCompleteData(
                        room: state.rooms[index],
                        schoolData: widget.school,
                      ),
                      onShareTap: () => notifier.shareCompleteData(
                        room: state.rooms[index],
                        appendedPath: widget.folderAppendedPath,
                        schoolData: widget.school,
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                ),
        ),
      ),
    );
  }
}
