import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../app/constants/assets.dart';


class VideoPlayerCenterIcons extends StatelessWidget {
  final VoidCallback onTapPlayPause;
  final bool? isPlayVideo;
  final bool? isLive;
  final VoidCallback? onTapSeekForward;
  final VoidCallback? onTapSeekBackWard;
  final isAdPlaying;
  const VideoPlayerCenterIcons({
    super.key,
    required this.onTapPlayPause,
    this.isPlayVideo,
    this.onTapSeekBackWard,
    this.onTapSeekForward,
    this.isLive = false,
    this.isAdPlaying
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 55,
      children: [
     if (  isLive == false && isAdPlaying == false)
        GestureDetector(
          onTap:onTapSeekBackWard ,
            child: Image.asset(Assets.seekBackWardIcon, height: 48, width: 48)),
        // Image.asset(Assets.playPreviousIcon, height: 18, width: 18),
        GestureDetector(
          onTap: onTapPlayPause,
          child: Image.asset(
            (isPlayVideo ?? false) ? Assets.pauseIcon : Assets.playOnIcon,
            height: 30,
            width: 30,
            color: Colors.white,
          ),
        ),
        // Image.asset(Assets.playNextIcon, height: 18, width: 18),
        if (  isLive == false && isAdPlaying == false)
        GestureDetector(
            onTap:onTapSeekForward ,
            child: Image.asset(Assets.seekForWardIcon, height: 48, width: 48)),
      ],
    );
  }
}
