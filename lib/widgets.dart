import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'download.dart';
import 'l10n.dart';
import 'main.dart';
import 'songs.dart';
import 'store.dart';

Color coverColor(String id) =>
    HSLColor.fromAHSL(1, (id.hashCode % 360).toDouble(), 0.65, 0.55).toColor();

/// Artwork from the internet, or a generated cover when there is none.
class Cover extends StatelessWidget {
  const Cover(this.id, {super.key, this.art, this.size = 52, this.radius = 12});
  final String id;
  final Uri? art;
  final double size, radius;

  Widget _generated() {
    final hue = (id.hashCode % 360).toDouble();
    final first = HSLColor.fromAHSL(1, hue, 0.75, 0.62).toColor();
    final second = HSLColor.fromAHSL(1, (hue + 55) % 360, 0.65, 0.28).toColor();
    const icons = [
      Icons.music_note_rounded,
      Icons.graphic_eq_rounded,
      Icons.headphones_rounded,
      Icons.album_rounded,
    ];
    Widget ring(double scale) => Positioned(
          right: -size * scale / 3,
          bottom: -size * scale / 3,
          child: Container(
            width: size * scale,
            height: size * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12, width: size * 0.03),
            ),
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [first, second]),
      ),
      child: Stack(children: [
        ring(1.1),
        ring(0.75),
        ring(0.4),
        Center(
          child: Icon(icons[id.hashCode % icons.length],
              size: size * 0.42, color: Colors.white),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: size,
          height: size,
          child: art?.scheme != 'https'
              ? _generated()
              : Image.network('$art',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _generated()),
        ),
      );
}

/// Rebuilds with the song that is playing now.
class Playing extends StatelessWidget {
  const Playing({super.key, required this.builder});
  final Widget Function(MediaItem? item) builder;

  @override
  Widget build(BuildContext context) => StreamBuilder<SequenceState?>(
        stream: player.sequenceStateStream,
        builder: (context, snap) =>
            builder(snap.data?.currentSource?.tag as MediaItem?),
      );
}

String subtitle(Song song) => song.artist.isEmpty ? tr('phone') : song.artist;

class Message extends StatelessWidget {
  const Message(this.text, {super.key, this.icon, this.onRetry});
  final String text;
  final IconData? icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon ?? Icons.music_off_rounded,
                size: 56, color: Colors.white24),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60)),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: Text(tr('retry'))),
          ]),
        ),
      );
}

Future<void> confirmDelete(BuildContext context, List<Song> songs) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: surface,
      title: Text(tr('deleteAsk', songs.length),
          style: const TextStyle(fontSize: 17)),
      content: songs.length == 1 ? Text(songs.first.title) : null,
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('cancel'))),
        TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('delete'),
                style: const TextStyle(color: Colors.redAccent))),
      ],
    ),
  );
  if (ok != true) return;
  try {
    final count = await store.delete(songs);
    messenger.showSnackBar(SnackBar(
        content: Text(
            count == 0 ? tr('notDeleted') : tr('deleted', count))));
  } catch (e) {
    messenger.showSnackBar(
        SnackBar(content: Text('${tr('notDeleted')}: $e')));
  }
}

void songMenu(BuildContext context, Song song) {
  showModalBottomSheet(
    context: context,
    backgroundColor: surface,
    showDragHandle: true,
    builder: (sheet) {
      final liked = store.favorites.contains(song.id);
      return SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Cover(song.id, art: song.art),
            title: Text(song.title,
                maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(subtitle(song)),
          ),
          const Divider(),
          ListTile(
            leading: Icon(
                liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: liked ? accent2 : null),
            title: Text(tr(liked ? 'removeFav' : 'addFav')),
            onTap: () {
              Navigator.pop(sheet);
              store.toggleFavorite(song);
            },
          ),
          if (song.downloadable && !downloader.has(song))
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: Text(tr('download')),
              onTap: () {
                Navigator.pop(sheet);
                startDownload(context, song);
              },
            ),
          if (song.assetId != null)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: Colors.redAccent),
              title: Text(tr('delete')),
              onTap: () {
                Navigator.pop(sheet);
                confirmDelete(context, [song]);
              },
            ),
        ]),
      );
    },
  );
}

class SongTile extends StatelessWidget {
  const SongTile(this.songs, this.index, {super.key});
  final List<Song> songs;
  final int index;

  @override
  Widget build(BuildContext context) {
    final song = songs[index];
    return Playing(
      builder: (item) {
        final active = item?.id == song.id;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: ListTile(
            contentPadding: const EdgeInsets.only(left: 8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            tileColor: active ? accent.withValues(alpha: 0.14) : null,
            leading: Cover(song.id, art: song.art),
            title: Text(song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: active ? accent : null)),
            subtitle: Text(subtitle(song),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.white54)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              DownloadButton(song),
              IconButton(
                icon:
                    const Icon(Icons.more_vert_rounded, color: Colors.white54),
                onPressed: () => songMenu(context, song),
              ),
            ]),
            onTap: () => store.play(songs, index),
            onLongPress: () => songMenu(context, song),
          ),
        );
      },
    );
  }
}
