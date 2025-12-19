import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class Player extends StatelessWidget {
  final VideoPlayerController? controller;
  const Player({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    return controller != null ? VideoPlayer(controller!) : SizedBox();
  }
}
