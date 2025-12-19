import 'dart:developer';

import 'package:flutter/material.dart';

class AdMarkerTrackShape extends SliderTrackShape {
  final List<double> markersPercent; // e.g. [5, 20, 50, 90]
  final List<double> playedIndexes;
  final double videoDurationMinutes;
  AdMarkerTrackShape({
    required this.markersPercent,
    required this.playedIndexes,
    required this.videoDurationMinutes
  });

  final SliderTrackShape _defaultTrack = const RoundedRectSliderTrackShape();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    return _defaultTrack.getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
  }

  @override
  void paint(
      PaintingContext context,
      Offset offset, {
        required RenderBox parentBox,
        Offset? secondaryOffset,
        required SliderThemeData sliderTheme,
        required Animation<double> enableAnimation,
        required Offset thumbCenter,
        bool isEnabled = false,
        bool isDiscrete = false,
        required TextDirection textDirection,
      }) {
    // 1️⃣ Draw normal Flutter slider (green + white)
    _defaultTrack.paint(
      context,
      offset,
      parentBox: parentBox,
      secondaryOffset: secondaryOffset,
      sliderTheme: sliderTheme,
      enableAnimation: enableAnimation,
      thumbCenter: thumbCenter,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
      textDirection: textDirection,
    );

    // 2️⃣ Draw ad markers
    final Canvas canvas = context.canvas;
    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    for (int i = 0; i < markersPercent.length; i++) {

      log('videoDurationMinutes===> ${videoDurationMinutes}');
      final double percent = markersPercent[i] / videoDurationMinutes; // convert to 0-1
      log('percent===> ${percent}');
      final double dx = trackRect.left + (trackRect.width * percent);
      log('dx===> ${dx}');
      final Paint dotPaint = Paint()
        ..color = playedIndexes.contains(markersPercent[i]) ? Colors.transparent : Colors.red
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(dx, trackRect.center.dy),
        2,
        dotPaint,
      );
    }


  }
}
