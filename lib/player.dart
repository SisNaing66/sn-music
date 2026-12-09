import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'download.dart';
import 'main.dart';
import 'store.dart';
import 'widgets.dart';

class PlayButton extends StatelessWidget {
  const PlayButton({super.key, this.big = false});
  final bool big;

  @override
  Widget build(BuildContext context) => StreamBuilder<PlayerState>(
        stream: player.playerStateStream,
        builder: (context, snap) {
          final playing = snap.data?.playing ?? false;
          final icon =
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded;
          void toggle() => playing ? player.pause() : player.play();
          if (!big) {
            return IconButton(
                iconSize: 32, icon: Icon(icon), onPressed: toggle);
          }
          return IconButton.filled(
            iconSize: 42,
            padding: const EdgeInsets.all(14),
            style: IconButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: Colors.black),
            icon: Icon(icon),
            onPressed: toggle,
          );
        },
      );
}

class LikeButton extends StatelessWidget {
  const LikeButton(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final liked = store.favorites.contains(id);
          return IconButton(
            icon: Icon(
                liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: liked ? accent2 : null),
            onPressed: () {
              final song = store.find(id);
              if (song != null) store.toggleFavorite(song);
            },
          );
        },
      );
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) => Playing(
        builder: (item) {
          if (item == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
            child: Material(
              color: Color.lerp(coverColor(item.id), Colors.black, 0.55),
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PlayerPage())),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(children: [
                      Cover(item.id, art: item.artUri, size: 44),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      LikeButton(item.id),
                      const PlayButton(),
                    ]),
                  ),
                  StreamBuilder<Duration>(
                    stream: player.positionStream,
                    builder: (context, snap) {
                      final total = player.duration?.inMilliseconds ?? 0;
                      final pos = snap.data?.inMilliseconds ?? 0;
                      return LinearProgressIndicator(
                        minHeight: 2,
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                        value: total == 0
                            ? 0
                            : (pos / total).clamp(0.0, 1.0).toDouble(),
                      );
                    },
                  ),
                ]),
              ),
            ),
          );
        },
      );
}

class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});

  String time(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Playing(
        builder: (item) {
          if (item == null) {
            return Scaffold(appBar: AppBar());
          }
          return Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(coverColor(item.id), Colors.black, 0.3)!,
                    background,
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                  child: Column(children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(Icons.keyboard_arrow_down, size: 32),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: LayoutBuilder(
                          builder: (context, box) => StreamBuilder<bool>(
                            stream: player.playingStream,
                            builder: (context, snap) => AnimatedScale(
                              scale: snap.data == true ? 1 : 0.86,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutBack,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: coverColor(item.id)
                                          .withValues(alpha: 0.45),
                                      blurRadius: 48,
                                      offset: const Offset(0, 20),
                                    ),
                                  ],
                                ),
                                child: Cover(item.id,
                                    art: item.artUri,
                                    size: box.biggest.shortestSide,
                                    radius: 28),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(children: [
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold)),
                              Text(item.artist ?? '',
                                  style:
                                      const TextStyle(color: Colors.white60)),
                            ]),
                      ),
                      if (store.find(item.id) case final song?)
                        DownloadButton(song),
                      LikeButton(item.id),
                    ]),
                    const SizedBox(height: 8),
                    StreamBuilder<Duration>(
                      stream: player.positionStream,
                      builder: (context, snap) {
                        final total = player.duration ?? Duration.zero;
                        var pos = snap.data ?? Duration.zero;
                        if (pos > total) pos = total;
                        return Column(children: [
                          Slider(
                            activeColor: Colors.white,
                            max: total.inMilliseconds.toDouble(),
                            value: pos.inMilliseconds.toDouble(),
                            onChanged: (v) => player
                                .seek(Duration(milliseconds: v.round())),
                          ),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [Text(time(pos)), Text(time(total))]),
                        ]);
                      },
                    ),
                    const SizedBox(height: 8),
                    const _Controls(),
                  ]),
                ),
              ),
            ),
          );
        },
      );
}

class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        StreamBuilder<bool>(
          stream: player.shuffleModeEnabledStream,
          builder: (context, snap) => IconButton(
            icon: Icon(Icons.shuffle, color: snap.data == true ? accent : null),
            onPressed: () => player.setShuffleModeEnabled(snap.data != true),
          ),
        ),
        IconButton(
            iconSize: 42,
            icon: const Icon(Icons.skip_previous_rounded),
            onPressed: player.seekToPrevious),
        const PlayButton(big: true),
        IconButton(
            iconSize: 42,
            icon: const Icon(Icons.skip_next_rounded),
            onPressed: player.seekToNext),
        StreamBuilder<LoopMode>(
          stream: player.loopModeStream,
          builder: (context, snap) {
            final mode = snap.data ?? LoopMode.off;
            return IconButton(
              icon: Icon(mode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
                  color: mode == LoopMode.off ? null : accent),
              onPressed: () => player.setLoopMode(switch (mode) {
                LoopMode.off => LoopMode.all,
                LoopMode.all => LoopMode.one,
                LoopMode.one => LoopMode.off,
              }),
            );
          },
        ),
      ]);
}
