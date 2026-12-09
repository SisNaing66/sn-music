import 'package:flutter/material.dart';
import 'l10n.dart';
import 'library.dart';
import 'main.dart';
import 'online.dart';
import 'player.dart';
import 'search.dart';
import 'settings.dart';
import 'songs.dart';
import 'store.dart';
import 'widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => store.start());
  }

  NavigationDestination item(IconData icon, IconData selected, String key) =>
      NavigationDestination(
        icon: Icon(icon, color: Colors.white54),
        selectedIcon: Icon(selected, color: accent),
        label: tr(key),
      );

  @override
  Widget build(BuildContext context) {
    // Each page listens to the store itself, so it can stay const here.
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: tab, children: const [
          _Home(),
          OnlinePage(),
          SearchPage(),
          LibraryPage(),
        ]),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: store,
        builder: (context, _) =>
            Column(mainAxisSize: MainAxisSize.min, children: [
          const MiniPlayer(),
          NavigationBar(
            height: 66,
            backgroundColor: background,
            indicatorColor: accent.withValues(alpha: 0.18),
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: [
              item(Icons.home_outlined, Icons.home_rounded, 'home'),
              item(Icons.public_outlined, Icons.public_rounded, 'online'),
              item(Icons.search_rounded, Icons.search_rounded, 'search'),
              item(Icons.library_music_outlined, Icons.library_music_rounded,
                  'library'),
            ],
          ),
        ]),
      ),
    );
  }
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
        child: Text(text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );
}

class _Home extends StatelessWidget {
  const _Home();

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return tr('morning');
    if (hour < 17) return tr('afternoon');
    return tr('evening');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (store.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final recent = store.local.take(8).toList();
          return RefreshIndicator(
            onRefresh: () async {
              await store.loadLocal();
              await store.loadTrending();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset('assets/logo.png',
                          width: 52, height: 52),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('SN Music',
                                style: TextStyle(
                                    color: accent,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2)),
                            Text(greeting,
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w800)),
                          ]),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_rounded),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SettingsPage())),
                    ),
                  ]),
                ),
                const _Hero(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(children: [
                    _Tile(Icons.favorite_rounded, accent2, tr('favorites'),
                        store.liked),
                    const SizedBox(width: 12),
                    _Tile(Icons.phone_android_rounded, accent, tr('phone'),
                        store.local),
                  ]),
                ),
                if (store.trending.isNotEmpty) ...[
                  Heading(tr('trending')),
                  _Cards(store.trending.take(10).toList()),
                ],
                Heading(tr('recent')),
                if (recent.isEmpty)
                  Message(
                    tr(store.localError == null ? 'noSongs' : 'permission'),
                    onRetry: store.loadLocal,
                  ),
                for (var i = 0; i < recent.length; i++)
                  SongTile(store.local, i),
              ],
            ),
          );
        },
      );
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Material(
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          color: Colors.transparent,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [accent, accent2]),
            ),
            child: InkWell(
              onTap: () {
                if (store.local.isEmpty) return;
                final start =
                    DateTime.now().millisecondsSinceEpoch % store.local.length;
                store.play(store.local, start, shuffle: true);
              },
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('shuffleAll'),
                              style: const TextStyle(
                                  fontSize: 19, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(tr('count', store.local.length)),
                        ]),
                  ),
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.play_arrow_rounded,
                        size: 36, color: background),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.color, this.label, this.songs);
  final IconData icon;
  final Color color;
  final String label;
  final List<Song> songs;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Material(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => store.play(songs, 0),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text(tr('count', songs.length),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white54)),
                      ]),
                ),
              ]),
            ),
          ),
        ),
      );
}

class _Cards extends StatelessWidget {
  const _Cards(this.songs);
  final List<Song> songs;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 206,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          itemCount: songs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (context, i) => GestureDetector(
            onTap: () => store.play(songs, i),
            onLongPress: () => songMenu(context, songs[i]),
            child: SizedBox(
              width: 140,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Cover(songs[i].id,
                        art: songs[i].art, size: 140, radius: 18),
                    const SizedBox(height: 8),
                    Text(songs[i].title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    Text(songs[i].artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                  ]),
            ),
          ),
        ),
      );
}
