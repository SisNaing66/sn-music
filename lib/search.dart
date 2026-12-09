import 'dart:async';
import 'package:flutter/material.dart';
import 'home.dart';
import 'l10n.dart';
import 'main.dart';
import 'songs.dart';
import 'store.dart';
import 'widgets.dart';
import 'youtube.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String query = '';
  List<Song> online = [];
  bool searching = false;
  bool failed = false;
  Timer? timer;

  /// Waits until typing stops before asking the server.
  void changed(String value) {
    timer?.cancel();
    final wanted = value.trim();
    setState(() {
      query = wanted;
      online = [];
      failed = false;
      searching = wanted.isNotEmpty;
    });
    if (wanted.isEmpty) return;
    timer = Timer(const Duration(milliseconds: 600), () async {
      var found = <Song>[];
      var error = false;
      try {
        found = await loadAudius(wanted);
      } catch (e) {
        error = true;
      }
      if (!mounted || wanted != query) return;
      setState(() {
        online = found;
        failed = error;
        searching = false;
      });
    });
  }

  void openYouTube() {
    if (query.isEmpty) return;
    player.pause();
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => YouTubePage(query)));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final q = query.toLowerCase();
          final mine = store.local
              .where((s) => s.title.toLowerCase().contains(q))
              .toList();
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: TextField(
                onChanged: changed,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => openYouTube(),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: surface,
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: tr('searchHint'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: ListView(children: [
                if (query.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      icon: const Icon(Icons.smart_display_rounded),
                      label: Text('${tr('youtube')}: $query',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      onPressed: openYouTube,
                    ),
                  ),
                if (mine.isNotEmpty) Heading(tr('phone')),
                for (var i = 0; i < mine.length; i++) SongTile(mine, i),
                if (query.isNotEmpty) Heading(tr('online')),
                if (searching)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                for (var i = 0; i < online.length; i++) SongTile(online, i),
                if (query.isNotEmpty && !searching && online.isEmpty)
                  Message(tr(failed ? 'netError' : 'notFound')),
              ]),
            ),
          ]);
        },
      );
}
