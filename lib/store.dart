import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'songs.dart';

final player = AudioPlayer();
final store = Store();

class Store extends ChangeNotifier {
  late SharedPreferences _prefs;

  List<Song> local = [];
  List<Song> trending = [];
  List<Song> free = [];
  Set<String> favorites = {};

  /// Online favorites are saved whole, because online lists change.
  final Map<String, Song> _savedOnline = {};

  String language = 'my';
  bool loading = true;
  bool trendingLoading = true;
  bool freeLoading = true;
  String? localError;
  bool trendingFailed = false;
  bool freeFailed = false;

  List<Song> get liked => [
        ...local.where((s) => favorites.contains(s.id)),
        ..._savedOnline.values,
      ];

  /// The app logo as a file, for the notification of songs without artwork.
  Uri? _logo;

  Future<void> _saveLogo() async {
    try {
      final data = await rootBundle.load('assets/logo.png');
      final file = File('${Directory.systemTemp.path}/logo.png');
      await file.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
      _logo = file.uri;
    } catch (e) {
      debugPrint('logo: $e');
    }
  }

  Future<void> loadSettings() async {
    await _saveLogo();
    _prefs = await SharedPreferences.getInstance();
    favorites = (_prefs.getStringList('favorites') ?? []).toSet();
    language = _prefs.getString('language') ?? 'my';
    for (final raw in _prefs.getStringList('savedOnline') ?? <String>[]) {
      final song = Song.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      _savedOnline[song.id] = song;
    }
  }

  Future<void> _saveFavorites() async {
    await _prefs.setStringList('favorites', favorites.toList());
    await _prefs.setStringList('savedOnline',
        [for (final s in _savedOnline.values) jsonEncode(s.toJson())]);
  }

  /// Asks for permissions one after the other, then loads songs.
  Future<void> start() async {
    await loadLocal();
    try {
      await Permission.notification.request();
    } catch (e) {
      debugPrint('notification permission: $e');
    }
    await Future.wait([loadTrending(), loadFree()]);
  }

  Future<void> loadLocal() async {
    try {
      local = await loadLocalSongs();
      localError = null;
    } catch (e) {
      localError = '$e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadTrending() async {
    trendingLoading = true;
    trendingFailed = false;
    notifyListeners();
    try {
      trending = await loadAudius();
    } catch (e) {
      debugPrint('audius: $e');
      trendingFailed = true;
    }
    trendingLoading = false;
    notifyListeners();
  }

  /// Popular tracks that their artists allow people to download.
  Future<void> loadFree() async {
    freeLoading = true;
    freeFailed = false;
    notifyListeners();
    try {
      final lists = await Future.wait(
          [for (final t in ['week', 'month', 'allTime']) loadAudius('', t)]);
      final seen = <String>{};
      free = [
        for (final s in lists.expand((l) => l))
          if (s.downloadable && seen.add(s.id)) s,
      ];
    } catch (e) {
      debugPrint('audius: $e');
      freeFailed = true;
    }
    freeLoading = false;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    language = code;
    notifyListeners();
    await _prefs.setString('language', code);
  }

  Future<void> toggleFavorite(Song song) async {
    if (favorites.remove(song.id)) {
      _savedOnline.remove(song.id);
    } else {
      favorites.add(song.id);
      if (song.assetId == null) _savedOnline[song.id] = song;
    }
    notifyListeners();
    await _saveFavorites();
  }

  /// Finds a song by the id the player reports.
  Song? find(String id) {
    for (final list in [local, trending, free, _savedOnline.values, _queue]) {
      for (final s in list) {
        if (s.id == id) return s;
      }
    }
    return null;
  }

  List<Song> _queue = [];

  /// Deletes files from the phone. Android shows its own confirm dialog
  /// on newer versions. Returns how many were really deleted.
  Future<int> delete(List<Song> songs) async {
    final ids = [for (final s in songs) if (s.assetId != null) s.assetId!];
    if (ids.isEmpty) return 0;
    final deleted = (await PhotoManager.editor.deleteWithIds(ids)).toSet();
    final gone = {for (final id in deleted) 'local-$id'};

    for (var i = player.sequence.length - 1; i >= 0; i--) {
      final item = player.sequence[i].tag as MediaItem;
      if (!gone.contains(item.id)) continue;
      if (player.sequence.length == 1) {
        await player.stop();
        await player.clearAudioSources();
      } else {
        await player.removeAudioSourceAt(i);
      }
    }

    local = local.where((s) => !gone.contains(s.id)).toList();
    favorites.removeAll(gone);
    notifyListeners();
    await _saveFavorites();
    return gone.length;
  }

  Future<void> play(List<Song> songs, int index, {bool shuffle = false}) async {
    if (songs.isEmpty) return;
    _queue = List.of(songs);
    try {
      await player.setAudioSources(
        [
          for (final s in songs)
            AudioSource.uri(s.uri,
                tag: MediaItem(
                    id: s.id,
                    title: s.title,
                    artist: s.artist.isEmpty ? 'SN Music' : s.artist,
                    artUri: s.art ?? _logo)),
        ],
        initialIndex: index,
      );
      await player.setShuffleModeEnabled(shuffle);
      if (shuffle) await player.shuffle();
      await player.play();
    } catch (e) {
      debugPrint('play: $e');
    }
  }
}
