import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:photo_manager/photo_manager.dart';

/// Change this to your own server. It must be https.
const catalogUrl = 'https://example.com/music/songs.json';

class Song {
  Song(this.id, this.title, this.artist, this.uri, {this.assetId, this.added});
  final String id, title, artist;
  final Uri uri;

  /// Set only for songs stored on this phone; those can be deleted.
  final String? assetId;
  final DateTime? added;
}

String cleanTitle(String name) => name.replaceAll(
    RegExp(r'\.(mp3|m4a|aac|wav|flac|ogg|opus|amr)$', caseSensitive: false), '');

Future<List<Song>> loadLocalSongs() async {
  final permission = await PhotoManager.requestPermissionExtend(
    requestOption: const PermissionRequestOption(
      androidPermission:
          AndroidPermission(type: RequestType.audio, mediaLocation: false),
    ),
  );
  if (!permission.hasAccess) {
    throw 'သီချင်းဖတ်ခွင့် မရသေးပါ';
  }
  await PhotoManager.clearFileCache();
  final albums = await PhotoManager.getAssetPathList(
      type: RequestType.audio, onlyAll: true);
  if (albums.isEmpty) return [];
  final count = await albums.first.assetCountAsync;
  if (count == 0) return [];
  final assets = await albums.first.getAssetListRange(start: 0, end: count);
  final songs = <Song>[];
  for (final a in assets) {
    final url = await a.getMediaUrl();
    if (url == null) continue;
    final title = cleanTitle(await a.titleAsync);
    songs.add(Song('local-${a.id}', title, 'ဖုန်းထဲက သီချင်း', Uri.parse(url),
        assetId: a.id, added: a.createDateTime));
  }
  songs.sort((a, b) => b.added!.compareTo(a.added!));
  return songs;
}

Future<List<Song>> loadOnlineSongs() async {
  if (catalogUrl.contains('example.com')) return [];
  final base = Uri.parse(catalogUrl);
  final res = await http.get(base).timeout(const Duration(seconds: 15));
  if (res.statusCode != 200) throw 'Server error ${res.statusCode}';
  final list = jsonDecode(utf8.decode(res.bodyBytes)) as List;
  return [
    for (final m in list)
      Song('online-${m['file']}', m['title'] as String,
          m['artist'] as String? ?? '', base.resolve(m['file'] as String)),
  ];
}
