import 'package:flutter/material.dart';

/// Farben im Notizbuch-Stil.
class Pal {
  static const paper = Color(0xFFF7F4EE);
  static const ink = Color(0xFF1C1B19);
  static const muted = Color(0xFF6B665C);
  static const line = Color(0xFFE2DBCD);
  static const grid = Color(0xFFE6E0D4);
  static const accent = Color(0xFF2B4FD8);
  static const amber = Color(0xFFB07A1E);
}

/// Ampel für die Ernährung 1–5.
class Amp {
  const Amp(this.color, this.text, this.bg, this.onColor, this.label);

  final Color color, text, bg, onColor;
  final String label;

  static const _labels = ['', 'Sehr ungesund', 'Ungesund', 'Geht so', 'Gesund', 'Sehr gesund'];

  static Amp of(int v) {
    final l = _labels[v.clamp(1, 5)];
    if (v <= 2) return Amp(const Color(0xFFC8372D), const Color(0xFFA42A22), const Color(0xFFFBE6E3), Colors.white, l);
    if (v == 3) return Amp(const Color(0xFFE8B10A), const Color(0xFF7A5A00), const Color(0xFFFFF5D1), Pal.ink, l);
    return Amp(const Color(0xFF2E8B57), const Color(0xFF226B43), const Color(0xFFE2F2E8), Colors.white, l);
  }
}

const weekdaysDe = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
const monthsDe = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni',
  'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember',
];

String fmtNum(double v, [int digits = 1]) => v.toStringAsFixed(digits).replaceAll('.', ',');

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Text(text.toUpperCase(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1, color: Pal.muted)),
      );
}

class PaperCard extends StatelessWidget {
  const PaperCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.border});

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? border;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border ?? Pal.line, width: border == null ? 1 : 1.5),
        ),
        child: child,
      );
}

/// Kopfzeile mit Pfeilen zum Blättern (Tag oder Monat).
class PagerHeader extends StatelessWidget {
  const PagerHeader({super.key, required this.small, required this.title, required this.onPrev, this.onNext, this.handwritten = false});

  final String small, title;
  final VoidCallback onPrev;
  final VoidCallback? onNext;
  final bool handwritten;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(small, style: const TextStyle(fontSize: 13, color: Pal.muted, fontWeight: FontWeight.w500)),
              Text(title,
                  style: TextStyle(
                      fontSize: handwritten ? 30 : 28,
                      fontWeight: FontWeight.w700,
                      fontStyle: handwritten ? FontStyle.italic : FontStyle.normal,
                      color: Pal.ink)),
            ]),
          ),
          IconButton.outlined(onPressed: onPrev, icon: const Icon(Icons.chevron_left), tooltip: 'Zurück'),
          const SizedBox(width: 4),
          IconButton.outlined(onPressed: onNext, icon: const Icon(Icons.chevron_right), tooltip: 'Weiter'),
        ],
      );
}
