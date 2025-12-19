import 'package:flutter/material.dart';

class AnimatedVolumeUpDownIcon extends StatelessWidget {
  final IconData volumeIcon;
  final Animation<double>? scale;
  const AnimatedVolumeUpDownIcon(
      {super.key, this.scale, required this.volumeIcon});

  @override
  Widget build(BuildContext context) {
    return scale != null ? ScaleTransition(
      scale: scale!,
      child: Icon(
        volumeIcon,
        size: 25,
        color: Colors.white,
      ),
    ):SizedBox();
  }
}
