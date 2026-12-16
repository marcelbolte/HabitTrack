import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Eine Gewohnheit (Spalte im Notizbuch).
class Habit {
  Habit({required this.id, required this.name, this.tracked = false, this.counter = false});

  final String id;
  String name;

  /// "Nur zählen": kein Ziel, zählt nicht in die Erfüllungsquote (z. B. Kaffee, Sauna).
  bool tracked;

  /// Anzahl statt Haken (z. B. Tassen Kaffee).
  bool counter;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'tracked': tracked, 'counter': counter};

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        name: j['name'] as String,
        tracked: j['tracked'] as bool? ?? false,
        counter: j['counter'] as bool? ?? false,
      );
}

/// Ein Tag (Zeile im Notizbuch).
class DayEntry {
  DayEntry();

  final Set<String> done = {};
  final Map<String, int> counts = {};
  double? weight;
  int? food; // 1 = sehr ungesund … 5 = sehr gesund
  String moment = '';

  bool get isEmpty => done.isEmpty && counts.isEmpty && weight == null && food == null && moment.isEmpty;

  Map<String, dynamic> toJson() => {
        'done': done.toList(),
        'counts': counts,
        if (weight != null) 'weight': weight,
        if (food != null) 'food': food,
        if (moment.isNotEmpty) 'moment': moment,
      };

  factory DayEntry.fromJson(Map<String, dynamic> j) {
    final e = DayEntry();
    e.done.addAll((j['done'] as List? ?? const []).cast<String>());
    (j['counts'] as Map? ?? const {}).forEach((k, v) => e.counts[k as String] = (v as num).toInt());
    e.weight = (j['weight'] as num?)?.toDouble();
    e.food = (j['food'] as num?)?.toInt();
    e.moment = j['moment'] as String? ?? '';
    return e;
  }
}

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Hält alle Daten und speichert sie lokal auf dem Gerät.
class Store extends ChangeNotifier {
  Store._(this._prefs);

  final SharedPreferences _prefs;
  final List<Habit> habits = [];
  final Map<String, DayEntry> _days = {};

  static const _kHabits = 'habits_v1';
  static const _kDays = 'days_v1';

  static Future<Store> load() async {
    final prefs = await SharedPreferences.getInstance();
    final s = Store._(prefs);
    final h = prefs.getString(_kHabits);
    if (h == null) {
      s.habits.addAll(_defaults());
    } else {
      s.habits.addAll((jsonDecode(h) as List).map((e) => Habit.fromJson(e as Map<String, dynamic>)));
    }
    final d = prefs.getString(_kDays);
    if (d != null) {
      (jsonDecode(d) as Map<String, dynamic>)
          .forEach((k, v) => s._days[k] = DayEntry.fromJson(v as Map<String, dynamic>));
    }
    return s;
  }

  static List<Habit> _defaults() => [
        Habit(id: 'kalt', name: 'Kalt duschen'),
        Habit(id: 'training', name: 'Training'),
        Habit(id: 'dehnen', name: 'Dehnen'),
        Habit(id: 'handy', name: 'Erste Stunde ohne Handy'),
        Habit(id: 'meditation', name: 'Meditation'),
        Habit(id: 'lesen', name: '5 Seiten lesen'),
        Habit(id: 'zahnseide', name: 'Zahnseide'),
        Habit(id: 'journal', name: 'Journal'),
        Habit(id: 'kaffee', name: 'Kaffee', tracked: true, counter: true),
        Habit(id: 'sauna', name: 'Sauna', tracked: true),
      ];

  List<Habit> get goals => habits.where((h) => !h.tracked).toList();
  List<Habit> get trackedOnly => habits.where((h) => h.tracked).toList();

  DayEntry? peek(DateTime d) => _days[dayKey(d)];
  DayEntry _edit(DateTime d) => _days.putIfAbsent(dayKey(d), DayEntry.new);

  Future<void> _save() async {
    _days.removeWhere((_, v) => v.isEmpty);
    notifyListeners();
    await _prefs.setString(_kHabits, jsonEncode(habits.map((h) => h.toJson()).toList()));
    await _prefs.setString(_kDays, jsonEncode(_days.map((k, v) => MapEntry(k, v.toJson()))));
  }

  bool isDone(DateTime d, Habit h) {
    final e = peek(d);
    if (e == null) return false;
    return h.counter ? (e.counts[h.id] ?? 0) > 0 : e.done.contains(h.id);
  }

  int count(DateTime d, Habit h) => peek(d)?.counts[h.id] ?? 0;

  void toggle(DateTime d, Habit h) {
    final e = _edit(d);
    if (!e.done.remove(h.id)) e.done.add(h.id);
    _save();
  }

  void setCount(DateTime d, Habit h, int n) {
    final e = _edit(d);
    if (n <= 0) {
      e.counts.remove(h.id);
    } else {
      e.counts[h.id] = n;
    }
    _save();
  }

  void setWeight(DateTime d, double? w) {
    _edit(d).weight = w;
    _save();
  }

  void setFood(DateTime d, int? f) {
    _edit(d).food = f;
    _save();
  }

  void setMoment(DateTime d, String m) {
    _edit(d).moment = m.trim();
    _save();
  }

  /// Tage in Folge bis einschließlich [d]. Ist [d] noch offen, zählt die Serie bis gestern.
  int streak(Habit h, DateTime d) {
    var day = dayOnly(d);
    if (!isDone(day, h)) day = day.subtract(const Duration(days: 1));
    var n = 0;
    while (isDone(day, h) && n < 3650) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  void addHabit(String name, {bool tracked = false, bool counter = false}) {
    final id = 'h${DateTime.now().microsecondsSinceEpoch}';
    habits.add(Habit(id: id, name: name, tracked: tracked, counter: counter));
    _save();
  }

  void updateHabit(Habit h, {String? name, bool? tracked, bool? counter}) {
    if (name != null) h.name = name;
    if (tracked != null) h.tracked = tracked;
    if (counter != null) h.counter = counter;
    _save();
  }

  void removeHabit(Habit h) {
    habits.remove(h);
    _save();
  }

  void moveHabit(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;
    habits.insert(newIndex, habits.removeAt(oldIndex));
    _save();
  }
}
