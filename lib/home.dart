import 'package:flutter/material.dart';
import 'library.dart';
import 'main.dart';
import 'player.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          // The pages must not be const: Flutter skips rebuilding const
          // widgets, so they would never see songs that finish loading.
          // ignore: prefer_const_constructors
          builder: (context, _) => IndexedStack(index: tab, children: [
            // ignore: prefer_const_constructors
            _Home(),
            // ignore: prefer_const_constructors
            _Search(),
            // ignore: prefer_const_constructors
            LibraryPage(),
          ]),
        ),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        const MiniPlayer(),
        NavigationBar(
          height: 68,
          backgroundColor: const Color(0xFF0A0A0A),
          indicatorColor: accent.withValues(alpha: 0.25),
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_filled),
                label: 'Home'),
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(
                icon: Icon(Icons.library_music_outlined),
                selectedIcon: Icon(Icons.library_music),
                label: 'Library'),
          ],
        ),
      ]),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'မင်္ဂလာနံနက်ခင်းပါ';
    if (hour < 17) return 'မင်္ဂလာနေ့လယ်ခင်းပါ';
    return 'မင်္ဂလာညနေခင်းပါ';
  }

  Widget heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
        child: Text(text,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      );

  @override
  Widget build(BuildContext context) {
    if (store.loading) return const Center(child: CircularProgressIndicator());
    final songs = store.all;
    if (songs.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(store.localError ?? 'သီချင်း မတွေ့သေးပါ'),
          TextButton(
              onPressed: store.refresh, child: const Text('ပြန်ကြိုးစားမယ်')),
        ]),
      );
    }
    final recent = store.local.take(10).toList();
    final quick = songs.take(6).toList();
    return RefreshIndicator(
      onRefresh: store.refresh,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: heading(greeting)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 56,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8),
            itemCount: quick.length,
            itemBuilder: (context, i) => Material(
              color: surface,
              borderRadius: BorderRadius.circular(6),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => store.play(songs, i),
                child: Row(children: [
                  Cover(quick[i].id, size: 56, radius: 0),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(quick[i].title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ]),
              ),
            ),
          ),
        ),
        if (recent.isNotEmpty) ...[
          SliverToBoxAdapter(child: heading('အသစ်ထည့်ထားတာ')),
          SliverToBoxAdapter(child: _Cards(recent)),
        ],
        SliverToBoxAdapter(child: heading('သီချင်းအားလုံး')),
        SliverList.builder(
          itemCount: songs.length,
          itemBuilder: (context, i) => SongTile(songs, i),
        ),
      ]),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards(this.songs);
  final List<Song> songs;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 190,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                    Cover(songs[i].id, size: 140, radius: 8),
                    const SizedBox(height: 8),
                    Text(songs[i].title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13)),
                  ]),
            ),
          ),
        ),
      );
}

class _Search extends StatefulWidget {
  const _Search();
  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase();
    final found = store.all
        .where((s) => '${s.title} ${s.artist}'.toLowerCase().contains(q))
        .toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixIcon: const Icon(Icons.search, color: Colors.black54),
            hintText: 'သီချင်း ရှာရန်',
            hintStyle: const TextStyle(color: Colors.black54),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none),
          ),
          onChanged: (v) => setState(() => query = v),
        ),
      ),
      Expanded(
        child: found.isEmpty
            ? const Center(child: Text('မတွေ့ပါ'))
            : ListView.builder(
                itemCount: found.length,
                itemBuilder: (context, i) => SongTile(found, i),
              ),
      ),
    ]);
  }
}
