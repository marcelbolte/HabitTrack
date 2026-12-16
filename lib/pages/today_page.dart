import 'package:flutter/material.dart';

import '../store.dart';
import '../ui.dart';
import 'habits_page.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key, required this.store});

  final Store store;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  DateTime _day = dayOnly(DateTime.now());

  Store get s => widget.store;

  bool get _isToday => _day == dayOnly(DateTime.now());

  void _shift(int days) => setState(() => _day = dayOnly(_day.add(Duration(days: days))));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final e = s.peek(_day);
        final goals = s.goals;
        final done = goals.where((h) => s.isDone(_day, h)).length;
        final pct = goals.isEmpty ? 0.0 : done / goals.length;
        final k = dayKey(_day);
        final yesterday = _day == dayOnly(DateTime.now().subtract(const Duration(days: 1)));

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(children: [
              const Spacer(),
              IconButton(
                tooltip: 'Gewohnheiten bearbeiten',
                icon: const Icon(Icons.tune),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => HabitsPage(store: s))),
              ),
            ]),
            PagerHeader(
              small: _isToday ? 'Heute · ${weekdaysDe[_day.weekday - 1]}' : (yesterday ? 'Gestern · ${weekdaysDe[_day.weekday - 1]}' : weekdaysDe[_day.weekday - 1]),
              title: '${_day.day}. ${monthsDe[_day.month - 1]}',
              onPrev: () => _shift(-1),
              onNext: _isToday ? null : () => _shift(1),
            ),
            const SizedBox(height: 16),
            PaperCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text('$done von ${goals.length} erledigt', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                  Text('${(pct * 100).round()} %', style: const TextStyle(fontWeight: FontWeight.w600, color: Pal.accent)),
                ]),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: pct, minHeight: 8, color: Pal.accent, backgroundColor: Pal.grid),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            PaperCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: [
                const Expanded(child: Text('Gewicht', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
                SizedBox(
                  width: 84,
                  child: TextFormField(
                    key: ValueKey('w$k'),
                    initialValue: e?.weight == null ? '' : fmtNum(e!.weight!),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(isDense: true, hintText: '–', border: OutlineInputBorder(), suffixText: 'kg'),
                    onChanged: (v) => s.setWeight(_day, double.tryParse(v.replaceAll(',', '.'))),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            _FoodCard(value: e?.food, onPick: (v) => s.setFood(_day, e?.food == v ? null : v)),
            const SectionLabel('Gewohnheiten'),
            PaperCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: [
                for (final h in goals) _HabitRow(store: s, day: _day, habit: h),
                if (goals.isEmpty)
                  const Padding(padding: EdgeInsets.all(16), child: Text('Noch keine Gewohnheiten. Oben rechts hinzufügen.')),
              ]),
            ),
            if (s.trackedOnly.isNotEmpty) ...[
              const SectionLabel('Nur zählen'),
              PaperCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(children: [for (final h in s.trackedOnly) _HabitRow(store: s, day: _day, habit: h)]),
              ),
            ],
            const SectionLabel('Memorable Moment'),
            TextFormField(
              key: ValueKey('m$k'),
              initialValue: e?.moment ?? '',
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Was war besonders?',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Pal.line)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Pal.line)),
              ),
              onChanged: (v) => s.setMoment(_day, v),
            ),
          ],
        );
      },
    );
  }
}

class _FoodCard extends StatelessWidget {
  const _FoodCard({required this.value, required this.onPick});

  final int? value;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final a = value == null ? null : Amp.of(value!);
    return PaperCard(
      color: a?.bg,
      border: a?.color,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Ernährung', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              Text('1 schlecht – 5 sehr gesund', style: TextStyle(fontSize: 12, color: Color(0xFF4A463F))),
            ]),
          ),
          if (a != null) ...[
            Text(a.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: a.text)),
            const SizedBox(width: 8),
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: a.color, borderRadius: BorderRadius.circular(12)),
              child: Text('$value', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: a.onColor)),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        Row(children: [
          for (var n = 1; n <= 5; n++) ...[
            if (n > 1) const SizedBox(width: 6),
            Expanded(child: _FoodButton(n: n, selected: n == value, onTap: () => onPick(n))),
          ],
        ]),
      ]),
    );
  }
}

class _FoodButton extends StatelessWidget {
  const _FoodButton({required this.n, required this.selected, required this.onTap});

  final int n;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = Amp.of(n);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Ernährung $n von 5, ${a.label}',
      child: Material(
        color: selected ? a.color : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: selected ? a.color : Pal.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text('$n', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: selected ? a.onColor : a.text)),
            ),
          ),
        ),
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.store, required this.day, required this.habit});

  final Store store;
  final DateTime day;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final h = habit;
    final on = store.isDone(day, h);
    final color = h.tracked ? Pal.amber : Pal.accent;
    final streak = store.streak(h, day);

    Widget trailing;
    if (h.counter) {
      final c = store.count(day, h);
      trailing = Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton.outlined(onPressed: c > 0 ? () => store.setCount(day, h, c - 1) : null, icon: const Icon(Icons.remove), tooltip: '${h.name} weniger'),
        SizedBox(width: 32, child: Text('$c', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
        IconButton.outlined(onPressed: () => store.setCount(day, h, c + 1), icon: const Icon(Icons.add), tooltip: '${h.name} mehr'),
      ]);
    } else {
      trailing = Semantics(
        button: true,
        checked: on,
        label: h.name,
        child: Material(
          color: on ? color : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: on ? color : const Color(0xFFCFC6B4), width: 1.5)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => store.toggle(day, h),
            child: SizedBox(width: 44, height: 44, child: on ? const Icon(Icons.check, color: Colors.white) : null),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            if (!h.counter)
              Text(streak == 0 ? 'Noch keine Serie' : '$streak ${streak == 1 ? 'Tag' : 'Tage'} in Folge',
                  style: const TextStyle(fontSize: 12, color: Pal.muted)),
          ]),
        ),
        trailing,
      ]),
    );
  }
}
