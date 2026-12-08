import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'songs.dart';

final player = AudioPlayer();
final store = Store();

class Store extends ChangeNotifier {
  List<Song> local = [];
  List<Song> online = [];
  Set<String> favorites = {};
  bool loading = true;
  String? localError;
  String? onlineError;

  List<Song> get all => [...local, ...online];
  List<Song> get liked => all.where((s) => favorites.contains(s.id)).toList();

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    favorites = (prefs.getStringList('favorites') ?? []).toSet();
  }

  /// Asks for permissions one after the other, then loads songs.
  Future<void> start() async {
    await loadLocal();
    try {
      await Permission.notification.request();
    } catch (e) {
      debugPrint('notification permission: $e');
    }
    await loadOnline();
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

  Future<void> loadOnline() async {
    try {
      online = await loadOnlineSongs();
      onlineError = null;
    } catch (e) {
      onlineError = '$e';
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadLocal();
    await loadOnline();
  }

  Future<void> toggleFavorite(String id) async {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites.toList());
  }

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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites.toList());
    notifyListeners();
    return gone.length;
  }

  Future<void> play(List<Song> songs, int index, {bool shuffle = false}) async {
    if (songs.isEmpty) return;
    await player.setAudioSources(
      [
        for (final s in songs)
          AudioSource.uri(s.uri,
              tag: MediaItem(id: s.id, title: s.title, artist: s.artist)),
      ],
      initialIndex: index,
    );
    await player.setShuffleModeEnabled(shuffle);
    if (shuffle) await player.shuffle();
    await player.play();
  }
}
