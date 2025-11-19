import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/asset_const.dart';
import '../../../../../core/const/color_const.dart';

class WallTile extends StatelessWidget {
  final Map<String, dynamic> wall;
  final void Function()? onTileTap;
  final void Function()? onUpload;
  const WallTile({
    required this.wall,
    this.onTileTap,
    this.onUpload,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSynced = wall["isMobileSync"] ?? false;
    final Size size = const Size(40.0, 40.0);
    return InkWell(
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
            // if (wall["isCompleted"] ?? false) ...[
            //   const Icon(
            //     Icons.verified_rounded,
            //     color: ColorsConst.coolGreen,
            //     size: 22.0,
            //   ),
            // ],
            SvgPicture.asset(AssetIcons.wall, width: 18.0),
            Expanded(
              child: Text(
                wall["direction"],
                style: const TextStyle(
                  fontSize: 16.0,
                  color: ColorsConst.textDarkBlack,
                  fontWeight: FontWeight.w600,
                ),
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
            //     minimumSize: size,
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
