import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'home.dart';

class PlayButton extends StatelessWidget {
  const PlayButton({super.key, this.size = 32});
  final double size;
  @override
  Widget build(BuildContext context) => StreamBuilder<PlayerState>(
        stream: player.playerStateStream,
        builder: (context, snap) {
          final playing = snap.data?.playing ?? false;
          return IconButton(
            iconSize: size,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            onPressed: playing ? player.pause : player.play,
          );
        },
      );
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<SequenceState?>(
        stream: player.sequenceStateStream,
        builder: (context, snap) {
          final item = snap.data?.currentSource?.tag as MediaItem?;
          if (item == null) return const SizedBox.shrink();
          return ListTile(
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            title: Text(item.title,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(item.artist ?? ''),
            trailing: const PlayButton(),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PlayerPage())),
          );
        },
      );
}

class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});
  String time(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.album, size: 220),
          const SizedBox(height: 24),
          StreamBuilder<SequenceState?>(
            stream: player.sequenceStateStream,
            builder: (context, snap) {
              final item = snap.data?.currentSource?.tag as MediaItem?;
              return Text(item?.title ?? '',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge);
            },
          ),
          StreamBuilder<Duration>(
            stream: player.positionStream,
            builder: (context, snap) {
              final total = player.duration ?? Duration.zero;
              var pos = snap.data ?? Duration.zero;
              if (pos > total) pos = total;
              return Column(children: [
                Slider(
                  max: total.inMilliseconds.toDouble(),
                  value: pos.inMilliseconds.toDouble(),
                  onChanged: (v) =>
                      player.seek(Duration(milliseconds: v.round())),
                ),
                Text('${time(pos)} / ${time(total)}'),
              ]);
            },
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            StreamBuilder<bool>(
              stream: player.shuffleModeEnabledStream,
              builder: (context, snap) => IconButton(
                icon: Icon(Icons.shuffle,
                    color: snap.data == true ? color : null),
                onPressed: () =>
                    player.setShuffleModeEnabled(snap.data != true),
              ),
            ),
            IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: player.seekToPrevious),
            const PlayButton(size: 64),
            IconButton(
                icon: const Icon(Icons.skip_next), onPressed: player.seekToNext),
            StreamBuilder<LoopMode>(
              stream: player.loopModeStream,
              builder: (context, snap) {
                final on = snap.data == LoopMode.all;
                return IconButton(
                  icon: Icon(Icons.repeat, color: on ? color : null),
                  onPressed: () =>
                      player.setLoopMode(on ? LoopMode.off : LoopMode.all),
                );
              },
            ),
          ]),
        ]),
      ),
    );
  }
}
