import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oceaniek/ui/theme/app_colors.dart';


import '../../../../../app/constants/assets.dart';

class VideoPlayerTopWidget extends StatelessWidget {
  final VoidCallback? onTapPlayBackSpeed;
  final VoidCallback? onTapTopArrow;
  final VoidCallback? onTapMoreInfo;
  final String? videoTitle;
  final bool? isLive;

  const VideoPlayerTopWidget(
      {super.key,
      required this.onTapPlayBackSpeed,
      this.onTapTopArrow,
      this.onTapMoreInfo,
      this.videoTitle,
      this.isLive});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
              onTap: onTapTopArrow,
              child: Padding(
                padding: const EdgeInsets.only(left: 2,right: 2,bottom: 6),
                child: Icon(Icons.keyboard_backspace_outlined,size: 25,color: AppColor.white,)
                // Image.asset(Assets.downIcon, height: 18, width: 18),
              )),
          SizedBox(
            width: 10,
          ),
          (isLive ?? false)
              ? Expanded(
                  child: Row(
                    children: [
                      Container(
                        height: 8,
                        width: 8,
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(100)),
                      ),
                      SizedBox(
                        width: 3,
                      ),
                      Text(
                        "Live",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )
              : Expanded(
                  child: Text(
                    videoTitle ?? "",
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
          SizedBox(
            width: 60.w,
          ),
          Row(
            spacing: 10.w,
            children: [
              GestureDetector(
                  onTap: onTapPlayBackSpeed,
                  child: Image.asset(Assets.playBackSpeedIcon,
                      height: 22, width: 22)),
              // Image.asset(Assets.subtitleIcon, height: 15, width: 15),
              InkWell(
                  onTap: onTapMoreInfo,
                  child:
                      Image.asset(Assets.moreInfoIcon, height: 20, width: 20)),
            ],
          ),
        ],
      ),
    );
  }
}
