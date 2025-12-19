import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class PipModeView extends StatefulWidget {
  final VideoPlayerController controller;
  const PipModeView({super.key, required this.controller});

  @override
  State<PipModeView> createState() => _PipModeViewState();
}

class _PipModeViewState extends State<PipModeView> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          color: Colors.black,
          child: AspectRatio(
            aspectRatio: widget.controller.value.aspectRatio,
            child: VideoPlayer(widget.controller),
          ),
        ),
      ],
    );
  }
}
