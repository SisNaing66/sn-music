import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.sn_music.audio',
    androidNotificationChannelName: 'Music',
    androidNotificationOngoing: true,
  );
  runApp(MaterialApp(
    title: 'SN Music',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: Colors.deepPurple,
      brightness: Brightness.dark,
    ),
    home: const HomePage(),
  ));
}
