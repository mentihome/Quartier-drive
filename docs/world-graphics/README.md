# Frühere Abnahme bei da79ca2 · [Aktuelle Aufnahmen](../summer-review/README.md)

Godot 4.8 Stable, GL Compatibility, Linux, Mesa llvmpipe. Fiktive Spielfiguren der gemeinsamen Basis. © OpenStreetMap contributors (ODbL) und © swisstopo, [Lizenz und Kartendaten](../../game/world/DATA-LICENSE.md).

## Aufnahmen

Die Bilder stammen aus der Hauptszene bei da79ca2, 1280 × 720, als WebP komprimiert. Die Testkamera blendet die Bedienoberfläche aus. Die Aufnahmen zeigen den Zustand nach der Toraktion in M03. Die Bühne folgt dem bestehenden Bauentscheid in M12.

| Motiv | Morgen | Abend | Nacht |
|---|---|---|---|
| Garagen | ![Morgen](entrance-570.webp) | ![Abend](entrance-1150.webp) | ![Nacht](entrance-1280.webp) |
| Baum und Festplatz | ![Morgen](tree-570.webp) | ![Abend](tree-1150.webp) | ![Nacht](tree-1280.webp) |
| Fussballplatz | ![Morgen](pitch-570.webp) | ![Abend](pitch-1150.webp) | ![Nacht](pitch-1280.webp) |

- [C00, erste Kamerafahrt, 6 Sekunden](C00.mp4)
- [Trikotkiste zur Übergabe bringen, 20 Sekunden](Trikotkiste.mp4)

Beide Clips sind direkte, stumme Aufzeichnungen bei 800 × 450 und festem Takt von 12 Bildern/s. Sie entstanden während der Arbeit an 20ba4e2 vor der abschliessenden Bankverschiebung am Platz und der Bündelung der Strassen. Im zweiten Clip läuft dieselbe Figur nach dem Garagenbesuch mit der Kiste zum Baum. Die Bewegungsvektoren werden automatisiert eingegeben. Der Aufnahmetakt sagt nichts über die Hardware-Bildrate aus.

## Reproduktion

Nach dem Import auf einem Rechner mit grafischer Ausgabe im Repository-Stamm ausführen. Für jeden Lauf ein leeres Profil benutzen. Das Ausgabeverzeichnis muss bestehen. Die Bilder, Videos und Protokolle liegen ausserhalb von game/ und werden nicht als Spielressourcen ausgeliefert.

```sh
export CORRIDOR_CAPTURE=$(mktemp -d)
for mode in views intro walk profile; do
  size=800x450
  if [ "$mode" = views ]; then size=1280x720; fi
  XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution "$size" -s "$PWD/tools/capture_corridor.gd" -- "$mode" || exit 1
done
ffmpeg -framerate 12 -i "$CORRIDOR_CAPTURE/walk-%03d.png" -c:v libx264 -pix_fmt yuv420p "$CORRIDOR_CAPTURE/walk.mp4"
```

## Messung

Einzelbild am gleichen Punkt der C00-Kurve (70 %) nach fünf Renderdurchläufen, 800 × 450. Godot zählt die Zeichenaufrufe der gesamten Szene. Die Sichtweiten der Grasgruppen betragen nominal 17,6 / 32 / 48 m, die Reichweite der Sonnenschatten aus / 58 / 105 m.

| Profil | Zeichenaufrufe vor Bündelung | danach | Primitive danach |
|---|---:|---:|---:|
| Sparmodus | 1033 | 650 | 362161 |
| Standard | 1412 | 1023 | 1180474 |
| Hoch | 1504 | 1073 | 1220216 |

Die 17 Abschnitte des Fusswegs erhalten die verbreiterte Fahrbahn. Die übrigen 989 Strassenabschnitte liegen in 84 räumlichen Gruppen. Die Messung betrifft die Anzahl der Zeichenaufrufe, keine Laufzeitgarantie. [Messprotokoll](profile.txt)

## Tests und Grenzen

[Protokoll der Tests](tests.txt). world_corridor startet an der M01-Garagenaufgabe, verwendet die normale Türaktion, holt die Kiste, trägt sie zum Baum und legt sie ab. Der Test setzt gezielt die Schritte für M03 und M12, betätigt die jeweiligen Aktionen und lädt nach jedem Bau die Hauptszene aus dem gespeicherten Stand neu. Der Weg bis zum Platz und zurück zur Bühne erfolgt über die Spielsteuerung. Die Kamera wird an je 401 Punkten gegen feste Hindernisse geprüft. 96 Stichproben prüfen den Bewegungsbereich von child0, zusätzlich die Lage der Bänke und Tische.

Offen bleiben die vollständige Filmregie mit Eingabeübergabe (#8/#11), die visuelle Abnahme mit vollständigem Figurenbestand (#9), Langzeittests, Bildzeit-Perzentile, CPU/GPU-Last und Speicher auf echtem Android-Gerät und Hardware-PC. Die Laufroute trifft keine Aussage über alle Nebenwege oder über Barrierefreiheit jeder Hanglage. Der entfernte Horizont bleibt eine gestalterische Annäherung.
