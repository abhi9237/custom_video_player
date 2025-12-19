import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oceaniek/ui/views/player/view/widget/ads_widget.dart';
import 'package:oceaniek/ui/views/player/view/widget/rotate_brightness_widget.dart';
import 'package:oceaniek/ui/views/player/view/widget/video_player.dart';
import 'package:oceaniek/ui/views/player/view/widget/video_player_center_icons.dart';
import 'package:oceaniek/ui/views/player/view/widget/video_player_top_widget.dart';
import 'package:oceaniek/ui/views/player/view/widget/volume_widget.dart';
import 'package:video_player/video_player.dart';

import '../../../../../app/common/common_widget.dart';
import '../../../../../app/constants/assets.dart';
import '../../../../../models/common/ads.dart';
import '../../../../../models/responses/season.dart';
import '../provider/video_player_provider.dart';
import 'animated_volume_up_down_widget.dart';
import 'brightness_widget.dart';
import 'next_episodes_widget.dart';
import 'video_player_seek_bar_widget.dart';

class VideoPlayerWidget extends StatelessWidget {
 final Function(double)? onChangeSeekBarStart;
 final Function(double)? onChangeSeekBarEnd;

  final VideoPlayerController? controller;
  final VideoPlayerController? adsController;
  final VideoPlayerController? previewController;
  final bool? isAddPlaying;
  final VoidCallback onTapPlayPause;
  final bool isPlayVideo;
  final Duration? totalDuration;
  final Duration? currentDuration;
  final VoidCallback? onTapSeekForward;
  final VoidCallback? toggleScreenLock;
  final VoidCallback? onTapSeekBackWard;
  final Function(double)? onChangeSeekBar;
  final Function(double)? setSystemBrightness;
  final Function(double)? setVolumeUpDown;
  final Function(String)? onTapChangeQuality;
  final bool isPlayerInitialized;
  final VoidCallback? onTapPlayBackSpeed;
  final VoidCallback? onTapLandScapeMode;
  final VoidCallback? onTapChangeAspectRatioIcons;
  final Function(double)? onTapSelectedSpeed;
  final double? selectedSpeed;
  final VoidCallback? onTapEpisodesText;
  final bool? isLandScapeMode;
  final bool? isShowControls;
  final bool? isFastForward;
  final bool? isFastBackward;
  final bool? isShowEpisodes;
  final bool isScreenLocked;
  final bool showLockIcon;
  final IconData? aspectRatioIcons;
  final double? aspectRatio;
  final List<Season>? seasonsList;
  final Function(Episode,int)? onTapEpisode;
  final Function(String)? onTapSelectAudio;
  final Function(bool)? onChangeLoopButton;
  final String? language;
  final String? videoTitle;
  final String selectedQuality;
  final bool? isLoopVideo;
  final bool? isPipMode;
  final VoidCallback? onTapPipMode;
  final VoidCallback? onTapWatchAdsFree;
  final VoidCallback? onTapAdBackButton;
  final bool? isLiveMode;
  final double? sliderValue;
  final double? volumeValue;
  final double rotationTurns;
  final Animation<double>? scale;
  final IconData volumeIcon;
  final bool? isShowVolumeSlider;
  final bool? isShowBrightnessSlider;
  final VoidCallback onTapPlayPauseAd;
  final bool? isPlayPauseVideo;
  final Function(double)? onChangeAdsSeekBar;
  final List<Ads> adsList;
  final List<double> playedIndexes;
  final int selectedIndex;

  // final ScrollController? scrollController;

