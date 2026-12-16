# HabitTrack

Habit Tracker im Notizbuch-Stil, gebaut mit Flutter. Alle Daten bleiben auf dem Gerät, es gibt keinen Login und keinen Server.

## Bereiche

- **Heute**: Gewohnheiten abhaken, Gewicht, Ernährung 1–5 als Ampel, Zähler (z. B. Kaffee), Memorable Moment. Mit den Pfeilen auch gestern nachtragen.
- **Monat**: das Notizbuch-Raster mit Tagen als Zeilen und Gewohnheiten als Spalten. Kästchen antippen zum Abhaken, bei Zählern lange drücken zum Zurücksetzen.
- **Rückblick**: Erfüllung, längste Serie, Gewichtsverlauf, Ernährung, Quote pro Gewohnheit, Momente des Monats.
- **Gewohnheiten bearbeiten**: über das Regler-Symbol oben rechts auf „Heute“.

## APK bauen

Jeder Push startet den Workflow „Build APK“ unter *Actions*. Die fertige `HabitTrack.apk` liegt danach unter *Releases → HabitTrack – neueste Version*.

Die App wird mit einem festen Testschlüssel (`android-keys/debug.keystore`) signiert, damit Updates sich über die alte Version installieren lassen und die Daten erhalten bleiben. Für den Play Store braucht es einen eigenen, geheimen Schlüssel.
