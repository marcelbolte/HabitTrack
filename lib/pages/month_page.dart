import 'package:flutter/material.dart';

import '../store.dart';
import '../ui.dart';

/// Das Notizbuch-Raster: Tage als Zeilen, Gewohnheiten als Spalten.
class MonthPage extends StatefulWidget {
  const MonthPage({super.key, required this.store});

  final Store store;

  @override
  State<MonthPage> createState() => _MonthPageState();
}

class _MonthPageState extends State<MonthPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  static const _dayW = 28.0, _kgW = 40.0, _foodW = 28.0, _colW = 28.0, _rowH = 28.0, _headH = 112.0;

  void _shift(int m) => setState(() => _month = DateTime(_month.year, _month.month + m));

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final now = DateTime.now();
    final isCurrent = _month.year == now.year && _month.month == now.month;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final habits = [...s.goals, ...s.trackedOnly];
        final firstTracked = s.goals.length;
        final width = _dayW + _kgW + _foodW + habits.length * _colW + (s.trackedOnly.isEmpty ? 0 : 8) + 8;
        final n = daysInMonth(_month.year, _month.month);
        final today = dayOnly(now);

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: PagerHeader(
              small: 'Monat',
              title: '${monthsDe[_month.month - 1]} ${_month.year}',
              handwritten: true,
              onPrev: () => _shift(-1),
              onNext: isCurrent ? null : () => _shift(1),
            ),
          ),
          Expanded(
            child: LayoutBuilder(builder: (context, c) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: width,
                  height: c.maxHeight,
                  child: Column(children: [
                    // Spaltenköpfe, senkrecht wie im Notizbuch
                    Container(
                      height: _headH,
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Pal.ink, width: 1.5))),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        const SizedBox(width: _dayW),
                        _head('Gewicht', _kgW, Pal.muted),
                        _head('Essen 1–5', _foodW, Pal.muted),
                        for (var i = 0; i < habits.length; i++) ...[
                          if (i == firstTracked) const SizedBox(width: 8),
                          _head(habits[i].name, _colW, habits[i].tracked ? Pal.amber : Pal.ink),
                        ],
                      ]),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: n,
                        itemExtent: _rowH,
                        itemBuilder: (context, i) {
                          final d = DateTime(_month.year, _month.month, i + 1);
                          final future = d.isAfter(today);
                          final e = s.peek(d);
                          final isToday = d == today;
                          return Container(
                            decoration: BoxDecoration(
                              color: isToday ? Pal.accent.withValues(alpha: 0.10) : null,
                              border: const Border(bottom: BorderSide(color: Pal.grid)),
                            ),
                            child: Row(children: [
                              SizedBox(
                                width: _dayW,
                                child: Text('${i + 1}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isToday ? Pal.accent : (future ? const Color(0xFF8F897D) : Pal.ink))),
                              ),
                              SizedBox(
                                width: _kgW,
                                child: Text(e?.weight == null ? '' : fmtNum(e!.weight!),
                                    style: const TextStyle(fontSize: 11, color: Pal.muted)),
                              ),
                              SizedBox(width: _foodW, child: _foodCell(e?.food)),
                              for (var j = 0; j < habits.length; j++) ...[
                                if (j == firstTracked) const SizedBox(width: 8),
                                SizedBox(width: _colW, child: _cell(s, d, habits[j], future)),
                              ],
                            ]),
                          );
                        },
                      ),
                    ),
                  ]),
                ),
              );
            }),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Wrap(spacing: 16, runSpacing: 4, children: [
              _Legend(color: Pal.accent, text: 'Gewohnheit erledigt'),
              _Legend(color: Pal.amber, text: 'Nur gezählt'),
            ]),
          ),
        ]);
      },
    );
  }

  Widget _head(String text, double w, Color color) => SizedBox(
        width: w,
        height: _headH - 8,
        child: RotatedBox(
          quarterTurns: 3,
          child: Text(text.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ),
      );

  Widget _foodCell(int? v) {
    if (v == null) return const SizedBox.shrink();
    final a = Amp.of(v);
    return Center(
      child: Container(
        width: 22,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: a.color, borderRadius: BorderRadius.circular(4)),
        child: Text('$v', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: a.onColor)),
      ),
    );
  }

  Widget _cell(Store s, DateTime d, Habit h, bool future) {
    final on = s.isDone(d, h);
    final color = h.tracked ? Pal.amber : Pal.accent;
    final c = s.count(d, h);
    return Semantics(
      button: true,
      checked: on,
      label: '${h.name}, ${d.day}. ${monthsDe[d.month - 1]}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: future ? null : () => h.counter ? s.setCount(d, h, c + 1) : s.toggle(d, h),
        onLongPress: future || !h.counter ? null : () => s.setCount(d, h, 0),
        child: Center(
          child: Container(
            width: 22,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? color : (future ? Colors.transparent : Pal.grid),
              borderRadius: BorderRadius.circular(4),
            ),
            child: h.counter && c > 0
                ? Text('$c', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white))
                : null,
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: Pal.muted)),
      ]);
}
