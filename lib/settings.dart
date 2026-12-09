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
            SwitchListTile(
              title: Text(tr('snow')),
              secondary: const Icon(Icons.ac_unit_rounded, color: accent),
              value: store.snow,
              onChanged: store.setSnow,
            ),
            Heading(tr('language')),
            for (final entry in languages.entries)
              option(entry.value, store.language == entry.key,
                  () => store.setLanguage(entry.key)),
          ]),
        ),
      );
}
