import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:namoz/providers/light_dark_mode.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yandex_mobileads/mobile_ads.dart';
import 'dart:io';
class SurahAudioPage extends ConsumerStatefulWidget {
  final String title;
  final String audioPath;
  final int indexofSurah;
  final int lengthOfList;
  final List allSurahTitles;
  final List allAudioPaths;
  const SurahAudioPage({super.key, 
    required this.title,
    required this.audioPath,
    required this.indexofSurah,
    required this.lengthOfList,
    required this.allSurahTitles,
    required this.allAudioPaths,
  });
  @override
  ConsumerState<SurahAudioPage> createState() => _SurahAudioPageState();
}

class _SurahAudioPageState extends ConsumerState<SurahAudioPage>
    with WidgetsBindingObserver {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool isPlaying = false;
  static var isAdShowing = false;
  late final Future<AppOpenAdLoader> _appOpenAdLoader;
  late final _adRequestConfiguration = AdRequestConfiguration(
    adUnitId: _adUnitId,
  );
  final _adUnitId = 'demo-appopenad-yandex';
  AppOpenAd? _appOpenAd;
  late int currentIndex;
  @override
  void initState() {
    super.initState();
    //WidgetsBinding.instance.addObserver(this);
    currentIndex = widget.indexofSurah;

    _audioPlayer.onDurationChanged.listen((d) {
      setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((p) {
      setState(() => _position = p);
    });

    _audioPlayer.onPlayerComplete.listen((event) async {
      if (currentIndex < widget.allAudioPaths.length - 1) {
        setState(() {
          currentIndex++;
        });
      } else {
        setState(() {
          currentIndex = 0; // боз ба аввал
        });
      }
      await _loadAudio();
    });
    _loadAudio();
    _adLoader = _createInterstitialAdLoader();
    _loadInterstitialAd();
  }
  InterstitialAd? _ad;
  
late final Future<InterstitialAdLoader> _adLoader;
  Future<InterstitialAdLoader> _createInterstitialAdLoader() {
  return InterstitialAdLoader.create(
    onAdLoaded: (InterstitialAd interstitialAd) {
      _ad = interstitialAd;
    },
    onAdFailedToLoad: (error) {},
  );
}
Future<void> _loadInterstitialAd() async {
  final adLoader = await _adLoader;
  await adLoader.loadAd(
    adRequestConfiguration: AdRequestConfiguration(
      adUnitId: Platform.isIOS ? "R-M-18066874-2" : "R-M-18005610-3",
    ),
  );
}

  _showAd() async {
    _ad?.setAdEventListener(
      eventListener: InterstitialAdEventListener(
        onAdShown: () {},
        onAdFailedToShow: (error) {
          print("fail");
          _ad?.destroy();
          _ad = null;
          _loadInterstitialAd();
        },
        onAdClicked: () {},
        onAdDismissed: () {
          _ad?.destroy();
          _ad = null;
          _loadInterstitialAd();
        },
        onAdImpression: (impressionData) {},
      ),
    );
    await _ad?.show();
    await _ad?.waitForDismiss();
    await saveAdShownTime();
  }

  Future<void> saveAdShownTime() async {
    final prefs = await SharedPreferences.getInstance();
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt('last_ad_time', currentTime);
  }

  void _setAdEventListener({required AppOpenAd appOpenAd}) {
    appOpenAd.setAdEventListener(
      eventListener: AppOpenAdEventListener(
        onAdShown: () {
          print("onAdShown");
          isAdShowing = false;
        },
        onAdFailedToShow: (error) {
          isAdShowing = false;
          _clearAppOpenAd();
          _loadAppOpenAd();
        },
        onAdDismissed: () {
          isAdShowing = false;
          _clearAppOpenAd();
          _loadAppOpenAd();
        },
        onAdClicked: () {},
        onAdImpression: (data) {},
      ),
    );
  }
  Future<bool> shouldShowAd() async {
    final prefs = await SharedPreferences.getInstance();
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    final lastAdTime = prefs.getInt('last_ad_time') ?? 0;

    print("currentTime: $currentTime");
    print("lastAdTime: $lastAdTime");
    print("Diff: ${currentTime - lastAdTime}");

    return (currentTime - lastAdTime) >= 1000 * 60 * 1;
  }
  void _clearAppOpenAd() {
    _appOpenAd?.destroy();
    _appOpenAd = null;
  }

  Future<void> _showAdIfAvailable() async {
    var appOpenAd = _appOpenAd;
    if (appOpenAd != null && !isAdShowing) {
      _setAdEventListener(appOpenAd: appOpenAd);
      isAdShowing = true;
      await appOpenAd.show();
      await appOpenAd.waitForDismiss();
      await saveAdShownTime();
    } else {
      _loadAppOpenAd();
    }
  }

  Future<void> _loadAppOpenAd() async {
    final adLoader = await _appOpenAdLoader;
    await adLoader.loadAd(adRequestConfiguration: _adRequestConfiguration);
  }

  Future<void> _loadAudio() async {
    try {
      await _audioPlayer.setSourceAsset(widget.allAudioPaths[currentIndex]);
      await _audioPlayer.resume();
      setState(() {
        isPlaying = true;
      });
    } catch (e) {
      print("Error loading audio: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      _showAdIfAvailable(); // вақте дубора медарояд
    } else if (state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('alreadyOpened', false); // reset flag
    }
  }

  @override
  void dispose() {
    _audioPlayer.stop();
    _audioPlayer.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  String formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final selectedTheme = ref.watch(themeProvider);
    final isDarkMode = selectedTheme == AppTheme.dark;
    final backgroundGradient = isDarkMode
        ? LinearGradient(
            colors: [Colors.black, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
        : LinearGradient(
            colors: [Colors.white, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? Colors.white : Colors.black,
            size: 28,
          ),
          onPressed: () async {
            if (await shouldShowAd()) {
              _showAd();
            }
            Navigator.pop(context);
          },
        ),
        title: Center(
          child: Text(
            widget.allSurahTitles[currentIndex],
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: Container(
        decoration: BoxDecoration(gradient: backgroundGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.maxHeight;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(height: 50),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: height * 0.15,
                        backgroundImage: AssetImage("assets/images/app_icon_namoz2.png"),
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          widget.allSurahTitles[currentIndex],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isDarkMode ? Colors.white : Colors.black,
                            fontSize: height * 0.024,
                          ),
                        ),
                        Text(
                          "${currentIndex + 1}/${widget.allAudioPaths.length}",
                          style: TextStyle(
                            color: isDarkMode ? Colors.black : Colors.white38,
                          ),
                        ),

                        // 🔺 Slider
                        Row(
                          children: [
                            Text(
                              formatTime(_position),
                              style: TextStyle(
                                color: isDarkMode ? Colors.white : Colors.black,
                                fontSize: 12,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                activeColor: isDarkMode
                                    ? Colors.white
                                    : Colors.black,
                                inactiveColor: isDarkMode
                                    ? Colors.white
                                    : Colors.black,
                                min: 0,
                                max: _duration.inSeconds.toDouble(),
                                value: _position.inSeconds.toDouble().clamp(
                                  0,
                                  _duration.inSeconds.toDouble(),
                                ),
                                onChanged: (value) {
                                  final pos = Duration(seconds: value.toInt());
                                  _audioPlayer.seek(pos);
                                },
                              ),
                            ),
                            Text(
                              formatTime(_duration),
                              style: TextStyle(
                                color: isDarkMode ? Colors.white : Colors.black,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.replay_10,
                                color: isDarkMode ? Colors.white : Colors.black,
                                size: height * 0.05,
                              ),
                              onPressed: () => _audioPlayer.seek(
                                _position - Duration(seconds: 10),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.skip_previous,
                                color: isDarkMode ? Colors.white : Colors.black,
                                size: height * 0.06,
                              ),
                              onPressed: () {
                                if (currentIndex > 0) {
                                  setState(() {
                                    currentIndex--;
                                  });
                                  _loadAudio();
                                }
                              },
                            ),

                            IconButton(
                              icon: Icon(
                                isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_fill_rounded,
                                size: height * 0.08,
                                color: isDarkMode ? Colors.white : Colors.black,
                              ),
                              onPressed: () async {
                                if (isPlaying) {
                                  await _audioPlayer.pause();
                                } else {
                                  await _audioPlayer.resume();
                                }
                                setState(() => isPlaying = !isPlaying);
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.skip_next,
                                color: isDarkMode ? Colors.white : Colors.black,
                                size: height * 0.06,
                              ),
                              onPressed: () {
                                if (currentIndex <
                                    widget.allAudioPaths.length - 1) {
                                  setState(() {
                                    currentIndex++;
                                  });
                                  _loadAudio();
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.forward_10,
                                color: isDarkMode ? Colors.white : Colors.black,
                                size: height * 0.05,
                              ),
                              onPressed: () => _audioPlayer.seek(
                                _position + Duration(seconds: 10),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
