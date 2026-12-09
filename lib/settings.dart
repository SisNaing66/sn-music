import 'package:flutter/material.dart';
import 'home.dart';
import 'l10n.dart';
import 'main.dart';
import 'store.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget option(String label, bool selected, VoidCallback onTap) => ListTile(
        title: Text(label),
        trailing: selected
            ? const Icon(Icons.check_circle_rounded, color: accent)
            : const Icon(Icons.circle_outlined, color: Colors.white24),
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text(tr('settings'))),
          body: ListView(children: [
            Heading(tr('quality')),
            for (final q in ['low', 'normal', 'high'])
              option(tr(q), store.quality == q, () => store.setQuality(q)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(tr('qualityNote'),
                  style:
                      const TextStyle(fontSize: 12, color: Colors.white54)),
            ),
            Heading(tr('language')),
            for (final entry in languages.entries)
              option(entry.value, store.language == entry.key,
                  () => store.setLanguage(entry.key)),
          ]),
        ),
      );
}
