import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:oceaniek/ui/views/player/view/provider/video_player_provider.dart';
import 'package:oceaniek/ui/views/player/view/widget/video_player_widget.dart';
import 'package:provider/provider.dart';

import '../../../../models/responses/product.dart';

class VideoPlayerUi extends StatelessWidget {
  final Product productData;
  const VideoPlayerUi({super.key, required this.productData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VideoPlayerUiProvider(productData,context)..init(context),
      child: Consumer<VideoPlayerUiProvider>(
        builder: (context, vm, child) {
          log('vm.isPlayVideo===> ${ vm.isPlayVideo}');
          return Scaffold(
            body: GestureDetector(
              onTap: () {
                vm.showControls(true, isComingHomeGesture: true);
              },
              onDoubleTapDown: (details) {
                final width = MediaQuery.of(context).size.width;

                if (details.globalPosition.dx < width * 0.5) {
                  if(vm.isAddPlaying == false ) {
                    if(!vm.isScreenLocked) {
                      vm.seekToBackWard();
                    }
                  }
                } else {
                  if(vm.isAddPlaying == false) {
                    if(!vm.isScreenLocked) {
                      vm.seekToForward();
                    }
                  }
                }
              },

              onVerticalDragStart: (d) =>
                  vm.onVerticalDragStart(d, context),
              onVerticalDragUpdate: (d) =>
                  vm.onVerticalDragUpdate(d, context),
              onVerticalDragEnd: vm.onVerticalDragEnd,
              child: VideoPlayerWidget(
                onChangeSeekBarStart: vm.onChangeStart,
                onChangeSeekBarEnd: vm.onChangeEnd,
                previewController: vm.previewController,
                selectedQuality: vm.selectedQuality,
                selectedIndex: vm.selectedIndex,
                playedIndexes: vm.playedAdsIndexes,
                adsList: vm.adsList,
                onChangeAdsSeekBar: vm.changePositionAdsSlider,
                isPlayPauseVideo: vm.isPlayPauseAds,
                onTapPlayPauseAd: vm.onTapPlayPauseAds,
                onTapAdBackButton: () {
                  vm.onTapAdsBackButton(context);
                },
                onTapWatchAdsFree: () {
                  vm.onTapWatchAdsFree(context);
                },
                isAddPlaying: vm.isAddPlaying,
                adsController: vm.adsController,
                isShowVolumeSlider: vm.isShowVolumeSlider,
                isShowBrightnessSlider: vm.isShowBrightnessSlider,
                scale: vm.scale,
                volumeIcon: vm.volumeIcon,
                rotationTurns: vm.rotationTurns,
                setVolumeUpDown: vm.onChangeSetVolume,
                volumeValue: vm.videoVolume,
                setSystemBrightness: vm.onChangeBrightness,
                sliderValue: vm.systemBrightness,
                isLiveMode: productData.isLive,
                isPipMode: vm.isPipMode,
                videoTitle: vm.videoTitle,
                showLockIcon: vm.showLockIcon,
                isScreenLocked: vm.isScreenLocked,
                toggleScreenLock: vm.toggleScreenLock,
                isLoopVideo: vm.isLoopVideoChange,
                onChangeLoopButton: vm.onChangeLoopVideo,
                onTapSelectAudio: (v) {
                  vm.onChangeLanguage(v, context);
                },
                language: productData.language ?? '',
                onTapSelectedSpeed: (v) {
                  vm.onTapSelectedSpeed(v, context);
                },
                selectedSpeed: vm.selectedSpeed,
                onTapEpisode: (v,i) {
                  vm.selectedIndex = i;
                  vm.onTapEpisode(v, context);
                  vm.updateProvider();
                },
                onTapEpisodesText: vm.onTapEpisodesText,
                seasonsList: vm.seasonList,
                isShowEpisodes: vm.isShowEpisodes,
                aspectRatio: vm.selectedAspectRatio,
                onTapChangeAspectRatioIcons: vm.onAspectChange,
                aspectRatioIcons: vm.aspectRatioIcons,
                onTapChangeQuality: (v) {
                  vm.changeQuality(v, context);
                },
                isFastBackward: vm.isFastBackWard,
                isFastForward: vm.isFastForward,
                isShowControls: vm.isShowControls,
                isLandScapeMode: vm.isLandScapeMode,
                isPlayerInitialized: vm.isInitialized,
                totalDuration: vm.controller?.value.duration,
                currentDuration: vm.controller?.value.position,
                controller: vm.controller,
                onTapPlayPause: vm.togglePlayPause,
                isPlayVideo: vm.isPlayVideo,
                onTapSeekForward: vm.seekToForward,
                onTapSeekBackWard: vm.seekToBackWard,
                onChangeSeekBar: vm.changePositionSlider,
                onTapPlayBackSpeed: () {
                  vm.onTapChangePlayBackSpeed(context);
                },
                onTapLandScapeMode: () {
                  vm.toggleFullScreen(false);
                },
                onTapPipMode: vm.enterPipMode,
              ),
            ),
          );
        },
      ),
    );
  }
}

