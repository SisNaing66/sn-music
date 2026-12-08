import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'home.dart';
import 'store.dart';

const accent = Color(0xFF8B5CF6);
const background = Color(0xFF121212);
const surface = Color(0xFF242424);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.sn_music.audio',
    androidNotificationChannelName: 'Music',
    androidNotificationOngoing: true,
  );
  await store.loadFavorites();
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
