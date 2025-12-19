import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oceaniek/ui/views/player/view/widget/video_player_center_icons.dart';
import 'package:oceaniek/ui/views/player/view/widget/video_player_seek_bar_widget.dart';
import 'package:video_player/video_player.dart';

class AdsWidget extends StatelessWidget {
  final VideoPlayerController? adsController;
  final VoidCallback? onTapAdFree;
  final bool? isShowAds;
  final bool? isPlayPauseVideo;
  final VoidCallback? onTapAdBackButton;
  final VoidCallback onTapPlayPause;
  final Function(double)? onChangeSeekBar;
  final bool? isShowControls;
  AdsWidget(
      {super.key,
      this.adsController,
      this.isShowAds,
      this.onTapAdFree,
      this.onTapAdBackButton,
      required this.onTapPlayPause,
      this.isPlayPauseVideo,
      this.onChangeSeekBar,
      this.isShowControls});

  @override
  Widget build(BuildContext context) {
    return adsController != null
        ? Stack(
            children: [
              SizedBox(
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: adsController?.value.size.width,
                      height: adsController?.value.size.height,
                      child: VideoPlayer(adsController!),
                    ),
                  ),
                ),
              ),
              if (isShowControls ?? false)
                Positioned(
                  top: MediaQuery.sizeOf(context).height * 0.43,
                  left: 48,
                  right: 48,
                  child: VideoPlayerCenterIcons(
                    onTapPlayPause: onTapPlayPause,
                    isAdPlaying: isShowAds,
                    isPlayVideo: isPlayPauseVideo,
                  ),
                ),
              if (isShowControls ?? false)
                Positioned(
                  left: 15.w,
                  right: 15.w,
                  bottom: 20,
                  child: VideoPlayerSeekBarWidget(
                    currentDuration:
                        adsController?.value.position ?? Duration.zero,
                    totalDuration:
                        adsController?.value.duration ?? Duration.zero,
                    isShowAds: isShowAds,
                    onChangeSeekBar: onChangeSeekBar,
                  ),
                ),
              if (isShowControls ?? false)
                Positioned(
                    right: 45,
                    bottom: 70,
                    child: AdsFreeWidget(
                      onTapAdFree: onTapAdFree,
                    )),
              if (isShowControls ?? false)
                Positioned(
                  top: 30,
                  left: 25,
                  child: InkWell(
                      onTap: onTapAdBackButton,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 3, vertical: 5),
                        child: Icon(
                          Icons.keyboard_backspace_rounded,
                          color: Colors.white,
                        ),
                      )),
                )
            ],
          )
        : SizedBox();
  }
}

class AdsFreeWidget extends StatelessWidget {
  final VoidCallback? onTapAdFree;
  const AdsFreeWidget({super.key, this.onTapAdFree});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapAdFree,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: Colors.green,
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            // stops: [0.0, 1.0],
            colors: [
              Colors.green.withOpacity(0.4), // dark at bottom
              Colors.green.withOpacity(0.8), // dark at bottom
              Colors.green,
              // Color(0xff159F48),
              // Color(0xff109746),
              // Color(0xff098640),
            ],
          ),
        ),
        child: Text(
          'Watch Ads free',
          style: TextStyle(fontSize: 12),
        ),
      ),
    );
  }
}
