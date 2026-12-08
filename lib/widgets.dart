import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'main.dart';
import 'songs.dart';
import 'store.dart';

Color coverColor(String id) =>
    HSLColor.fromAHSL(1, (id.hashCode % 360).toDouble(), 0.55, 0.45).toColor();

class Cover extends StatelessWidget {
  const Cover(this.id, {super.key, this.size = 52, this.radius = 6});
  final String id;
  final double size, radius;

  @override
  Widget build(BuildContext context) {
    final color = coverColor(id);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.6)!],
        ),
      ),
      child: Icon(Icons.music_note_rounded,
          size: size * 0.45, color: Colors.white70),
    );
  }
}

/// Rebuilds with the id of the song that is playing now.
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

Future<void> confirmDelete(BuildContext context, List<Song> songs) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: surface,
      title: const Text('ဖုန်းထဲကနေ ဖျက်မလား'),
      content: Text(songs.length == 1
          ? '"${songs.first.title}" ကို အပြီးဖျက်ပါမယ်။'
          : 'သီချင်း ${songs.length} ပုဒ်ကို အပြီးဖျက်ပါမယ်။'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('မဖျက်တော့ပါ')),
        TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ဖျက်မယ်',
                style: TextStyle(color: Colors.redAccent))),
      ],
    ),
  );
  if (ok != true) return;
  try {
    final count = await store.delete(songs);
    messenger.showSnackBar(SnackBar(
        content: Text(count == 0
            ? 'မဖျက်ရသေးပါ'
            : 'သီချင်း $count ပုဒ် ဖျက်ပြီးပါပြီ')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('ဖျက်မရပါ: $e')));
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
            leading: Cover(song.id),
            title: Text(song.title,
                maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(song.artist),
          ),
          const Divider(),
          ListTile(
            leading: Icon(liked ? Icons.favorite : Icons.favorite_border,
                color: liked ? accent : null),
            title: Text(liked ? 'အကြိုက်ထဲက ဖယ်မယ်' : 'အကြိုက်ထဲ ထည့်မယ်'),
            onTap: () {
              Navigator.pop(sheet);
              store.toggleFavorite(song.id);
            },
          ),
          if (song.assetId != null)
            ListTile(
              leading:
                  const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text('ဖုန်းထဲက ဖျက်မယ်'),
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
      builder: (item) => ListTile(
        leading: Cover(song.id),
        title: Text(song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: item?.id == song.id ? accent : null)),
        subtitle: Text(song.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60)),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.white60),
          onPressed: () => songMenu(context, song),
        ),
        onTap: () => store.play(songs, index),
        onLongPress: () => songMenu(context, song),
      ),
    );
  }
}
