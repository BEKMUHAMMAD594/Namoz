import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:namoz/providers/light_dark_mode.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yandex_mobileads/mobile_ads.dart';
import 'dart:io';
class SurahPage extends ConsumerStatefulWidget {
  final String title;
  final String surah;
  final String audioPath;
  const SurahPage({
    super.key,
    required this.title,
    required this.surah,
    required this.audioPath,
  });

  @override
  ConsumerState<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends ConsumerState<SurahPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  double _fontSize = 16;
  late BannerAd _bannerAd;
  bool _isBannerLoaded = false;
  @override
  void initState() {
    super.initState();
    _loadFontSize();
    MobileAds.initialize();
    _loadAd();
    _adLoader = _createInterstitialAdLoader();
    _loadInterstitialAd();
  }

  late final Future<InterstitialAdLoader> _adLoader;
  InterstitialAd? _ad;
  Future<void> _saveFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', _fontSize);
  }

  Future<void> _loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _fontSize = prefs.getDouble('font_size') ?? 16; // 16 default
    });
  }

  Future<void> saveAdShownTime() async {
    final prefs = await SharedPreferences.getInstance();
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt('last_ad_time', currentTime);
  }

  Future<bool> shouldShowAd() async {
    final prefs = await SharedPreferences.getInstance();
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    final lastAdTime = prefs.getInt('last_ad_time') ?? 0;

    print("currentTime: $currentTime");
    print("lastAdTime: $lastAdTime");
    print("Diff: ${currentTime - lastAdTime}");

    return (currentTime - lastAdTime) >= 1000 * 60 * 5;
  }

  Future<InterstitialAdLoader> _createInterstitialAdLoader() {
    return InterstitialAdLoader.create(
      onAdLoaded: (InterstitialAd interstitialAd) {
        _ad = interstitialAd;
      },
      onAdFailedToLoad: (error) {},
    );
  }

  BannerAdSize getAdSize() {
    final screenWidth = 400;
    return BannerAdSize.sticky(width: screenWidth);
  }

  _createBanner() {
    return BannerAd(
      adUnitId: Platform.isIOS ? "R-M-18066874-4" : "R-M-18005610-2",
      adSize: getAdSize(),
      adRequest: AdRequest(),
      onAdLoaded: () {
        print("Yandex load");
        if (!mounted) {
          _bannerAd.destroy();
          return;
        }
      },
      onAdFailedToLoad: (error) {
        print("Yandex Failed");
      },
      onAdClicked: () {
        print("Yandex clicked");
      },
      onLeftApplication: () {
        print("Yandex Application");
      },
      onReturnedToApplication: () {
        print("Yandex returnApplication");
      },
      onImpression: (impressionData) {
        print("Yandex Impression");
      },
    );
  }

  _loadAd() async {
    _bannerAd = _createBanner();
    setState(() {
      _isBannerLoaded = true;
    });
    //  _bannerAd.loadAd(adRequest: AdRequest());
  }

  Future<void> _loadInterstitialAd() async {
    final adLoader = await _adLoader;
    await adLoader.loadAd(
      adRequestConfiguration: AdRequestConfiguration(
        adUnitId: Platform.isIOS? "R-M-18066874-2": "R-M-18005610-3",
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

  // void _playAudio() async {
  //   await _audioPlayer.play(AssetSource(widget.audioPath));
  // }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _bannerAd.destroy();
    super.dispose();
  }

  void _zoomIn() {
    setState(() {
      if (_fontSize < 42) _fontSize += 2;
    });
    _saveFontSize();
  }

  void _zoomOut() {
    setState(() {
      if (_fontSize > 14) _fontSize -= 2;
    });
    _saveFontSize();
  }

  bool isPlaying = false;

  void toggleAudio() async {
    if (isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(AssetSource(widget.audioPath));
    }

    setState(() {
      isPlaying = !isPlaying;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeProvider);
    final brightness = MediaQuery.of(context).platformBrightness;

    if (brightness == Brightness.dark) {
      print("🎯 Систем ҳоло дар Dark Mode аст");
    } else {
      print("🎯 Систем ҳоло дар Light Mode аст");
    }

    return Scaffold(
      backgroundColor: isDarkMode == AppTheme.dark
          ? Colors.black
          : Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent.shade700,
        elevation: 2,
        centerTitle: true,
        leading: GestureDetector(
          onTap: () async {
            if (await shouldShowAd()) {
              await _showAd();
            }
            Navigator.pop(context);
          },
          child: Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          "Ҳазрати Ёсину Таборак",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _zoomOut,
            icon: Icon(Icons.zoom_out, color: Colors.white),
          ),
          IconButton(
            onPressed: _zoomIn,
            icon: Icon(Icons.zoom_in, color: Colors.white),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'copy') {
                Clipboard.setData(ClipboardData(text: widget.surah));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Нусхабардорӣ шуд!")));
              } 
              // else if (value == 'share') {
              //   Share.share("https://play.google.com/store/apps/details?id=tj.bek.h_yosin&hl=ru");
              // }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'copy', child: Text("Копия кардан")),
              PopupMenuItem(value: 'share', child: Text("Пайравӣ кардан")),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              bottom: 60,
            ), // то реклама матнро напӯшонад
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: isDarkMode == AppTheme.dark
                      ? Colors.black38
                      : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.indigoAccent.shade700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Divider(thickness: 1.5, color: Colors.blueAccent.shade100),
                    const SizedBox(height: 10),
                    Text(
                      'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                      style: TextStyle(
                        fontSize: 26,
                        color: Colors.blueAccent.shade400,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Amiri',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.surah,
                      style: TextStyle(
                        fontSize: _fontSize,
                        height: 1.8,
                        //color: isDarkMode ? Colors.white : Colors.black87,
                        color: isDarkMode == AppTheme.dark
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),

          // ✅ Реклама дар поёни экран
          if (_isBannerLoaded)
            Align(
              alignment: Alignment.bottomCenter,
              child: AdWidget(bannerAd: _bannerAd),
            ),
        ],
      ),
    );
  }
}