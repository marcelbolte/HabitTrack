import 'package:flutter/material.dart';

import '../store.dart';
import '../ui.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.store});

  final Store store;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int m) => setState(() => _month = DateTime(_month.year, _month.month + m));

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final now = DateTime.now();
    final isCurrent = _month.year == now.year && _month.month == now.month;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final elapsed = isCurrent ? now.day : daysInMonth(_month.year, _month.month);
        final days = [for (var i = 1; i <= elapsed; i++) DateTime(_month.year, _month.month, i)];
        final goals = s.goals;

        // Erfüllung pro Gewohnheit und längste Serie im Monat
        final rates = <Habit, double>{};
        var best = 0;
        for (final h in goals) {
          var hit = 0, run = 0;
          for (final d in days) {
            if (s.isDone(d, h)) {
              hit++;
              run++;
              if (run > best) best = run;
            } else {
              run = 0;
            }
          }
          rates[h] = days.isEmpty ? 0 : hit / days.length;
        }
        final overall = rates.isEmpty ? 0.0 : rates.values.reduce((a, b) => a + b) / rates.length;

        final weights = [for (final d in days) s.peek(d)?.weight].whereType<double>().toList();
        final delta = weights.length >= 2 ? weights.last - weights.first : null;

        final foods = [for (final d in days) s.peek(d)?.food];
        final rated = foods.whereType<int>().toList();
        final foodAvg = rated.isEmpty ? null : rated.reduce((a, b) => a + b) / rated.length;
        final red = rated.where((v) => v <= 2).length, yellow = rated.where((v) => v == 3).length, green = rated.where((v) => v >= 4).length;

        final moments = [
          for (final d in days)
            if ((s.peek(d)?.moment ?? '').isNotEmpty) (d.day, s.peek(d)!.moment),
        ].reversed.toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            PagerHeader(
              small: 'Rückblick',
              title: '${monthsDe[_month.month - 1]} ${_month.year}',
              handwritten: true,
              onPrev: () => _shift(-1),
              onNext: isCurrent ? null : () => _shift(1),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _Tile(value: '${(overall * 100).round()} %', label: 'Erfüllung', color: Pal.accent)),
              const SizedBox(width: 8),
              Expanded(child: _Tile(value: '$best', label: 'Längste Serie')),
              const SizedBox(width: 8),
              Expanded(
                  child: _Tile(
                      value: delta == null ? '–' : '${delta > 0 ? '+' : delta < 0 ? '−' : ''}${fmtNum(delta.abs())}',
                      label: 'kg im Monat')),
            ]),
            const SizedBox(height: 12),
            PaperCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const Expanded(child: Text('Ernährung', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
                  Text(foodAvg == null ? 'noch keine Bewertung' : 'Ø ${fmtNum(foodAvg)} / 5',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: foodAvg == null ? Pal.muted : Amp.of(foodAvg.round()).text)),
                ]),
                if (days.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(children: [
                    for (var i = 0; i < foods.length; i++) ...[
                      if (i > 0) const SizedBox(width: 2),
                      Expanded(
                        child: Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: foods[i] == null ? Pal.grid : Amp.of(foods[i]!).color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ]),
                  const SizedBox(height: 8),
                  Text('$red× rot · $yellow× gelb · $green× grün', style: const TextStyle(fontSize: 12, color: Pal.muted)),
                ],
              ]),
            ),
            const SectionLabel('Pro Gewohnheit'),
            PaperCard(
              child: Column(children: [
                for (final h in goals)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      SizedBox(width: 120, child: Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(value: rates[h], minHeight: 8, color: Pal.accent, backgroundColor: Pal.grid),
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text('${((rates[h] ?? 0) * 100).round()} %',
                            textAlign: TextAlign.right, style: const TextStyle(fontSize: 13, color: Pal.muted)),
                      ),
                    ]),
                  ),
              ]),
            ),
            const SectionLabel('Memorable Moments'),
            PaperCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: moments.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text('Noch keine Momente in diesem Monat.', style: TextStyle(color: Pal.muted)),
                    )
                  : Column(children: [
                      for (final (day, text) in moments)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(
                              width: 32,
                              child: Text('$day', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Pal.accent, fontStyle: FontStyle.italic)),
                            ),
                            Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
                          ]),
                        ),
                    ]),
            ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label, this.color = Pal.ink});

  final String value, label;
  final Color color;

  @override
  Widget build(BuildContext context) => PaperCard(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: const TextStyle(fontSize: 12, color: Pal.muted)),
        ]),
      );
}
