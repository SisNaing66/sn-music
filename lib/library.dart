import 'package:flutter/material.dart';
import 'l10n.dart';
import 'main.dart';
import 'store.dart';
import 'widgets.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  int filter = 0;
  bool selecting = false;
  final selected = <String>{};

  void stopSelecting() => setState(() {
        selecting = false;
        selected.clear();
      });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final songs = filter == 0 ? store.local : store.liked;
          final picked =
              store.local.where((s) => selected.contains(s.id)).toList();
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 8, 0),
              child: Row(children: [
                Expanded(
                  child: Text(
                      selecting
                          ? tr('selected', picked.length)
                          : tr('library'),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                ),
                if (selecting) ...[
                  IconButton(
                    icon: const Icon(Icons.delete_rounded,
                        color: Colors.redAccent),
                    onPressed: picked.isEmpty
                        ? null
                        : () async {
                            await confirmDelete(context, picked);
                            if (mounted) stopSelecting();
                          },
                  ),
                  IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: stopSelecting),
                ] else if (filter == 0 && songs.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setState(() => selecting = true),
                    icon: const Icon(Icons.checklist_rounded),
                    label: Text(tr('select')),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Row(children: [
                Expanded(
                  child: Wrap(spacing: 8, children: [
                    for (final (i, key) in ['phone', 'favorites'].indexed)
                      ChoiceChip(
                        label: Text(tr(key),
                            style: TextStyle(
                                color: filter == i ? Colors.white : null)),
                        selected: filter == i,
                        showCheckmark: false,
                        selectedColor: accent,
                        shape: const StadiumBorder(),
                        onSelected: (_) => setState(() {
                          filter = i;
                          selecting = false;
                          selected.clear();
                        }),
                      ),
                  ]),
                ),
                IconButton.filled(
                  icon: const Icon(Icons.shuffle_rounded),
                  onPressed: songs.isEmpty
                      ? null
                      : () => store.play(songs, 0, shuffle: true),
                ),
              ]),
            ),
            Expanded(
              child: songs.isEmpty
                  ? Message(tr(filter == 1
                      ? 'noFav'
                      : store.localError == null
                          ? 'noSongs'
                          : 'permission'))
                  : ListView.builder(
                      itemCount: songs.length,
                      itemBuilder: (context, i) {
                        if (!selecting) return SongTile(songs, i);
                        final song = songs[i];
                        return CheckboxListTile(
                          value: selected.contains(song.id),
                          secondary: Cover(song.id),
                          title: Text(song.title,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          onChanged: (v) => setState(() => v == true
                              ? selected.add(song.id)
                              : selected.remove(song.id)),
                        );
                      },
                    ),
            ),
          ]);
        },
      );
}
