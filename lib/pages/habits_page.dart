import 'package:flutter/material.dart';

import '../store.dart';
import '../ui.dart';

/// Gewohnheiten anlegen, umbenennen, sortieren und löschen.
class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.store});

  final Store store;

  Future<void> _edit(BuildContext context, [Habit? h]) async {
    final name = TextEditingController(text: h?.name ?? '');
    var tracked = h?.tracked ?? false;
    var counter = h?.counter ?? false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(h == null ? 'Neue Gewohnheit' : 'Gewohnheit bearbeiten'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Nur zählen'),
              subtitle: const Text('Kein Ziel, zählt nicht in die Erfüllung'),
              value: tracked,
              onChanged: (v) => set(() => tracked = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Anzahl erfassen'),
              subtitle: const Text('z. B. Tassen Kaffee statt Haken'),
              value: counter,
              onChanged: (v) => set(() => counter = v),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Speichern')),
          ],
        ),
      ),
    );
    final n = name.text.trim();
    if (ok != true || n.isEmpty) return;
    if (h == null) {
      store.addHabit(n, tracked: tracked, counter: counter);
    } else {
      store.updateHabit(h, name: n, tracked: tracked, counter: counter);
    }
  }

  Future<void> _delete(BuildContext context, Habit h) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('„${h.name}“ löschen?'),
        content: const Text('Die Spalte verschwindet aus Heute, Monat und Rückblick.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Löschen')),
        ],
      ),
    );
    if (ok == true) store.removeHabit(h);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gewohnheiten')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Hinzufügen'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ReorderableListView(
          padding: const EdgeInsets.only(bottom: 96),
          onReorder: store.moveHabit,
          children: [
            for (final h in store.habits)
              ListTile(
                key: ValueKey(h.id),
                title: Text(h.name),
                subtitle: Text([
                  h.tracked ? 'Nur zählen' : 'Ziel',
                  if (h.counter) 'Anzahl',
                ].join(' · '), style: TextStyle(color: h.tracked ? Pal.amber : Pal.muted)),
                onTap: () => _edit(context, h),
                trailing: IconButton(
                  tooltip: '${h.name} löschen',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, h),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
