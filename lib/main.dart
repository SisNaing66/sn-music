import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'home.dart';
import 'snow.dart';
import 'store.dart';

const accent = Color(0xFF4DA3FF);
const accent2 = Color(0xFFFF6B9D);
const background = Color(0xFF08121F);
const surface = Color(0xFF14243A);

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
      ).copyWith(primary: accent, onPrimary: Colors.white, surface: background),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
          backgroundColor: background, surfaceTintColor: Colors.transparent),
    ),
    builder: (context, child) => Stack(children: [
      child!,
      const Positioned.fill(child: SnowFall()),
    ]),
    home: const HomePage(),
  ));
}
