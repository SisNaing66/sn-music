import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'l10n.dart';
import 'main.dart';
import 'songs.dart';
import 'store.dart';

/// Public folder, so downloads stay on the phone even if the app is removed.
const musicFolder = '/storage/emulated/0/Music/SN Music';
const _types = ['mp3', 'm4a', 'wav', 'flac', 'ogg', 'aac'];

final downloader = Downloader();

class Downloader extends ChangeNotifier {
  /// Song id to progress from 0 to 1, for downloads that are running.
  final progress = <String, double>{};

  String _name(Song song) {
    var name = '${song.title} - ${song.artist}'
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    // Burmese letters take 3 bytes each and file names are limited.
    if (name.runes.length > 60) {
      name = String.fromCharCodes(name.runes.take(60));
    }
    return name.startsWith('.') ? 'song $name' : name;
  }

  bool has(Song song) => _types
      .any((t) => File('$musicFolder/${_name(song)}.$t').existsSync());

  String _extension(http.StreamedResponse res) {
    final named = RegExp(r'\.([A-Za-z0-9]{2,4})"?\s*(;|$)')
        .firstMatch(res.headers['content-disposition'] ?? '')
        ?.group(1)
        ?.toLowerCase();
    if (_types.contains(named)) return named!;
    final type = res.headers['content-type'] ?? '';
    if (type.contains('wav')) return 'wav';
    if (type.contains('flac')) return 'flac';
    if (type.contains('mp4')) return 'm4a';
    if (type.contains('ogg')) return 'ogg';
    return 'mp3';
  }

  /// Only works for tracks whose artist has switched downloads on.
  Future<bool> download(Song song) async {
    if (!song.downloadable || progress.containsKey(song.id)) return false;
    progress[song.id] = 0;
    notifyListeners();
    final client = http.Client();
    final temp = File(
        '${Directory.systemTemp.path}/download-${song.id.hashCode}.part');
    try {
      final trackId = song.id.replaceFirst('audius-', '');
      final res = await client
          .send(http.Request(
              'GET',
              Uri.https('api.audius.co', '/v1/tracks/$trackId/download',
                  {'app_name': 'SNMusic'})))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw 'HTTP ${res.statusCode}';
      final extension = _extension(res);
      final total = res.contentLength ?? 0;
      var received = 0;
      final sink = temp.openWrite();
      try {
        await for (final chunk
            in res.stream.timeout(const Duration(seconds: 30))) {
          sink.add(chunk);
          received += chunk.length;
          if (total > 0 && received / total - progress[song.id]! >= 0.05) {
            progress[song.id] = received / total;
            notifyListeners();
          }
        }
      } finally {
        await sink.close();
      }
      if (total > 0 && received < total) throw 'incomplete';
      await Directory(musicFolder).create(recursive: true);
      await temp.copy('$musicFolder/${_name(song)}.$extension');
      return true;
    } catch (e) {
      debugPrint('download: $e');
      return false;
    } finally {
      client.close();
      if (temp.existsSync()) temp.deleteSync();
      progress.remove(song.id);
      notifyListeners();
    }
  }
}

Future<void> startDownload(BuildContext context, Song song) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await downloader.download(song);
  messenger.showSnackBar(
      SnackBar(content: Text(tr(ok ? 'downloadDone' : 'downloadFail'))));
  if (!ok) return;
  // Give Android a moment to index the new file.
  await Future<void>.delayed(const Duration(seconds: 2));
  await store.loadLocal();
}

/// Empty for songs that may not be downloaded.
class DownloadButton extends StatelessWidget {
  const DownloadButton(this.song, {super.key});
  final Song song;

  @override
  Widget build(BuildContext context) {
    if (!song.downloadable) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Listenable.merge([downloader, store]),
      builder: (_, __) {
        final value = downloader.progress[song.id];
        if (value != null) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, value: value == 0 ? null : value),
            ),
          );
        }
        if (downloader.has(song)) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(Icons.download_done_rounded, color: accent),
          );
        }
        return IconButton(
          tooltip: tr('download'),
          icon: const Icon(Icons.download_rounded),
          // The list's context outlives this button.
          onPressed: () => startDownload(
              Navigator.of(context, rootNavigator: true).context, song),
        );
      },
    );
  }
}
