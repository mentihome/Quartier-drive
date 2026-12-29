# Handschlag nach dem Heimderby

[Godot-Vergleich in Spielgeschwindigkeit](vergleich.mp4) · [Aufnahme](../../../tools/wing-proof/handshake_reel.gd) · [Spieltest mit allen sechs Rollen](../../../game/tests/derby_roles.gd)

![Zwei Bilder der Spielkamera bei derselben Textzeile. Rechts ist der Handschlag sichtbar.](kontakt.jpg)

In C04 haben sich die beiden rechten Hände auch dann getroffen, wenn der linke Unterarm der Kapitänin die Geste in der Spielkamera verdeckte. Auf der ersten Einstellung spricht nun die Spielfigur «Guet gspielt!». Die Kapitänin lächelt und übernimmt mit dem Gegenschuss den nächsten Satz. Die Reihenfolge der Untertitel, Kamerabewegung, Auszahlung und Übergabe an M07 bleiben gleich. Die Begrüssung nach dem freien Spiel ist davon unabhängig.

## Was der Vergleich zeigt

Links läuft eeb4cf2, rechts die geänderte Sprechfolge. Öffentliche Modelle, Rolle 0, gleicher Abend, GL Compatibility auf Stufe 0. Der Test startet C04 mit einem synthetischen Profil direkt. In beiden Aufnahmen ist derselbe mittige Bildausschnitt zu sehen. 98 Bilder je Seite aus einer laufenden Godot-Szene, 24 Bilder pro Spielsekunde, ohne Ton. Die Aufnahmen messen keine Geräteleistung.

## Prüfungen

Der Test startet das Derby mit jeder der sechs Rollen, wechselt im Spiel, bricht ab und tritt erneut an. Nach drei Toren kontrolliert er die Einstellungen, die Rückgabe der Kamera und nach dem Neustart die ursprüngliche Spielfigur, M07 und 125 QF. Zusätzlich zur Distanz der Handflächen im Raum misst er bei 3,40, 3,55 und 4,70 Sekunden im Kamerabild den Abstand der Mitte des Handschlags zum freien Unterarm und Mittelfinger. Die Mindestdistanz beträgt drei Prozent der Bildhöhe.

- Der neue Test erkennt die alte Überdeckung bei 3,4 Sekunden. Mit der neuen Sprechfolge wurden die sechs Rollen bei 15, 30 und 60 simulierten Bildern pro Sekunde durchgespielt.
- In der separaten Kamerastichprobe mit 30 Bildern pro Spielsekunde betrug der kleinste projizierte Abstand bei 720 Pixeln Bildhöhe vorher 0,43 und danach 28,96 Pixel. Gemessen an 270 Zeitpunkten über sechs Rollen zwischen 3,35 und 4,85 Sekunden. Die Prüfung entlang der Gelenke erfasst keine vollständigen Oberflächen. Die genaue Fingerbeugung, neue Modelle und physische Geräte bleiben offen.

## Nachstellen

Für beide Stände denselben absoluten Skriptpfad und je ein leeres Daten- und Bildverzeichnis verwenden. Öffentlicher Checkout, Godot 4.8 und eine grafische Linux-Sitzung. Für den Rollentest die Bildrate durch 30 oder 60 ersetzen, um die beiden weiteren Läufe zu prüfen.

```bash
XDG_DATA_HOME="$(mktemp -d)" NEIGHBORS_FRAMES="$(mktemp -d)" "$GODOT" --path game --display-driver x11 --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync --fixed-fps 24 --audio-driver Dummy -s "$PWD/tools/wing-proof/handshake_reel.gd" --quit-after 310
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 15 -s tests/derby_roles.gd --quit-after 12000
```
