import 'package:flutter/material.dart';
import 'l10n.dart';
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
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(tr('online'),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800)),
              ),
            ),
            TabBar(
              dividerColor: Colors.transparent,
              tabs: [Tab(text: tr('trending')), Tab(text: tr('canDownload'))],
            ),
            Expanded(
              child: TabBarView(children: [
                list(store.trending, store.trendingLoading,
                    store.trendingFailed, store.loadTrending),
                list(store.free, store.freeLoading, store.freeFailed,
                    store.loadFree),
              ]),
            ),
          ]),
        ),
      );
}
