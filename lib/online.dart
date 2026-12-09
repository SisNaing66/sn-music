import 'package:flutter/material.dart';
import 'l10n.dart';
import 'settings.dart';
import 'songs.dart';
import 'store.dart';
import 'widgets.dart';

class OnlinePage extends StatelessWidget {
  const OnlinePage({super.key});

  Widget list(List<Song> songs, bool loading, bool failed,
      Future<void> Function() reload) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (failed || songs.isEmpty) {
      return Message(tr(failed ? 'netError' : 'notFound'),
          icon: Icons.cloud_off_rounded, onRetry: reload);
    }
    return RefreshIndicator(
      onRefresh: reload,
      child: ListView.builder(
        itemCount: songs.length,
        itemBuilder: (context, i) => SongTile(songs, i),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) => DefaultTabController(
          length: 2,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 8, 0),
              child: Row(children: [
                Expanded(
                  child: Text(tr('online'),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.high_quality_rounded),
                  label: Text(tr('quality')),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsPage())),
                ),
              ]),
            ),
            TabBar(
              dividerColor: Colors.transparent,
              tabs: [Tab(text: tr('trending')), Tab(text: tr('radio'))],
            ),
            Expanded(
              child: TabBarView(children: [
                list(store.trending, store.trendingLoading,
                    store.trendingFailed, store.loadTrending),
                list(store.radio, store.radioLoading, store.radioFailed,
                    store.loadStations),
              ]),
            ),
          ]),
        ),
      );
}
