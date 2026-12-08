import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'player.dart';
import 'songs.dart';

final player = AudioPlayer();

Future<void> playFrom(List<Song> songs, int index) async {
  await player.setAudioSources(
    [
      for (final s in songs)
        AudioSource.uri(s.uri,
            tag: MediaItem(id: s.id, title: s.title, artist: s.artist)),
    ],
    initialIndex: index,
  );
  await player.play();
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SN Music')),
      body: IndexedStack(index: tab, children: const [
        SongList(loader: loadLocalSongs),
        SongList(loader: loadOnlineSongs),
      ]),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        const MiniPlayer(),
        NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.phone_android), label: 'ဖုန်း'),
            NavigationDestination(icon: Icon(Icons.cloud), label: 'Online'),
          ],
        ),
      ]),
    );
  }
}

class SongList extends StatefulWidget {
  const SongList({super.key, required this.loader});
  final Future<List<Song>> Function() loader;
  @override
  State<SongList> createState() => _SongListState();
}

class _SongListState extends State<SongList> {
  late Future<List<Song>> future = widget.loader();
  String query = '';

  Future<void> reload() async {
    setState(() {
      future = widget.loader();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Song>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${snap.error}', textAlign: TextAlign.center),
              TextButton(onPressed: reload, child: const Text('ပြန်ကြိုးစားမယ်')),
            ]),
          );
        }
        final songs = snap.data!
            .where((s) => '${s.title} ${s.artist}'
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();
        return Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search), hintText: 'ရှာရန်'),
              onChanged: (v) => setState(() => query = v),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: reload,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: songs.length,
                itemBuilder: (context, i) => ListTile(
                  leading: const Icon(Icons.music_note),
                  title: Text(songs[i].title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(songs[i].artist),
                  onTap: () => playFrom(songs, i),
                ),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