  const   VideoPlayerWidget(
      {super.key,

      required this.controller,
      required this.adsController,
      required this.onTapPlayPause,
      required this.isPlayVideo,
      required this.totalDuration,
      required this.currentDuration,
      required this.isScreenLocked,
      required this.showLockIcon,
        required this.playedIndexes,
        required this.selectedIndex,
        required this.selectedQuality,
      this.scale,
        this.onChangeSeekBarEnd,
        this.onChangeSeekBarStart,
      required this.volumeIcon,
      required this.adsList,
      this.toggleScreenLock,
      this.onTapWatchAdsFree,
      this.setVolumeUpDown,
      this.isShowBrightnessSlider = false,
      this.isShowVolumeSlider = false,
      this.videoTitle,
      this.isPipMode,
      this.onTapPipMode,
      this.onTapSeekForward,
      this.setSystemBrightness,
      this.onTapChangeAspectRatioIcons,
      this.onTapSeekBackWard,
      this.onChangeSeekBar,
      this.isPlayerInitialized = false,
      this.onTapPlayBackSpeed,
      this.onTapLandScapeMode,
      this.isAddPlaying,
      this.isLandScapeMode,
      this.isFastBackward,
      this.isFastForward,
      this.isShowEpisodes,
      this.volumeValue,
      this.sliderValue,
      this.onTapEpisode,
      this.onTapEpisodesText,
      this.aspectRatioIcons,
      this.onTapChangeQuality,
      this.aspectRatio,
      this.onTapSelectedSpeed,
      this.selectedSpeed,
      this.language,
      this.onTapSelectAudio,
      this.previewController,
      this.onChangeLoopButton,
      this.isLoopVideo,
      required this.rotationTurns,
      // this.scrollController,
      this.seasonsList,
      this.isShowControls = false,
      this.isLiveMode = false,
      this.onTapAdBackButton,
      required this.onTapPlayPauseAd,
      this.isPlayPauseVideo,
      this.onChangeAdsSeekBar});

