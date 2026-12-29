# Hortensien und Abendlicht am Festbaum

[Spielaufnahme](bluetenweg.mp4) · [Eiche](eiche2.webp) · [Bühne](buehne2.webp) · [Platz](platz2.webp) · [Eiche Profil 0](eiche0.webp) · [Bühne Profil 0](buehne0.webp)

Oben steht 3533ab9, unten 1dccd53. Ausschnitt der M15-Schulterkamera um 19 Uhr zwischen Grill und Feuerschale.

![Blüten vor und nach dem Modellwechsel](blueten.webp)

Die eigene Blender-Geometrie fasst 46 Blütchen, Stiele und sechs gefaltete Blätter pro Kopf in einer Oberfläche zusammen. 195 Instanzen nutzen dasselbe Modell. Profil 0 behält die einfache Geometrie und den angepassten Farbton. [Modellnachweis](../../../../game/world/oak/SOURCES.md)

Bei der ersten Integration wurde das Pflanzenmaterial durch die Initialisierung der Baumaterialien überschrieben. Die Materialzuweisung erfolgt jetzt danach. Der Test kontrolliert die UV-Bereiche und den Wechsel von Mesh und Material. Beim zweiten Vergleich wirkten die Blätter über der Lichterkette zu gelb. Im letzten Durchlauf wurde die Aufhellung reduziert. Die Pflastersteine haben weniger starke Helligkeitssprünge.

## Vergleich aus Godot 4.8

Alle acht protokollierten Kamera- und Spielerpositionen stimmen überein. GL Compatibility auf Linux, Mesa llvmpipe. Einzelbilder mit 1280 × 720 je Seite. Profil 0 ist eine Simulation auf Linux. Die Aufnahmen belegen keine Bildrate auf einem physischen Android-Gerät oder Spiele-PC.

| Ansicht | Profil | Zeichenaufrufe vorher → nachher | Primitive vorher → nachher |
|---|---|---|---|
| Festbaum | 2 | 955 → 947 | 1 992 740 → 1 994 516 |
| Bühne | 2 | 711 → 703 | 1 184 843 → 1 192 635 |
| Festbaum | 0 | 476 → 476 | 607 612 → 607 612 |
| Bühne | 0 | 392 → 393 | 382 436 → 382 668 |

Die feinen Blüten werfen keine eigenen Schatten. Die Sträucher darunter liefern den Schattenwurf. Offen bleiben die im Gegenlicht teilweise flach wirkenden Blattflächen oben links, die Übergänge der Rasenbüschel sowie die Leistung auf Zielgeräten.

## Prüfung

29 Python-Tests, Import und Start, world_graphics mit aktivem Renderer und headless sowie festival_zone bestanden. Im Verlauf der Runde bestanden die 46 Anläufe, stage_saves mit beiden Bühnen, Rollstuhlweg, world_corridor und save_integrity. Die letzten Anpassungen betreffen das Laublicht, den Namen einer lokalen Variable und die Aufnahme.

Die Vergleichsbilder entstehen mit dem [bestehenden Kameratest](../README.md). Für den kurzen, stummen Spielausschnitt mit öffentlicher Spielfigur am Festbaum in M15 wird der virtuelle Stick automatisch angesteuert. Der Clip verwendet 15 feste Aufnahmebilder pro Sekunde.

```sh
export WALK_SHOTS="$(mktemp -d)" XDG_DATA_HOME="$(mktemp -d)"
godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 960x540 --fixed-fps 15 -s ../tools/flower_walk.gd --quit-after 190
ffmpeg -framerate 15 -i "$WALK_SHOTS/%04d.jpg" -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart bluetenweg.mp4
```
