import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:photo_manager/photo_manager.dart';

class Song {
  Song(this.id, this.title, this.artist, this.uri,
      {this.art, this.assetId, this.added, this.live = false});
  final String id, title, artist;
  final Uri uri;
  final Uri? art;

  /// Set only for songs stored on this phone; those can be deleted.
  final String? assetId;
  final DateTime? added;

  /// A radio station.
  final bool live;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'uri': '$uri',
        'art': art?.toString(),
        'live': live,
      };

  static Song fromJson(Map<String, dynamic> m) => Song(m['id'] as String,
      m['title'] as String, m['artist'] as String, Uri.parse(m['uri'] as String),
      art: httpsUri(m['art']), live: m['live'] == true);
}

Uri? httpsUri(Object? value) {
  if (value is! String || !value.startsWith('https://')) return null;
  return Uri.tryParse(value);
}

String cleanTitle(String name) {
  final cleaned = name
      .replaceAll(
          RegExp(r'\.(mp3|m4a|aac|wav|flac|ogg|opus|amr)$',
              caseSensitive: false),
          '')
      .replaceAll(RegExp(r'[_#]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.isEmpty ? name : cleaned;
}

Future<List<Song>> loadLocalSongs() async {
  final permission = await PhotoManager.requestPermissionExtend(
    requestOption: const PermissionRequestOption(
      androidPermission:
          AndroidPermission(type: RequestType.audio, mediaLocation: false),
    ),
  );
  if (!permission.hasAccess) throw 'permission';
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
    songs.add(Song('local-${a.id}', cleanTitle(await a.titleAsync), '',
        Uri.parse(url),
        assetId: a.id, added: a.createDateTime));
  }
  songs.sort((a, b) => b.added!.compareTo(a.added!));
  return songs;
}

Future<dynamic> _getJson(Uri url) async {
  final res = await http.get(url,
      headers: {'User-Agent': 'SNMusic/0.3'}).timeout(
      const Duration(seconds: 15));
  if (res.statusCode != 200) throw 'HTTP ${res.statusCode}';
  return jsonDecode(utf8.decode(res.bodyBytes));
}

/// Trending tracks from Audius, or search results when [query] is given.
Future<List<Song>> loadAudius([String query = '']) async {
  final url = Uri.https(
      'api.audius.co', '/v1/tracks/${query.isEmpty ? 'trending' : 'search'}', {
    'app_name': 'SNMusic',
    if (query.isNotEmpty) 'query': query,
  });
  final data = (await _getJson(url))['data'] as List;
  return [
    for (final m in data)
      if (m['is_streamable'] != false)
        Song(
          'audius-${m['id']}',
          m['title'] as String? ?? '',
          (m['user']?['name'] as String?) ?? 'Audius',
          Uri.https('api.audius.co', '/v1/tracks/${m['id']}/stream',
              {'app_name': 'SNMusic'}),
          art: httpsUri(m['artwork']?['480x480']),
        ),
  ];
}

/// Popular radio stations whose bitrate fits the chosen quality.
Future<List<Song>> loadRadio(String quality) async {
  final range = switch (quality) {
    'low' => {'bitrateMin': '1', 'bitrateMax': '64'},
    'high' => {'bitrateMin': '160'},
    _ => {'bitrateMin': '65', 'bitrateMax': '159'},
  };
  Object error = 'radio';
  for (final host in ['de1', 'de2', 'fi1']) {
    try {
      final data = await _getJson(Uri.https(
          '$host.api.radio-browser.info', '/json/stations/search', {
        ...range,
        'order': 'clickcount',
        'reverse': 'true',
        'hidebroken': 'true',
        'is_https': 'true',
        'limit': '60',
      })) as List;
      return [
        for (final m in data)
          Song(
            'radio-${m['stationuuid']}',
            (m['name'] as String).trim(),
            '${m['country']} • ${m['bitrate']} kbps',
            Uri.parse(m['url_resolved'] as String),
            art: httpsUri(m['favicon']),
            live: true,
          ),
      ];
    } catch (e) {
      error = e;
    }
  }
  throw error;
}
