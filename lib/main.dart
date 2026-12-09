import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'home.dart';
import 'store.dart';

const accent = Color(0xFF9D6BFF);
const accent2 = Color(0xFFFF6B9D);
const background = Color(0xFF0B0A12);
const surface = Color(0xFF1A1826);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.sn_music.audio',
    androidNotificationChannelName: 'Music',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/ic_stat_music',
  );
  await store.loadSettings();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: background,
  ));
  runApp(MaterialApp(
    title: 'SN Music',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
      ).copyWith(primary: accent, surface: background),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
          backgroundColor: background, surfaceTintColor: Colors.transparent),
    ),
    home: const HomePage(),
  ));
}
