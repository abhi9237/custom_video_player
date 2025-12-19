import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail_slider/video_thumbnail_slider.dart';

class VideoThumbnailWidget extends StatelessWidget {
  final VideoPlayerController controller;
  const VideoThumbnailWidget({super.key,required this.controller});

  @override
  Widget build(BuildContext context) {
    return  VideoThumbnailSlider(
      controller: controller,
      height: 60,
      width: MediaQuery.sizeOf(context).width,
      splitImage: 7,
      backgroundColor: Colors.transparent,
      customCurrentFrameBuilder: (_) => VideoPlayer(controller),
    );
  }
}
