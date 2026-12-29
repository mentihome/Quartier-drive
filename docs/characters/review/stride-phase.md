# Schrittphase beim Wechsel des Tempos

Gemeinsame Hauptszene von #21. Links steht e6c2a2d, rechts 5280d48. Beide Durchläufe nutzen ausschliesslich die mitgelieferten Spielfiguren. Die Testkamera fährt mit der ersten Figur auf der Quartierstrasse mit. Die Spielfigur reagiert auf dieselbe Folge aus langsamer Bewegung, Sprint, Richtungswechsel und Stopp. Die Vergleichsdatei ist stumm.

[Film](stride-phase.mp4) · [Zwei Standbilder](stride-phase.jpg)

## Befund

Der Kontaktlöser setzt die rechte Stützphase bei 0 und die linke bei 0,5 an. Beim Überblenden begann die neue Gangart bisher bei 0. Jetzt übernimmt sie die relative Position im alten Zyklus. Die Clipdauer kann sich dabei ändern. Aktionen und harte Schnitte starten weiterhin beim ersten Bild. Die Fahr- und Krabbelprofile bleiben separat.

| Bild im Test | Wechsel | Alte Version, zwei aufeinanderfolgende Phasen | Neue Version, zwei aufeinanderfolgende Phasen |
|---|---|---|---|
| 26 | Gehen zum Rennen | 0,124 → 0 | 0,124 → 0,173 |
| 55 | Rennen zum Gehen | 0,463 → 0 | 0,636 → 0,683 |
| 74 | Gehen zum Rennen | 0,845 → 0 | 0,528 → 0,577 |
| 109 | Rennen zum Gehen | 0,012 → 0 | 0,589 → 0,636 |

Die Phasen nach dem ersten Wechsel sind zwischen den Versionen verschieden, weil die Animation weitergelaufen ist. Die in Abständen von zwölf Bildern protokollierten Weltpositionen stimmen überein. Der Abstand zwischen Anfang und Ende betrug in beiden Fällen 17,00 m. Die Zahl ist keine Messung des Fussrutschens.

## Nachstellen in Godot 4.8 unter Linux

Im Repository mit frischem Testprofil ausführen. Für die zweite Zeile ist ein Bildschirm erforderlich. Als GODOT die Godot-4.8-Binärdatei setzen.

```bash
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game -s tests/stride_phase.gd --quit-after 30
FILM=true XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --path game --audio-driver Dummy --fixed-fps 24 --disable-vsync --disable-render-loop --write-movie /tmp/stride.avi -s "$PWD/tools/characters/stride_reel.gd" --quit-after 420
```

Für den Vorherlauf dasselbe Prüfskript ausserhalb des Projektordners aufheben und beim Basisstand mit absolutem Pfad starten. Der Film zeigt 137 Bilder ab dem ersten Laufbild. Die Regie verwendet eine zusätzliche Kamera ausschliesslich während der Prüfung. Der Test kontrolliert 144 Übergänge über zwölf Rollen und prüft auch den darauffolgenden Animationsschritt. Zusätzlich liefen stride, save_integrity, recovery und tools/characters/check_stride.gd. Die Messung erfolgte mit fester Bildrate auf Linux mit Software-Rendering. Eine Leistungsabnahme auf Android und PC steht aus.