// import 'dart:async';
// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_in_app_pip/navigatable_pip_widget.dart';
// import 'package:flutter_in_app_pip/picture_in_picture.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:oceaniek/models/responses/season.dart';
// import 'package:oceaniek/ui/views/player/view/widget/pip_mode_view.dart';
// import 'package:oceaniek/ui/views/player/view/widget/video_player_widget.dart';
// import 'package:pip/pip.dart';
// import 'package:screen_brightness/screen_brightness.dart';
// import 'package:video_player/video_player.dart';
//
// import '../../../../app/common/common_method.dart';
// import '../../../../app/common/common_widget.dart';
// import '../../../../app/locator/service_locator.dart';
// import '../../../../app/router/routes.dart';
// import '../../../../models/responses/payment_success_response.dart';
// import '../../../../models/responses/product.dart';
// import '../../../../services/video_service.dart';
// import '../../../widgets/popup/subscribe_popup.dart';
//
// VideoPlayerController? _controller;
//
// class VideoPlayerUi extends StatefulWidget {
//   final Product productData;
//   const VideoPlayerUi({super.key, required this.productData});
//
//   @override
//   State<VideoPlayerUi> createState() => _VideoPlayerUiState();
// }
//
// class _VideoPlayerUiState extends State<VideoPlayerUi>
//     with WidgetsBindingObserver, SingleTickerProviderStateMixin {
//   bool isPlayVideo = false;
//   final pip = Pip();
//   bool _isInitialized = true;
//   bool isMultiVideoPlayer = true;
//   double currentSpeed = 1.0;
//   double selectedSpeed = 1.0;
//   double? selectedAspectRatio;
//   bool isLandScapeMode = false;
//   Timer? _hideTimer;
//   Timer? _forwardTimer;
//   String videoUrl = '';
//   IconData? aspectRatioIcons;
//   int currentAspectIndex = 0;
//   List<Season> seasonList = [];
//   final ScrollController scrollController = ScrollController();
//   bool isShowEpisodes = false;
//   bool isLoopVideoChange = false;
//   bool isPipMode = false;
//
//   bool isShowControls = false;
//   bool isFastForward = false;
//   bool isFastBackWard = false;
//   Duration? lastPosition;
//   String videoTitle = '';
//   double systemBrightness = 5;
//   double videoVolume = 5;
//   double animatedVideoVolume = 5;
//   double rotationTurns = 0.10;
//   double previousValue = 1.0;
//   AnimationController? _volumeController;
//   Animation<double>? _scale;
//
// // Lock and Unlock ScreenTimer
//   bool isScreenLocked = false;
//   Timer? _lockIconTimer;
//   bool showLockIcon = false;
//
//   List<Map<String, dynamic>> aspectOptions = [
//     {
//       "label": "Original",
//       "value": null,
//       "icon": Icons.crop_original,
//     },
//     {
//       "label": "18:9",
//       "value": 18 / 9,
//       "icon": Icons.crop_16_9,
//     },
//     {
//       "label": "4:3",
//       "value": 4 / 3,
//       "icon": Icons.crop_free,
//     },
//     // {
//     //   "label": "1:1",
//     //   "value": 1 / 1,
//     //   "icon": Icons.crop_square,
//     // },
//     // {
//     //   "label": "Full",
//     //   "value": 0.0,
//     //   "icon": Icons.fit_screen,
//     // },
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addObserver(this);
//
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       await SystemChrome.setPreferredOrientations([
//         DeviceOrientation.landscapeLeft,
//         DeviceOrientation.landscapeRight,
//       ]);
//
//       if (!mounted) return;
//
//       await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//
//       videoUrl = widget.productData.media ?? '';
//       videoTitle = widget.productData.title ?? '';
//       log('Media URL ${videoUrl}');
//
//       initPlayer(videoUrl);
//       setSeason();
//       setAnimatedController();
//     });
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     super.didChangeAppLifecycleState(state);
//
//     if (state == AppLifecycleState.paused) {
//       if (_controller != null &&
//           _controller!.value.isInitialized &&
//           _controller!.value.isPlaying) {
//         enterPipMode();
//       }
//     }
//   }
//
//   setAnimatedController() {
//     _volumeController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 200),
//     );
//     if (_volumeController != null) {
//       _scale = Tween(begin: 1.0, end: 1.25).animate(
//         CurvedAnimation(parent: _volumeController!, curve: Curves.easeOut),
//       );
//     }
//   }
//
//   IconData get volumeIcon {
//     if (animatedVideoVolume == 0) return Icons.volume_off;
//     if (animatedVideoVolume < 0.33) return Icons.volume_mute;
//     if (animatedVideoVolume < 0.66) return Icons.volume_down;
//     return Icons.volume_up;
//   }
//
//   void toggleScreenLock() {
//     //  Toggle lock state
//     isScreenLocked = !isScreenLocked;
//
//     // Always show the lock icon immediately
//     showLockIcon = true;
//
//     //  When unlocking → show controls
//     if (!isScreenLocked) {
//       isShowControls = true;
//     }
//
//     // When locking → hide controls (lock mode UI only shows lock icon)
//     if (isScreenLocked) {
//       isShowControls = false;
//     }
//
//     setState(() {});
//
//     // Start auto-hide timer for lock icon
//     _lockIconTimer?.cancel();
//     _lockIconTimer = Timer(const Duration(seconds: 3), () {
//       if (isScreenLocked) {
//         showLockIcon = false;
//         setState(() {});
//       }
//     });
//   }
//
//   Future saveVideoDuration() async {
//     if (_controller != null && _controller!.value.duration.inMilliseconds > 0) {
//       var data = {
//         "product_id": widget.productData.id ?? 0,
//         "paused_time": formatMicrosecondsDuration(
//             _controller?.value.position ?? Duration.zero),
//         "watch_hours": _controller?.value.duration.inMinutes
//       };
//
//       PaymentSuccessResponse? response =
//           await locator<VideoService>().postWatchedDuration(data);
//
//       if (response != null) {
//         log('Watch Time Saved');
//       }
//     }
//   }
//
//   void onTapEpisodesText() {
//     isShowEpisodes = !isShowEpisodes;
//     setState(() {});
//
//     log('isShowEpisodes ${isShowEpisodes}');
//   }
//
//   void onChangeLoopVideo(bool value) {
//     isLoopVideoChange = value;
//
//     if (_controller != null) {
//       _controller!.setLooping(value);
//       final isCompleted =
//           _controller!.value.position >= _controller!.value.duration &&
//               _controller!.value.isCompleted;
//
//       if (isCompleted) {
//         _controller!.seekTo(Duration.zero); // or Duration.zero
//         _controller!.play();
//       }
//     } else {
//       _controller!.setLooping(value);
//     }
//     setState(() {});
//   }
//
//   void onChangeLanguage(String v) {
//     Navigator.of(context).pop();
//   }
//
//   void onTapEpisode(Episode episode) {
//     isShowEpisodes = false;
//
//     if (episode.media == null) {
//       showSubscriptionPopupVideoPlayer(context, () async {
//         Navigator.pop(context);
//         SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//         SystemChrome.setPreferredOrientations([
//           DeviceOrientation.portraitDown,
//           DeviceOrientation.portraitUp,
//         ]);
//
//         await Navigator.of(context)
//             .pushReplacementNamed(AppRoutes.subscriptions);
//       }, "Subscribe now to access this show/movie and enjoy unlimited streaming of all our premium content!");
//     } else {
//       _controller?.pause();
//       _controller?.dispose();
//       videoTitle = episode.title ?? '';
//       initPlayer(episode.media ?? '');
//     }
//
//     setState(() {});
//   }
//
//   void setSeason() {
//     if (widget.productData.seasons != null &&
//         widget.productData.seasons!.isNotEmpty) {
//       seasonList = widget.productData.seasons ?? [];
//       seasonList.first.episodes
//           ?.removeWhere((v) => v.id == widget.productData.id);
//     } else {
//       seasonList = [];
//     }
//
//     setState(() {});
//   }
//
//   void onAspectChange() {
//     if (currentAspectIndex < aspectOptions.length - 1) {
//       currentAspectIndex += 1;
//     } else if (currentAspectIndex == aspectOptions.length - 1) {
//       currentAspectIndex = 0;
//     }
//
//     selectedAspectRatio = aspectOptions[currentAspectIndex]['value'] ??
//         _controller?.value.aspectRatio;
//     aspectRatioIcons = aspectOptions[currentAspectIndex]['icon'];
//
//     setState(() {});
//     log('Index ${currentAspectIndex}');
//     log('selectedAspectRatio ${selectedAspectRatio}');
//   }
//
//   Future<void> initPlayer(String url, {bool? isComingQuality}) async {
//     try {
//       _isInitialized = true;
//       isShowControls = false;
//       showLockIcon = false;
//       setState(() {});
//       log('Media URL ${url}');
//
//       _controller = VideoPlayerController.networkUrl(
//         Uri.parse(
//             // 'https://stream.fastpix.io/aa4cfe9e-7498-4c60-919a-3e02e4e124be.m3u8',
//             url),
//       );
//
//       await _controller!.initialize().then((v) async {
//         _isInitialized = false;
//         isShowControls = true;
//         showLockIcon = true;
//
//         if (widget.productData.continueWatch != null) {
//           final seekPosition = parseFlexibleDuration(
//             widget.productData.continueWatch ?? '0:00:00',
//           );
//           await _controller?.seekTo(seekPosition);
//
//           log('Done===1 $seekPosition');
//         }
//
//         if (isComingQuality == true) {
//           if (lastPosition != null &&
//               lastPosition! < _controller!.value.duration) {
//             await _controller?.seekTo(lastPosition!);
//             // await _controller?.play();
//           }
//         }
//
//         if (_controller!.value.isCompleted) {
//           saveVideoDuration();
//         }
//
//         _controller?.addListener(_onControllerUpdateListener);
//
//         if (mounted) {
//           setState(() {});
//           await _controller?.play();
//         }
//       });
//     } catch (e, stackTrace) {
//       log('❌ Error in initPlayer: $e');
//       log('StackTrace: $stackTrace');
//
//       if (mounted) {
//         setState(() {});
//       }
//     } finally {
//       _isInitialized = false;
//       isShowControls = true;
//       showLockIcon = true;
//     }
//   }
//
//   void changeQuality(String quality) async {
//     if (_controller != null) {
//       if (_controller!.value.isInitialized) {
//         lastPosition = _controller?.value.position;
//         await _controller?.pause();
//       }
//     }
//     if (quality == '240p') {
//       if (widget.productData.media != null) {
//         videoUrl =
//             createQualityUrl(widget.productData.media ?? '', "play_240p.mp4");
//
//         initPlayer(videoUrl, isComingQuality: true);
//       }
//     } else if (quality == '360') {
//       if (widget.productData.media != null) {
//         videoUrl =
//             createQualityUrl(widget.productData.media ?? '', "play_360p.mp4");
//         initPlayer(videoUrl, isComingQuality: true);
//       }
//     } else if (quality == '480p') {
//       if (widget.productData.media != null) {
//         videoUrl =
//             createQualityUrl(widget.productData.media ?? '', "play_480p.mp4");
//         initPlayer(videoUrl, isComingQuality: true);
//       }
//     } else if (quality == '720p') {
//       if (widget.productData.media != null) {
//         videoUrl =
//             createQualityUrl(widget.productData.media ?? '', "play_720p.mp4");
//         initPlayer(videoUrl, isComingQuality: true);
//       }
//     }
//     log('VideoUrl==>${videoUrl}');
//     Navigator.pop(context);
//     setState(() {});
//   }
//
//   void _onControllerUpdateListener() {
//     if (_controller != null) {
//       if (_controller!.value.isPlaying) {
//         isPlayVideo = true;
//         // showControls(false);
//       } else if (_controller!.value.isCompleted) {
//         isPlayVideo = false;
//       }
//
//       if (_controller!.value.isBuffering) {
//         _isInitialized = true;
//       } else {
//         _isInitialized = false;
//       }
//     }
//     setState(() {});
//   }
//
//   void showControls(bool show, {bool isComingHomeGesture = false}) {
//     log('showLockIcon${showLockIcon}');
//     log('isScreenLocked${isScreenLocked}');
//     log('isShowEpisodes${isShowEpisodes}');
//     if (isScreenLocked == false) {
//       // Cancel any running hide timers
//       _hideTimer?.cancel();
//
//       // CASE 1: User tapped the screen
//
//       if (isComingHomeGesture) {
//         // If controls are visible → HIDE
//         if (isShowControls) {
//           isShowControls = false;
//           showLockIcon = false;
//           isShowEpisodes = false;
//           setState(() {});
//           return;
//         }
//
//         // If controls are hidden → SHOW
//         isShowControls = true;
//         showLockIcon = true;
//         isShowEpisodes = false;
//
//         // If video is playing → auto hide after 5 sec
//         if (isPlayVideo) {
//           _hideTimer = Timer(const Duration(seconds: 5), () {
//             isShowControls = false;
//             showLockIcon = false;
//             isShowEpisodes = false;
//             setState(() {});
//           });
//         }
//
//         setState(() {});
//         return;
//       }
//
//       // CASE 2: Normal show/hide calls
//
//       if (show) {
//         isShowControls = true;
//
//         // auto hide only if playing\
//         if (isPlayVideo) {
//           _hideTimer = Timer(const Duration(seconds: 5), () {
//             isShowControls = false;
//             showLockIcon = false;
//             isShowEpisodes = false;
//             setState(() {});
//           });
//         }
//       } else {
//         // hide controls with 5 sec timer
//         _hideTimer = Timer(const Duration(seconds: 5), () {
//           isShowControls = false;
//           showLockIcon = false;
//           isShowEpisodes = false;
//           setState(() {});
//         });
//       }
//     } else {
//       showLockIcon = true;
//       isShowControls = false;
//       isShowEpisodes = false;
//     }
//     log('isShowEpisodes2${isShowEpisodes}');
//     setState(() {});
//   }
//
//   void togglePlayPause() {
//     if (_controller != null) {
//       if (_controller!.value.isPlaying) {
//         _controller?.pause();
//         isPlayVideo = false;
//         saveVideoDuration();
//         showControls(true);
//       } else {
//         if (_controller!.value.position >= _controller!.value.duration) {
//           _controller?.seekTo(Duration.zero);
//           isPlayVideo = true;
//         }
//         _controller?.play();
//         isPlayVideo = true;
//         showControls(false);
//         log('Duration====> ${_controller?.value.position}');
//       }
//       setState(() {});
//     }
//   }
//
//   void seekToForward() {
//     if (_controller != null) {
//       final currentPosition = _controller!.value.position;
//       final duration = _controller?.value.duration;
//       const skipDuration = Duration(seconds: 10);
//
//       final newPosition = currentPosition + skipDuration;
//       if (newPosition < duration!) {
//         isFastForward = true;
//         _forwardTimer = Timer(const Duration(milliseconds: 300), () {
//           isFastForward = false;
//           setState(() {});
//           _forwardTimer?.cancel();
//         });
//         _controller?.seekTo(newPosition);
//       } else {
//         _controller?.seekTo(duration);
//       }
//     }
//   }
//
//   void onTapSelectedSpeed(double speed) {
//     selectedSpeed = speed;
//     _controller?.setPlaybackSpeed(speed);
//     Navigator.of(context).pop();
//     setState(() {});
//   }
//
//   void seekToBackWard() {
//     if (_controller != null) {
//       final currentPosition = _controller!.value.position;
//       const skipDuration = Duration(seconds: 10);
//
//       final newPosition = currentPosition - skipDuration;
//       if (newPosition > Duration.zero) {
//         isFastBackWard = true;
//         _forwardTimer = Timer(const Duration(milliseconds: 300), () {
//           isFastBackWard = false;
//           setState(() {});
//           _forwardTimer?.cancel();
//         });
//         _controller?.seekTo(newPosition);
//       } else {
//         _controller?.seekTo(Duration.zero);
//       }
//     }
//   }
//
//   void changePositionSlider(double value) {
//     log('changes');
//     if (_controller != null) {
//       if (_controller!.value.isInitialized) {
//         final newPosition = Duration(seconds: value.toInt());
//         _controller?.seekTo(newPosition);
//       }
//     }
//     setState(() {});
//   }
//
//   void setPlayerPlayBackSpeed(double speed) {
//     if (_controller != null) {
//       _controller?.setPlaybackSpeed(speed);
//     }
//   }
//
//   void onTapChangePlayBackSpeed() {
//     showPlaybackSpeedBottomSheet(context, currentSpeed, (v) {
//       setPlayerPlayBackSpeed(v);
//       currentSpeed = v;
//       setState(() {});
//     });
//   }
//
//   void toggleFullScreen(bool isFullScreen) {
//     if (isFullScreen) {
//       SystemChrome.setPreferredOrientations([
//         DeviceOrientation.landscapeLeft,
//         DeviceOrientation.landscapeRight,
//       ]);
//       isLandScapeMode = true;
//     } else {
//       SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//     }
//   }
//
//   Future<void> setSystemBrightness(double brightness) async {
//     try {
//       log('Brightness${brightness}');
//       await ScreenBrightness.instance.setSystemScreenBrightness(brightness);
//     } catch (e) {
//       debugPrint(e.toString());
//       throw 'Failed to set system brightness';
//     }
//   }
//
//   void onChangeBrightness(double value) {
//     setState(() => systemBrightness = value);
//     final brightness = value / 10;
//
//     setSystemBrightness(brightness);
//     _onChangeBrightness(value);
//   }
//
//   Future<void> _onChangeBrightness(double value) async {
//     try {
//       final newBrightness = value / 10;
//
//       // Rotation logic
//       if (value > previousValue) {
//         rotationTurns += 0.10; // clockwise
//       } else {
//         rotationTurns -= 0.10; // anti-clockwise
//       }
//
//       previousValue = value;
//
//       await ScreenBrightness.instance.setSystemScreenBrightness(newBrightness);
//
//       setState(() {});
//     } catch (e) {
//       debugPrint("Brightness error: $e");
//     }
//   }
//
//   void onChangeSetVolume(double value) {
//     if (_controller == null || !_controller!.value.isInitialized) {
//       print("Video controller not ready");
//       return;
//     }
//
//     final newVolume = value / 10; // convert 0–10 to 0–1
//
//     _controller!.setVolume(newVolume);
//
//     setState(() {
//       videoVolume = value;
//       animatedVideoVolume = newVolume;
//     });
//
//     print("Volume set to: $newVolume");
//   }
//
//   void enterPipMode() async {
//     log('Enter in PIP Modea');
//
//     final options = PipOptions(
//       autoEnterEnabled: true,
//       aspectRatioX: 16,
//       aspectRatioY: 9,
//     );
//
//     await pip.setup(options);
//
//     await pip.start(); // enters PiP
//     isPipMode = true;
//
//     startPipObserver();
//
//     setState(() {});
//   }
//
//   void startPipObserver() async {
//     await pip.registerStateChangedObserver(PipStateChangedObserver(
//       onPipStateChanged: (state, error) {
//         switch (state) {
//           case PipState.pipStateStarted:
//             print('PiP started successfully');
//             break;
//           case PipState.pipStateStopped:
//             print('PiP stopped');
//             isPipMode = false;
//             setState(() {});
//             break;
//           case PipState.pipStateFailed:
//             print('PiP failed: $error');
//             break;
//         }
//       },
//     ));
//   }
//
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//       SystemChrome.setPreferredOrientations([
//         DeviceOrientation.portraitDown,
//         DeviceOrientation.portraitUp,
//       ]);
//       _controller?.pause();
//       _controller?.dispose();
//
//       _hideTimer?.cancel();
//       _forwardTimer?.cancel();
//       saveVideoDuration();
//       WidgetsBinding.instance.removeObserver(this);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//
//       body: GestureDetector(
//         onTap: () {
//           showControls(true, isComingHomeGesture: true);
//         },
//         onDoubleTapDown: (details) {
//           final width = MediaQuery.of(context).size.width;
//
//           if (details.globalPosition.dx < width * 0.5) {
//             seekToBackWard();
//           } else {
//             seekToForward();
//           }
//         },
//         child: VideoPlayerWidget(
//           scale: _scale,
//           volumeIcon:volumeIcon ,
//           rotationTurns: rotationTurns,
//           setVolumeUpDown: onChangeSetVolume,
//           volumeValue: videoVolume,
//           setSystemBrightness: onChangeBrightness,
//           sliderValue: systemBrightness,
//           isLiveMode: widget.productData.isLive,
//           isPipMode: isPipMode,
//           videoTitle: videoTitle,
//           showLockIcon: showLockIcon,
//           isScreenLocked: isScreenLocked,
//           toggleScreenLock: toggleScreenLock,
//           isLoopVideo: isLoopVideoChange,
//           onChangeLoopButton: onChangeLoopVideo,
//           onTapSelectAudio: onChangeLanguage,
//           language: widget.productData.language ?? '',
//           onTapSelectedSpeed: onTapSelectedSpeed,
//           selectedSpeed: selectedSpeed,
//           onTapEpisode: onTapEpisode,
//           onTapEpisodesText: onTapEpisodesText,
//           seasonsList: seasonList,
//           isShowEpisodes: isShowEpisodes,
//           aspectRatio: selectedAspectRatio,
//           onTapChangeAspectRatioIcons: onAspectChange,
//           aspectRatioIcons: aspectRatioIcons,
//           onTapChangeQuality: changeQuality,
//           isFastBackward: isFastBackWard,
//           isFastForward: isFastForward,
//           isShowControls: isShowControls,
//           isLandScapeMode: isLandScapeMode,
//           isPlayerInitialized: _isInitialized,
//           totalDuration: _controller?.value.duration,
//           currentDuration: _controller?.value.position,
//           controller: _controller,
//           onTapPlayPause: togglePlayPause,
//           isPlayVideo: isPlayVideo,
//           onTapSeekForward: seekToForward,
//           onTapSeekBackWard: seekToBackWard,
//           onChangeSeekBar: changePositionSlider,
//           onTapPlayBackSpeed: onTapChangePlayBackSpeed,
//           onTapLandScapeMode: () {
//             toggleFullScreen(false);
//           },
//           onTapPipMode: enterPipMode,
//         ),
//       ),
//     );
//   }
// }
