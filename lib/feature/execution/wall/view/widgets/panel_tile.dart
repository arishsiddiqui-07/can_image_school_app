import 'package:flutter/material.dart';

import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/color_const.dart';
// import '../../../../../core/custom/custom.dart';

class PanelTile extends StatelessWidget {
  final Map<String, dynamic> panel;
  final void Function()? onTileTap;
  final void Function()? onUpload;
  const PanelTile({
    required this.panel,
    this.onTileTap,
    this.onUpload,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // CustomLogger.pP(panel);
    final bool isSynced = panel["isMobileSync"] ?? false;
    final Size size = const Size(40.0, 40.0);
    return GestureDetector(
      onTap: onTileTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          gradient: lightYellowGradient,
          border: const Border(
            bottom: BorderSide(width: 2.0, color: ColorsConst.purple),
            top: BorderSide(width: 0.5, color: ColorsConst.purple),
            left: BorderSide(width: 0.5, color: ColorsConst.purple),
            right: BorderSide(width: 0.5, color: ColorsConst.purple),
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          spacing: 8.0,
          children: [
            if (isSynced) ...[
              const Icon(
                Icons.cloud_done_rounded,
                color: ColorsConst.coolGreen,
                size: 22.0,
              ),
            ],
            // if (panel["isCompleted"] ?? false) ...[
            //   const Icon(
            //     Icons.verified_rounded,
            //     color: ColorsConst.coolGreen,
            //     size: 22.0,
            //   ),
            // ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.0,
                children: [
                  Text(
                    panel["panelName"] ?? "",
                    style: const TextStyle(
                      fontSize: 14.0,
                      color: ColorsConst.textDarkBlack,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: ColorsConst.lightPurple,
                minimumSize: size,
              ),
              tooltip: isSynced ? null : "Upload",
              onPressed: isSynced ? onTileTap : onUpload,
              icon: Icon(
                isSynced
                    ? Icons.keyboard_arrow_right_rounded
                    : Icons.file_upload_outlined,
                color: ColorsConst.violet,
              ),
            ),
            // IconButton(
            //   style: IconButton.styleFrom(
            //     backgroundColor: ColorsConst.lightPurple,
            //     minimumSize: const Size(40.0, 40.0),
            //   ),
            //   onPressed: onTileTap,
            //   icon: const Icon(
            //     Icons.keyboard_arrow_right_rounded,
            //     color: ColorsConst.violet,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
