import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oceaniek/app/constants/strings.dart';
import 'package:pip/pip.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../../../app/common/common_method.dart';
import '../../../../../app/common/common_widget.dart';
import '../../../../../app/locator/service_locator.dart';
import '../../../../../app/router/routes.dart';
import '../../../../../models/common/ads.dart';
import '../../../../../models/responses/payment_success_response.dart';
import '../../../../../models/responses/product.dart';
import '../../../../../models/responses/season.dart';
import '../../../../../services/user_service.dart';
import '../../../../../services/video_service.dart';
import '../../../../widgets/popup/subscribe_popup.dart';
import 'package:flutter_volume_controller/flutter_volume_controller.dart';

class VideoPlayerUiProvider extends ChangeNotifier with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  VideoPlayerController? _adsController;
  final UserService? _userService = locator<UserService>();
  bool isPlayVideo = false;
  bool _wasPlayingBeforePause = false;
  double _startBrightness = 0;
  double _startVolume = 0;
  double _dragStartY = 0;
  final pip = Pip();
  bool isInitialized = true;
  bool isMultiVideoPlayer = true;
  double currentSpeed = 1.0;
  double selectedSpeed = 1.0;
  double? selectedAspectRatio;
  bool isLandScapeMode = false;
  Timer? _hideTimer;
  Timer? _forwardTimer;
  String videoUrl = '';
  IconData? aspectRatioIcons;
  int currentAspectIndex = 0;
  List<Season> seasonList = [];
  final ScrollController scrollController = ScrollController();
  bool isShowEpisodes = false;
  bool isLoopVideoChange = false;
  bool isPipMode = false;
  String selectedQuality = 'Auto';

  bool isShowControls = false;
  bool isFastForward = false;
  bool isFastBackWard = false;
  Duration? lastPosition;
  String videoTitle = '';
  double systemBrightness = 5;
  double videoVolume = 5;
  double animatedVideoVolume = 5;
  double rotationTurns = 0.10;
  double previousValue = 1.0;
  AnimationController? volumeController;
  Animation<double>? scale;
  int playingAddIndex = 0;
  bool is3MinutePopupShown = false;

  bool isScreenLocked = false;
  Timer? _lockIconTimer;
  bool showLockIcon = false;
  bool isAddPlaying = false;
  int adsIndex = 0;
  int selectedIndex = 0;
  bool isShowVolumeSlider = false;
  bool isShowBrightnessSlider = false;
  Timer? _sliderHideTimer;
  List<Ads> adsList = [];
  List<Ads> crossedAdIndexes = [];
  bool isPlayPauseAds = true;
  bool isStartAdd = true;
  int previousAdIndex = 0;
  Duration previousVideoPosition = Duration.zero;
  List<double> playedAdsIndexes = [];
  StreamSubscription<double>? volumeSubscription;
  VideoPlayerController? previewController;
  BuildContext buildContext;
  String threeMinVideoUrl = '';
  int watchTime = 0;
  VideoPlayerController? get controller => _controller;
  VideoPlayerController? get adsController => _adsController;
  int onSeekBarStartChange = 0;
  int onSeekBarEndChange = 0;

  List<Map<String, dynamic>> aspectOptions = [
    {"label": "Original", "value": null, "icon": Icons.crop_original},
    {"label": "18:9", "value": 18 / 9, "icon": Icons.crop_5_4_sharp},
    {"label": "4:3", "value": 4 / 3, "icon": Icons.crop_free},
  ];

  Product productData;

  VideoPlayerUiProvider(this.productData, this.buildContext);

  void init(BuildContext context) async {
    WidgetsBinding.instance.addObserver(this);
    WidgetsFlutterBinding.ensureInitialized();
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WakelockPlus.enable();
    getAds(productData.id ?? 0);

    videoUrl = productData.media ?? '';
    videoTitle = productData.title ?? '';
    setAnimatedController(context);
    setSeason();
    if (videoUrl.isNotEmpty) {
      await initPlayer(videoUrl);
    }
    startVolumeListener();
  }

  void startVolumeListener() {
    // Prevent duplicate listeners
    volumeSubscription?.cancel();

    volumeSubscription = FlutterVolumeController.addListener((systemVolume) {
      // systemVolume = 0–1
      debugPrint("System volume changed: $systemVolume");

      // Update your UI
      animatedVideoVolume = systemVolume;
      videoVolume = (systemVolume * 10).clamp(0, 10);

      notifyListeners();
    });
  }

  void showSlider(String type) {
    // Cancel any existing timer
    _sliderHideTimer?.cancel();

    if (type == 'volume') {
      isShowVolumeSlider = true;
      isShowBrightnessSlider = false;
    } else if (type == 'brightness') {
      isShowBrightnessSlider = true;
      isShowVolumeSlider = false;
    }

    notifyListeners();

    // Auto-hide after 5 seconds
    _sliderHideTimer = Timer(const Duration(seconds: 5), () {
      isShowVolumeSlider = false;
      isShowBrightnessSlider = false;
      notifyListeners();
    });
  }

  void onTapAdsBackButton(BuildContext context) {
    Navigator.of(context).pop();
  }

  void onAdPlayed(double value) {
    if (!playedAdsIndexes.contains(value)) {
      playedAdsIndexes.add(value);
      notifyListeners();
    }
  }

  void onTapWatchAdsFree(BuildContext context) {
    showAdChoiceDialog(context, () {
      Navigator.of(context).pop();
    }, () {
      if (_controller != null) {
        if (_controller!.value.isPlaying) {
          _controller?.pause();
          _controller?.dispose();
          _controller = null;
        }
      }
      if (_adsController != null) {
        if (_adsController!.value.isPlaying) {
          _adsController?.pause();
          _adsController?.dispose();
          _adsController = null;
        }
      }

      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitDown,
        DeviceOrientation.portraitUp,
      ]);
      Navigator.of(context).pushNamedAndRemoveUntil(
        arguments: {'isComingVideo': true},
        AppRoutes.subscriptions,
        ModalRoute.withName(
            AppRoutes.bottomBarScreen), // keep home, remove others
      );
      // Navigator.of(context).pushReplacementNamed(AppRoutes.subscriptions);
    });

    // Navigator.of(context).pushReplacementNamed(AppRoutes.subscriptions);
  }

  void setAnimatedController(BuildContext context) {
    volumeController = AnimationController(
      vsync: Navigator.of(context),
      duration: const Duration(milliseconds: 200),
    );

    scale = Tween(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: volumeController!, curve: Curves.easeOut),
    );
  }

  IconData get volumeIcon {
    if (animatedVideoVolume == 0) return Icons.volume_off;
    if (animatedVideoVolume < 0.33) return Icons.volume_mute;
    if (animatedVideoVolume < 0.66) return Icons.volume_down;
    return Icons.volume_up;
  }

  void toggleScreenLock() {
    isScreenLocked = !isScreenLocked;
    showLockIcon = true;

    if (!isScreenLocked) isShowControls = true;
    if (isScreenLocked) isShowControls = false;

    notifyListeners();

    _lockIconTimer?.cancel();
    _lockIconTimer = Timer(const Duration(seconds: 3), () {
      if (isScreenLocked) {
        showLockIcon = false;
        notifyListeners();
      }
    });
  }

  Future saveVideoDuration({int? watchTime}) async {
    if (_controller != null && _controller!.value.duration.inMilliseconds > 0) {
      var data = {
        "product_id": productData.id ?? 0,
        "paused_time": formatMicrosecondsDuration(
            _controller?.value.position ?? Duration.zero),
        "watch_hours": _controller?.value.duration.inMinutes,
        "watch_minutes": watchTime ?? '0',
      };

      log('SaveVideoDuration===> ${data}');

      PaymentSuccessResponse? response =
          await locator<VideoService>().postWatchedDuration(data);

      if (response != null) {
        log('Watch Time Saved');
      }
    }
  }

  Future<void> getAds(int productId,
      {bool? isComingEpisodes, bool? isMediaNull, String? mediaUrl}) async {
    try {
      log('productData.media====> ${productData.media}');
      log('isMediaNull====> ${isMediaNull}');
      adsList.clear();
      final response = await locator<VideoService>().getAds(productId);

      if (response != null) {
        if (isComingEpisodes == true) {
          if (isMediaNull == true) {
            _controller?.dispose();
            await initPlayer(mediaUrl ?? '', isMediaNull: isMediaNull);
          } else {
            _controller?.dispose();
            adsList = response.ads ?? [];
            initPlayer(mediaUrl ?? '');
          }
        } else if (productData.subscription == false &&
            isSubscriptionActive(
                    purchasedAt: _userService?.user.purchased_at,
                    expirationAt: _userService?.user.expirationAt) ==
                false) {
          adsList = response.ads ?? [];
          if (productData.continueWatch != null) {
            for (var i in adsList) {
              log('productData.continueWatch===>${productData.continueWatch}');
              log('i.timeStr===>${i.timeStr}');
              if (convertStringToDuration(i.timeStr ?? '0') <
                  convertStringToDuration(productData.continueWatch ?? '0')) {
                double playedMinutes =
                    double.tryParse(i.minute.toString()) ?? 0.0;
                onAdPlayed(playedMinutes);
              }
            }
          }
        } else if (productData.media == null) {
          await initPlayer(response.video_url ?? '');
        }
      }
    } on SocketException {
      print(" No internet connection");
    } catch (e) {
      print(" Unexpected error: $e");
    }
    notifyListeners();
  }

  void changePositionSlider(double value) {
    log('value===1==>   ${value}');

    if (previewController == null ||
        _controller == null ||
        !_controller!.value.isInitialized) return;

    final newPosition = Duration(seconds: value.toInt());
    final currentPosition = _controller!.value.position;

    // Save previous position
    previousVideoPosition = currentPosition;

    // Check forward seek
    bool isForwardSeek = newPosition > previousVideoPosition;
    if (isForwardSeek) {
      playingAddSeekForward(newPosition, previousVideoPosition);
    }

    // ----- PERFORM SEEK -----
    _controller!.seekTo(newPosition);
    previewController!.seekTo(newPosition);
    notifyListeners();
  }

  void changePositionAdsSlider(double value) {
    log('Ads changes');
    if (_adsController != null) {
      if (_adsController!.value.isInitialized) {
        final newPosition = Duration(seconds: value.toInt());
        // _adsController?.seekTo(newPosition);
      }
    }
    notifyListeners();
  }

  void onTapChangePlayBackSpeed(BuildContext context) {
    showPlaybackSpeedBottomSheet(context, currentSpeed, (v) {
      setPlayerPlayBackSpeed(v);
      currentSpeed = v;
      notifyListeners();
    });
  }

  void setPlayerPlayBackSpeed(double speed) {
    if (_controller != null) {
      _controller?.setPlaybackSpeed(speed);
    }
  }

  void toggleFullScreen(bool isFullScreen) {
    if (isFullScreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      isLandScapeMode = true;
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  void onTapEpisodesText() {
    isShowEpisodes = !isShowEpisodes;
    notifyListeners();

    log('isShowEpisodes ${isShowEpisodes}');
  }

  void onTapEpisode(Episode episode, BuildContext context) async {
    isShowEpisodes = false;
    is3MinutePopupShown = false;

    _controller?.pause();
    videoTitle = episode.title ?? '';
    await getAds(episode.id ?? 0,
        isComingEpisodes: true,
        isMediaNull: episode.media == null ? false : true,
        mediaUrl: episode.media ?? '');

    notifyListeners();
  }

  void onChangeLoopVideo(bool value) {
    isLoopVideoChange = value;

    if (_controller != null) {
      _controller!.setLooping(value);
      final isCompleted =
          _controller!.value.position >= _controller!.value.duration &&
              _controller!.value.isCompleted;

      if (isCompleted) {
        _controller!.seekTo(Duration.zero); // or Duration.zero
        _controller!.play();
      }
    } else {
      _controller!.setLooping(value);
    }
    notifyListeners();
  }

  void onTapSelectedSpeed(double speed, BuildContext context) {
    selectedSpeed = speed;
    _controller?.setPlaybackSpeed(speed);
    Navigator.of(context).pop();
    notifyListeners();
  }

  void onChangeLanguage(String v, BuildContext context) {
    Navigator.of(context).pop();
  }

  void onAspectChange() {
    if (currentAspectIndex < aspectOptions.length - 1) {
      currentAspectIndex += 1;
    } else if (currentAspectIndex == aspectOptions.length - 1) {
      currentAspectIndex = 0;
    }

    selectedAspectRatio = aspectOptions[currentAspectIndex]['value'] ??
        _controller?.value.aspectRatio;
    aspectRatioIcons = aspectOptions[currentAspectIndex]['icon'];

    notifyListeners();
    log('Index ${currentAspectIndex}');
    log('selectedAspectRatio ${selectedAspectRatio}');
  }

  void changeQuality(String quality, BuildContext context) async {
    selectedQuality = quality;
    if (_controller != null) {
      if (_controller!.value.isInitialized) {
        lastPosition = _controller?.value.position;
        await _controller?.pause();
      }
    }
    if (quality == 'Auto') {
      if (productData.media != null) {
        videoUrl = productData.media ?? '';
        initPlayer(videoUrl, isComingQuality: true);
      }
    } else if (quality == '240p') {
      if (productData.media != null) {
        videoUrl = createQualityUrl(productData.media ?? '', "play_240p.mp4");
        initPlayer(videoUrl, isComingQuality: true);
      }
    } else if (quality == '360p') {
      if (productData.media != null) {
        videoUrl = createQualityUrl(productData.media ?? '', "play_360p.mp4");
        initPlayer(videoUrl, isComingQuality: true);
      }
    } else if (quality == '480p') {
      if (productData.media != null) {
        videoUrl = createQualityUrl(productData.media ?? '', "play_480p.mp4");
        initPlayer(videoUrl, isComingQuality: true);
      }
    } else if (quality == '720p') {
      if (productData.media != null) {
        videoUrl = createQualityUrl(productData.media ?? '', "play_720p.mp4");
        initPlayer(videoUrl, isComingQuality: true);
      }
    }
    log('VideoUrl==>${videoUrl}');
    Navigator.pop(context);
    notifyListeners();
  }

  void playingAddSeekForward(
      Duration currentPosition, Duration previousVideoPosition) {
    crossedAdIndexes.clear();

    // Determine forward or backward seek
    bool isForwardSeek = currentPosition > previousVideoPosition;

    for (int i = 0; i < adsList.length; i++) {
      Duration adTime =
          convertStringToDuration(adsList[i].timeStr ?? '0:00:00');

      if (isForwardSeek) {
        // User moved forward in timeline
        if (adTime > previousVideoPosition && adTime <= currentPosition) {
          crossedAdIndexes.add(adsList[i]);
        }
      }
    }

    if (crossedAdIndexes.isNotEmpty) {
      final lastAd = crossedAdIndexes.last;
      if (lastAd.adUrl != null && lastAd.adUrl!.isNotEmpty) {
        log('playedAdsIndexes===1=> ${playedAdsIndexes}');
        double lastAdTime = double.tryParse(lastAd.minute.toString()) ?? 0.0;
        if (!playedAdsIndexes.contains(lastAdTime)) {
          initAdsPlayer(lastAd.adUrl!);
          onAdPlayed(lastAdTime);
        }
      }
    }
  }

  void seekToForward() {
    if (_controller != null) {
      final currentPosition = _controller!.value.position;
      final duration = _controller?.value.duration;
      const skipDuration = Duration(seconds: 10);

      final newPosition = currentPosition + skipDuration;
      if (newPosition < duration!) {
        previousVideoPosition = _controller!.value.position;
        playingAddSeekForward(newPosition, previousVideoPosition);
        isFastForward = true;
        _forwardTimer = Timer(const Duration(milliseconds: 300), () {
          isFastForward = false;
          notifyListeners();
          _forwardTimer?.cancel();
        });
        _controller?.seekTo(newPosition);
      } else {
        _controller?.seekTo(duration);
      }
    }
  }

  void seekToBackWard() {
    if (_controller != null) {
      final currentPosition = _controller!.value.position;
      const skipDuration = Duration(seconds: 10);

      final newPosition = currentPosition - skipDuration;
      if (newPosition > Duration.zero) {
        isFastBackWard = true;
        _forwardTimer = Timer(const Duration(milliseconds: 300), () {
          isFastBackWard = false;
          notifyListeners();
          _forwardTimer?.cancel();
        });
        _controller?.seekTo(newPosition);
      } else {
        _controller?.seekTo(Duration.zero);
      }
    }
  }

  Future<void> initPlayer(String url,
      {bool? isComingQuality, bool? isMediaNull = false}) async {
    try {
      isInitialized = true;
      isShowControls = false;
      showLockIcon = false;
      notifyListeners();

      _controller = VideoPlayerController.networkUrl(Uri.parse(url),   videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));

      // previewController = VideoPlayerController.networkUrl(Uri.parse(url),
      //     videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
      await _controller!.initialize();
      // await previewController!.initialize();
      // await previewController!.setVolume(0);

      isInitialized = false;
      isShowControls = true;
      showLockIcon = true;

      if (productData.continueWatch != null) {
        final seekPosition = parseFlexibleDuration(
          productData.continueWatch ?? '0:00:00',
        );
        await _controller?.seekTo(seekPosition);
      }

      if (isComingQuality == true && lastPosition != null) {
        await _controller?.seekTo(lastPosition!);
      }
      _controller?.addListener(() {
        _onControllerUpdateListener(isMediaNull ?? false);
      });
      await _controller?.play();

      notifyListeners();
    } catch (e) {
      print("Error initPlayer: $e");
    } finally {
      isInitialized = false;
      notifyListeners();
    }
  }

  Future<void> initAdsPlayer(
    String url,
  ) async {
    try {
      isPlayPauseAds = false;
      isAddPlaying = false;
      isInitialized = true;
      notifyListeners();
      _adsController = VideoPlayerController.networkUrl(Uri.parse(url));

      await _adsController!.initialize().then((v) {
        isPlayPauseAds = true;
        isAddPlaying = true;
        _adsController?.play();
        _controller?.pause();
      });
      _adsController?.addListener(() {
        _onAdsControllerUpdateListener();
      });
      notifyListeners();
    } catch (e) {
      print("Error initPlayer: $e");
    } finally {
      isInitialized = false;
      notifyListeners();
    }
  }

  void _onControllerUpdateListener(bool isMediaNull) {
    if (_controller != null) {
      isPlayVideo = _controller!.value.isPlaying;
      isInitialized = _controller!.value.isBuffering;

      // log('IsPlayVideo11${isPlayVideo}');

      ///
      /// Showing Ads
      ///
      if (adsList.isNotEmpty && productData.subscription == false) {
        int index = adsList.indexWhere((v) {
          Duration adTime = convertStringToDuration(v.timeStr ?? '');
          Duration videoTime = _controller?.value.position ?? Duration.zero;
          return (adTime - videoTime).inSeconds.abs() == 0;
        });
        if (index > previousAdIndex) {
          isStartAdd = true;
          previousAdIndex = index;
        }
        if (index >= 0) {
          if (isStartAdd == true) {
            double adMinute =
                double.tryParse(adsList[index].minute.toString()) ?? 0.0;
            if (!playedAdsIndexes.contains(
              adMinute,
            )) {
              _controller?.pause();
              initAdsPlayer(adsList[index].adUrl ?? '');
              isStartAdd = false;
              double playedValue =
                  double.tryParse(adsList[index].minute.toString()) ?? 0.0;
              onAdPlayed(playedValue);
            }
          }
        }
      }

      ///
      /// Showing Paid Video 3 Minutes
      ///
      if (!_controller!.value.isBuffering) {
        if (!is3MinutePopupShown &&
            _controller!.value.position.inSeconds >= 180 &&
            isSubscriptionActive(
                    purchasedAt: _userService?.user.purchased_at,
                    expirationAt: _userService?.user.expirationAt) ==
                false &&
            (productData.subscription == true || isMediaNull == true)) {
          is3MinutePopupShown = true;
          show3MinutesSubscriptionDialog(buildContext, () {
            isPlayVideo = false;
            showControls(true);

            if (_controller!.value.isPlaying) {
              _controller?.pause();
              _controller?.dispose();
            }

            if (_adsController != null) {
              if (_adsController!.value.isPlaying) {
                _adsController?.pause();
                _adsController?.dispose();
              }
            }
            is3MinutePopupShown = false;

            SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
            SystemChrome.setPreferredOrientations([
              DeviceOrientation.portraitDown,
              DeviceOrientation.portraitUp,
            ]);
            Navigator.of(buildContext).pushNamedAndRemoveUntil(
              arguments: {'isComingVideo': true},
              AppRoutes.subscriptions,
              ModalRoute.withName(
                  AppRoutes.bottomBarScreen), // keep home, remove others
            );
          }, () {
            isPlayVideo = false;
            showControls(true);
            is3MinutePopupShown = false;
            Navigator.pop(buildContext);
          });
          _controller?.pause();
        }
      }

      if (_controller!.value.position.inSeconds >
          Duration(seconds: 1).inSeconds) {
        watchTime = _controller!.value.position.inMinutes;
      }
    }
    notifyListeners();
  }

  void _onAdsControllerUpdateListener() {
    if (_adsController != null) {
      isInitialized = _adsController!.value.isBuffering;
      if (_adsController!.value.isCompleted) {
        _adsController?.pause();
        isAddPlaying = false;
        _controller?.play();
      }
      notifyListeners();
    }
  }

  void onChangeSetVolume(double value) async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final newVolume = value / 10;

    // _controller!.setVolume(newVolume);

    videoVolume = value;
    animatedVideoVolume = newVolume;
    await setDeviceVolume(newVolume);
    showSlider('volume');
    notifyListeners();
  }

  void onChangeBrightness(double value) async {
    systemBrightness = value;

    final brightness = value / 10;

    if (value > previousValue) {
      rotationTurns += 0.10;
    } else {
      rotationTurns -= 0.10;
    }

    previousValue = value;

    await ScreenBrightness.instance.setSystemScreenBrightness(brightness);
    showSlider('brightness');
    notifyListeners();
  }

  void togglePlayPause() {
    if (_controller != null) {
      log('productData.subscription===> ${productData.subscription}');
      log('Subscription===> ${isSubscriptionActive(purchasedAt: _userService?.user.purchased_at, expirationAt: _userService?.user.expirationAt)}');
      if (_controller!.value.isPlaying) {
        _controller?.pause();
        isPlayVideo = false;
        saveVideoDuration();
        showControls(true);
      } else {
        if (_controller!.value.position >= _controller!.value.duration) {
          _controller?.seekTo(Duration.zero);
          isPlayVideo = true;
        }
        _controller?.play();
        isPlayVideo = true;
        showControls(false);
        log('Duration====> ${_controller?.value.position}');
      }

      notifyListeners();
    }
  }

  void onTapPlayPauseAds() {
    if (_adsController != null) {
      if (_adsController!.value.isPlaying) {
        _adsController?.pause();
        isPlayPauseAds = false;
        // saveVideoDuration();
        showControls(true);
      } else {
        if (_adsController!.value.position >= _adsController!.value.duration) {
          _adsController?.seekTo(Duration.zero);
          isPlayPauseAds = true;
        }
        _adsController?.play();
        isPlayPauseAds = true;
        showControls(false);
        log('Duration====> ${_adsController?.value.position}');
      }
      notifyListeners();
    }
  }

  void showControls(bool show, {bool isComingHomeGesture = false}) {
    log('showLockIcon${showLockIcon}');
    log('isScreenLocked${isScreenLocked}');
    log('isShowEpisodes${isShowEpisodes}');
    if (isScreenLocked == false) {
      // Cancel any running hide timers
      _hideTimer?.cancel();

      // CASE 1: User tapped the screen

      if (isComingHomeGesture) {
        // If controls are visible → HIDE
        if (isShowControls) {
          isShowControls = false;
          showLockIcon = false;
          isShowEpisodes = false;
          notifyListeners();
          return;
        }
        // If controls are hidden → SHOW
        isShowControls = true;
        showLockIcon = true;
        isShowEpisodes = false;

        // If video is playing → auto hide after 5 sec
        if (isPlayVideo) {
          _hideTimer = Timer(const Duration(seconds: 5), () {
            isShowControls = false;
            showLockIcon = false;
            isShowEpisodes = false;
            notifyListeners();
          });
        }

        notifyListeners();
        return;
      }

      // CASE 2: Normal show/hide calls

      if (show) {
        isShowControls = true;

        // auto hide only if playing\
        if (isPlayVideo) {
          _hideTimer = Timer(const Duration(seconds: 5), () {
            isShowControls = false;
            showLockIcon = false;
            isShowEpisodes = false;
            notifyListeners();
          });
        }
      } else {
        // hide controls with 5 sec timer
        _hideTimer = Timer(const Duration(seconds: 5), () {
          isShowControls = false;
          showLockIcon = false;
          isShowEpisodes = false;
          notifyListeners();
        });
      }
    } else {
      showLockIcon = true;
      isShowControls = false;
      isShowEpisodes = false;
    }
    log('isShowEpisodes2${isShowEpisodes}');
    notifyListeners();
  }

  void setSeason() {
    if (productData.seasons != null && productData.seasons!.isNotEmpty) {
      seasonList = productData.seasons!;
    } else {
      seasonList = [];
    }

    notifyListeners();
  }

  void enterPipMode() async {
    log('Enter in PIP Modea');

    final options = PipOptions(
      autoEnterEnabled: true,
      aspectRatioX: 16,
      aspectRatioY: 9,
    );

    await pip.setup(options);

    await pip.start(); // enters PiP
    isPipMode = true;

    startPipObserver();

    notifyListeners();
  }

  void onVerticalDragStart(DragStartDetails details, BuildContext context) {
    final size = MediaQuery.of(context).size;

    _dragStartY = details.localPosition.dy;
    _startBrightness = systemBrightness;
    _startVolume = videoVolume;

    final dx = details.localPosition.dx;

    final bool isLeftSide = dx < size.width * 0.25;
    final bool isRightSide = dx > size.width * 0.75;

    if (isLeftSide) {
      showSlider('brightness');
    } else if (isRightSide) {
      showSlider('volume');
    }
  }

  void onVerticalDragUpdate(DragUpdateDetails details, BuildContext context) {
    final size = MediaQuery.of(context).size;

    final dy = details.localPosition.dy;
    final deltaY = _dragStartY - dy; // swipe up → positive

    // Sensitivity (higher = slower change)
    const double sensitivity = 0.05;

    final dx = details.localPosition.dx;

    final bool isLeftSide = dx < size.width * 0.25;
    final bool isRightSide = dx > size.width * 0.75;

    if (isLeftSide) {
      double newBrightness =
          (_startBrightness + deltaY * sensitivity).clamp(0.0, 10.0);
      onChangeBrightness(newBrightness);
    } else if (isRightSide) {
      double newVolume = (_startVolume + deltaY * sensitivity).clamp(0.0, 10.0);

      onChangeSetVolume(newVolume);
      log('Ne volume===>  ${newVolume}');
    }
  }

  void onVerticalDragEnd(DragEndDetails details) {
    _dragStartY = 0;
  }

  void startPipObserver() async {
    await pip.registerStateChangedObserver(PipStateChangedObserver(
      onPipStateChanged: (state, error) {
        switch (state) {
          case PipState.pipStateStarted:
            print('PiP started successfully');
            break;
          case PipState.pipStateStopped:
            print('PiP stopped');
            isPipMode = false;
            notifyListeners();
            break;
          case PipState.pipStateFailed:
            print('PiP failed: $error');
            break;
        }
      },
    ));
  }

  Future<void> setDeviceVolume(double value) async {
    await FlutterVolumeController.updateShowSystemUI(false);
    await FlutterVolumeController.setVolume(
      value,
    );
    notifyListeners();
  }

  void onChangeStart(double) {
    // if(!isStartAdd) {
    //   if (onSeekBarStartChange == 0) {
    onSeekBarStartChange = double;
    log('onSeekBarStartChange==> ${onSeekBarStartChange}');
    // }
    // }
    notifyListeners();
  }

  void onChangeEnd(double) {
    // if(!isStartAdd) {
    watchTime = (onSeekBarStartChange - double).toInt();
    log('WatchTime==> ${watchTime}');
    // }
    notifyListeners();
  }

  void calculateWatchTime() {
    if (productData.continueWatch != null) {
      log('HHHH  =>${convertStringToDuration(productData.continueWatch ?? '0:00:00').inMinutes}');
      log('watchTime  =>${watchTime}');
      if (watchTime >
          convertStringToDuration(productData.continueWatch ?? '0:00:00')
              .inMinutes) {
        watchTime = watchTime -
            convertStringToDuration(productData.continueWatch ?? '0:00:00')
                .inMinutes;
      } else if (watchTime <
          convertStringToDuration(productData.continueWatch ?? '0:00:00')
              .inMinutes) {
        watchTime =
            convertStringToDuration(productData.continueWatch ?? '0:00:00')
                    .inMinutes -
                watchTime;
      } else {
        ///
        /// When watch time and continue watch is at same time
        ///
        watchTime = watchTime -
            convertStringToDuration(productData.continueWatch ?? '0:00:00')
                .inMinutes;
      }
    }
  }

  void disposeAll() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitDown,
        DeviceOrientation.portraitUp,
      ]);
      _controller?.pause();
      _controller?.dispose();

      _adsController?.pause();
      _adsController?.dispose();

      // previewController?.dispose();

      _hideTimer?.cancel();
      _forwardTimer?.cancel();
      calculateWatchTime();
      saveVideoDuration(watchTime: watchTime);
      volumeSubscription?.cancel();
      WakelockPlus.disable();
      FlutterVolumeController.removeListener();
      WidgetsBinding.instance.removeObserver(this);
    });
  }

  updateProvider() {
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
    disposeAll();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || isPipMode) return;

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        if (_controller!.value.isPlaying) {
          _wasPlayingBeforePause = true;
          _controller?.pause();
        }
        break;

      case AppLifecycleState.resumed:
        // ❌ NEVER autoplay
        if (_wasPlayingBeforePause) {
          _controller?.play();
          _wasPlayingBeforePause = false;
        }
        break;

      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.hidden:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}
