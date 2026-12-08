import 'package:flutter/material.dart';
import 'main.dart';
import 'songs.dart';
import 'store.dart';
import 'widgets.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  static const filters = ['ဖုန်း', 'အကြိုက်', 'Online'];
  int filter = 0;
  bool selecting = false;
  final selected = <String>{};

  void stopSelecting() => setState(() {
        selecting = false;
        selected.clear();
      });

  @override
  Widget build(BuildContext context) {
    final List<Song> songs = [store.local, store.liked, store.online][filter];
    final picked = store.local.where((s) => selected.contains(s.id)).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
        child: Row(children: [
          Expanded(
            child: Text(
                selecting ? '${picked.length} ပုဒ် ရွေးထား' : 'Library',
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          if (selecting) ...[
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: picked.isEmpty
                  ? null
                  : () async {
                      await confirmDelete(context, picked);
                      if (mounted) stopSelecting();
                    },
            ),
            IconButton(icon: const Icon(Icons.close), onPressed: stopSelecting),
          ] else if (filter == 0 && songs.isNotEmpty)
            TextButton.icon(
              onPressed: () => setState(() => selecting = true),
              icon: const Icon(Icons.checklist),
              label: const Text('ရွေးဖျက်'),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          for (var i = 0; i < filters.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(filters[i]),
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
            ),
          const Spacer(),
          IconButton.filled(
            icon: const Icon(Icons.shuffle),
            onPressed: songs.isEmpty
                ? null
                : () => store.play(songs, 0, shuffle: true),
          ),
        ]),
      ),
      Expanded(
        child: songs.isEmpty
            ? Center(
                child: Text(
                [
                  store.localError ?? 'သီချင်း မတွေ့ပါ',
                  'အကြိုက်သီချင်း မရှိသေးပါ',
                  store.onlineError ?? 'Online server မချိတ်ရသေးပါ',
                ][filter],
                textAlign: TextAlign.center,
              ))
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
  }
}
