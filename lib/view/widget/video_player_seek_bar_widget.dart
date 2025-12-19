import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oceaniek/ui/theme/app_colors.dart';
import 'package:oceaniek/ui/views/player/view/widget/video_thumbanail_widget.dart';
import 'package:video_player/video_player.dart';

import '../../../../../app/common/common_method.dart';
import '../../../../../models/common/ads.dart';
import 'marker_sliders.dart';

class VideoPlayerSeekBarWidget extends StatelessWidget {
  final Duration? totalDuration;
  final Duration? currentDuration;
  final VoidCallback? onTapLandScapeMode;
  final VoidCallback? onTapEpisodes;
  final VoidCallback? onTapChangeAspectRatioIcons;
  final VoidCallback? onTapPipMode;
  final bool? isShowEpisodes;
  final IconData? aspectRatioIcon;
  final bool? isLive;
  final bool? isShowAds;
  final List<Ads>? adsList;
  final Duration? videoDuration;
  final List<double>? playedIndexes;
  final VideoPlayerController? previewController;

  final Function(double)? onChangeSeekBar;
  final Function(double)? onChangeSeekBarStart;
  final Function(double)? onChangeSeekBarEnd;
  const VideoPlayerSeekBarWidget(
      {super.key,
      this.playedIndexes,
      this.currentDuration,
      this.totalDuration,
      this.onChangeSeekBar,
      this.onChangeSeekBarEnd,
      this.onChangeSeekBarStart,
      this.onTapEpisodes,
      this.isShowEpisodes = false,
      this.isLive = false,
      this.aspectRatioIcon,
      this.onTapChangeAspectRatioIcons,
      this.onTapPipMode,
      this.isShowAds,
      this.adsList,
      this.videoDuration,
      this.previewController,
      this.onTapLandScapeMode});

  @override
  Widget build(BuildContext context) {
    final double maxValue = (totalDuration ?? Duration()).inSeconds.toDouble();

    final double currentValue =
        (currentDuration ?? Duration()).inSeconds.toDouble();

    final double sliderValue =
        isLive == true ? maxValue : currentValue.clamp(0, maxValue);

    log('DataMarks==> ${getAdMarkers(adsList: adsList ?? [])}');
    log('DataMarksplayedIndexes==> ${playedIndexes}');
    log('isShowAds> ${isShowAds}');
    return Column(
      children: [
        //
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.green,
            inactiveTrackColor: Colors.white,
            trackHeight: 4.0,
            thumbColor: Colors.green,
            thumbShape: isShowAds ?? false
                ? SliderComponentShape.noThumb
                : const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayColor: Colors.red.withOpacity(0.2),
            overlayShape:
            const RoundSliderOverlayShape(overlayRadius: 14),
            trackShape: AdMarkerTrackShape(
              videoDurationMinutes:
              totalDuration?.inMinutes.toDouble() ?? 0,
              markersPercent: getAdMarkers(
                adsList: adsList ?? [],
              ),
              playedIndexes: playedIndexes ?? [],
            ),
          ),
          child: Slider(
            min: 0,
            max: maxValue,
            value: sliderValue,
            onChanged: onChangeSeekBar,
            onChangeEnd:onChangeSeekBarEnd,
          ),
        ),

      /*  SizedBox(
          height: 110,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final sliderWidth = constraints.maxWidth;
              final double thumbWidth = 120;

              double thumbnailX() {
                final percent = sliderValue / maxValue;
                double x = percent * sliderWidth - thumbWidth / 2;
                return x.clamp(0.0, sliderWidth - thumbWidth);
              }

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  /// 🔹 Thumbnail (moves with seek bar)
                  if (previewController != null)
                    Positioned(
                      bottom: 30,
                      left: thumbnailX(),
                      child: SizedBox(
                        width: thumbWidth,
                        height: 70,
                        child: VideoThumbnailWidget(
                          controller: previewController!,
                        ),
                      ),
                    ),

                  /// 🔹 Seek bar
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Colors.green,
                        inactiveTrackColor: Colors.white,
                        trackHeight: 4.0,
                        thumbColor: Colors.green,
                        thumbShape: isShowAds ?? false
                            ? SliderComponentShape.noThumb
                            : const RoundSliderThumbShape(
                                enabledThumbRadius: 6),
                        overlayColor: Colors.red.withOpacity(0.2),
                        overlayShape:
                            const RoundSliderOverlayShape(overlayRadius: 14),
                        trackShape: AdMarkerTrackShape(
                          videoDurationMinutes:
                              totalDuration?.inMinutes.toDouble() ?? 0,
                          markersPercent: getAdMarkers(
                            adsList: adsList ?? [],
                          ),
                          playedIndexes: playedIndexes ?? [],
                        ),
                      ),
                      child: Slider(
                        min: 0,
                        max: maxValue,
                        value: sliderValue,
                        onChanged: onChangeSeekBar,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

       */

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${formatDuration(currentDuration ?? Duration())} / ${formatDuration(totalDuration ?? Duration())}',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
              // GestureDetector(
              //     onTap: onTapLandScapeMode,
              //     child: Image.asset(AppIcons.landScapeIcon, height: 18, width: 20)),
            ],
          ),
        ),
        if (isShowAds == false)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isShowEpisodes ?? false)
                InkWell(
                  splashColor: Colors.transparent,
                  onTap: onTapEpisodes,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.menu,
                          color: AppColor.white,
                        ),
                        Text(
                          'Episodes',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(
                width: 10,
              ),
              GestureDetector(
                onTap: onTapChangeAspectRatioIcons,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                  ),
                  child: Icon(
                    aspectRatioIcon ?? Icons.crop_free,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
              SizedBox(
                width: 10,
              ),
              GestureDetector(
                onTap: onTapPipMode,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                  ),
                  child: Icon(
                    Icons.picture_in_picture_alt,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
              SizedBox(
                width: 30,
              ),
            ],
          )
      ],
    );
  }
}