  @override
  Widget build(BuildContext context) {
    final isPlayerReady = controller != null &&
        controller!.value.isInitialized &&
        !controller!.value.isBuffering &&
        controller!.value.duration.inMilliseconds > 0;

    log('seasonsList===> ${seasonsList?.length}');

    return (isAddPlaying ?? false)
        ? isPlayerInitialized
            ? buildFadeShimmerPlaceholder(context)
            : AdsWidget(
                isShowControls: isShowControls,
                isPlayPauseVideo: isPlayPauseVideo,
                onTapPlayPause: onTapPlayPauseAd,
                adsController: adsController,
                isShowAds: isAddPlaying,
                onTapAdFree: onTapWatchAdsFree,
                onTapAdBackButton: onTapAdBackButton,
                onChangeSeekBar: onChangeAdsSeekBar,
              )
        : Container(
            color: Colors.black,
            height: MediaQuery.sizeOf(context).height,
            width: MediaQuery.sizeOf(context).width,
            child: (isPipMode ?? false)
                ? isPlayerInitialized
                    ? buildFadeShimmerPlaceholder(context)
                    : VideoPlayer(controller!)
                : Stack(
                    children: [
                      isPlayerInitialized
                          ? buildFadeShimmerPlaceholder(context)
                          : aspectRatio == 0.0
                              ? SizedBox(
                                  child: Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    color: Colors.black,
                                    child: FittedBox(
                                      fit: BoxFit.cover,
                                      child: SizedBox(
                                        width: controller?.value.size.width,
                                        height: controller?.value.size.height,
                                        child: VideoPlayer(controller!),
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  alignment: Alignment.center,
                                  width: double.infinity,
                                  height: double.infinity,
                                  child: AspectRatio(
                                    aspectRatio: aspectRatio ?? 18 / 9,
                                    child: Player(controller: controller!),
                                  ),
                                ),
                      if (isShowControls == true)
                        Positioned(
                          left: 10.w,
                          right: 25.w,
                          top: 30.h,
                          child: VideoPlayerTopWidget(
                            isLive: isLiveMode,
                            videoTitle: videoTitle,
                            onTapMoreInfo: () {
                              showVideoOptionsSheet(context,
                                  onTapQuality: onTapChangeQuality,
                                  selectedSpeed: selectedSpeed,
                                  onTapSelectSpeed: onTapSelectedSpeed,
                                  language: language,
                                  onTapSelectAudio: onTapSelectAudio,
                                  onChangeLoopButton: onChangeLoopButton,
                                  selectedQuality: selectedQuality,
                                  isLoopVideo: isLoopVideo);
                            },
                            onTapTopArrow: () {
                              SystemChrome.setPreferredOrientations([
                                DeviceOrientation.portraitDown,
                                DeviceOrientation.portraitUp,
                              ]);
                              Navigator.of(context).pop();
                            },
                            onTapPlayBackSpeed: onTapPlayBackSpeed,
                          ),
                        ),


                        Positioned(
                        right: isScreenLocked
                            ? 15
                            : 65.w,
                        top: 25.h,
                        child: SafeArea(
                          child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: showLockIcon ? 1.0 : 0.0,
                              child: GestureDetector(
                                onTap: toggleScreenLock,
                                child: Icon(
                                  isScreenLocked ? Icons.lock : Icons.lock_open,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              )),
                        ),
                      ),
                      if (isShowBrightnessSlider == true &&
                          isScreenLocked == false)
                        Positioned(
                          left: 45,
                          top: 75,
                          bottom: 95,
                          child: BrightnessSlider(
                            sliderValue: sliderValue,
                            onChangeSliderValue: setSystemBrightness,
                          ),
                        ),
                      if (isShowBrightnessSlider == true &&
                          isScreenLocked == false)
                        Positioned(
                          left: 48,
                          top: 60,
                          child: RotatingBrightnessWidget(
                            rotationTurns: rotationTurns,
                          ),
                        ),
                      if (isShowVolumeSlider == true && isScreenLocked == false)
                        Positioned(
                          right: 45,
                          top: 75,
                          bottom: 95,
                          child: VolumeUpDownWidget(
                            sliderValue: volumeValue,
                            onChangeVolume: setVolumeUpDown,
                          ),
                        ),
                      if (isShowVolumeSlider == true && isScreenLocked == false)
                        Positioned(
                          right: 48,
                          top: 60,
                          child: AnimatedVolumeUpDownIcon(
                            scale: scale,
                            volumeIcon: volumeIcon,
                          ),
                        ),
                      if (isShowControls == true)
                        Positioned(
                          top: MediaQuery.sizeOf(context).height * 0.43,
                          left: 48,
                          right: 48,
                          child: VideoPlayerCenterIcons(
                            isAdPlaying: isAddPlaying,
                            isLive: isLiveMode,
                            onTapPlayPause: onTapPlayPause,
                            isPlayVideo: isPlayVideo,
                            onTapSeekBackWard: onTapSeekBackWard,
                            onTapSeekForward: onTapSeekForward,
                          ),
                        ),
                      if (isFastForward == true && isLiveMode == false)
                        Positioned(
                            top: MediaQuery.sizeOf(context).height * 0.45,
                            right: 30.w,
                            child: Row(
                              children: [
                                Text(
                                  "10 Sec",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Image.asset(
                                  Assets.fastBackward,
                                  height: 40,
                                  width: 40,
                                ),
                              ],
                            )),
                      if (isFastBackward == true && isLiveMode == false)
                        Positioned(
                            top: MediaQuery.sizeOf(context).height * 0.45,
                            left: 30.w,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  Assets.fastForward,
                                  height: 40,
                                  width: 40,
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Text(
                                  "10 Sec",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            )),
                      if (isShowControls == true)
                        Positioned(
                          left: 15.w,
                          right: 15.w,
                          bottom: 10,
                          child: VideoPlayerSeekBarWidget(
                            onChangeSeekBarEnd:onChangeSeekBarEnd ,
                            onChangeSeekBarStart:onChangeSeekBarStart ,
                            previewController: previewController,
                            isShowAds: isAddPlaying,
                            playedIndexes: playedIndexes ,
                            isShowEpisodes: (seasonsList != null &&
                                seasonsList!.isNotEmpty),
                            onTapEpisodes: onTapEpisodesText,
                            onTapChangeAspectRatioIcons:
                                onTapChangeAspectRatioIcons,
                            aspectRatioIcon: aspectRatioIcons,
                            currentDuration: currentDuration,
                            totalDuration: totalDuration,
                            onChangeSeekBar: onChangeSeekBar,
                            onTapLandScapeMode: onTapLandScapeMode,
                            onTapPipMode: onTapPipMode,
                            adsList: adsList,
                            videoDuration: controller?.value.duration,
                          ),
                        ),
                      (seasonsList != null &&
                              seasonsList!.isNotEmpty &&
                              isPlayerReady &&
                              (isShowEpisodes == true ||
                                  currentDuration == totalDuration))
                          ? Positioned(
                              bottom: 80,
                              left: MediaQuery.sizeOf(context).width * 0.7,
                              right: 90,
                              top: 100,
                              child: NextEpisodesWidget(
                                selectedIndex:selectedIndex,
                                onTapEpisode: onTapEpisode,
                                seasonList: seasonsList ?? [],
                              ))
                          : const SizedBox(),
                    ],
                  ),
          );
  }
}
