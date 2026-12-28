# Festwiese und Talblick · #10

Vergleich ab f61cf73 im Entwurf #28. Derselbe Godot-Spielstand mit kleiner Bühne, 19 Uhr, trocken, 51° vertikales Sichtfeld, GL Compatibility auf Hoch unter Mesa llvmpipe. Die Bilder sind unbeschnittene WebP-Kopien direkt aus dem 1280 × 720 grossen Viewport. Die Figuren laufen unabhängig von der Kamera.

| Ort | Vorher | Nachher |
|---|---|---|
| Einfahrt | ![Einfahrt alt](gateBefore.webp) | ![Einfahrt neu](gateAfter.webp) |
| Panorama | ![Hang alt](panoramaBefore.webp) | ![Hang neu](panoramaAfter.webp) |
| Gegenhang | ![Tal alt](valleyBefore.webp) | ![Tal neu](valleyAfter.webp) |
| Glacestand | ![Stand alt](cartBefore.webp) | ![Stand neu](cartAfter.webp) |
| Festbaum | ![Baum alt](groveBefore.webp) | ![Baum neu](groveAfter.webp) |
| Bühnenrampe | ![Netz alt](netBefore.webp) | ![Netz neu](netAfter.webp) |
| Hinter dem Tor | ![Tor alt](pitchBefore.webp) | ![Tor neu](pitchAfter.webp) |

Die Rückseite der Anzeigetafel verdeckt einen Teil der letzten Perspektive. Die zusätzlichen Aufnahmen zeigen den Platz von der Gegenseite und vom Spielfeldrand.

| Spielfeld | Seitenlinie |
|---|---|
| ![Feld](court.webp) | ![Bühne vom Feld aus](touchline.webp) |

| Feuerschale | Hängesessel |
|---|---|
| ![Schale](hearthAfter.webp) | ![Sessel](gardenAfter.webp) |

[30 Sekunden in M01 mit der Spielfigur](weg.mp4) · Der Weg beginnt nach der Abholung in der Garage, führt zur Übergabe am Festbaum und weiter zum Fussballplatz. Die Teststeuerung bewegt die Spielfigur mit den normalen Eingabevektoren. Die Kamera folgt der Figur. 360 Bilder, 640 × 360, 12 feste Bilder pro Sekunde, HUD ausgeblendet, kleines GL-Profil. Die Wiedergabegeschwindigkeit ist kein Leistungsnachweis.

## Vergleich der Runden

1. f0afdff ergänzt die Feld- und Waldstruktur und die Sichtbarkeit der Fenster auf der Gegenseite. Die Formen der entfernten Höfe ausserhalb der Karte sind gestalterische Annahmen. Die Gebäude der bestehenden Karte behalten ihre Grundrisse.
2. ee3ed1d ergänzt eigene Blender-Modelle für die vier Festobjekte. Im ersten Durchgang verdeckte die massive Unterseite des Wagens die Achsen. Die sichtbare Unterkante wurde angehoben, die ursprüngliche Kollisionsbox bleibt erhalten. Die Sitzgruppe steht jetzt abseits der Laufspur einer Figur. Ein Test kontrolliert auch die äusseren Ränder der Möbel am Weg. Die Glut verwendet das vorhandene animierte Kohlematerial. Feuerschale, Hängesessel und Trampolin sind Dekoration ohne neue Spielaktionen oder Kollisionskörper.
3. 1b59f2d fasst entfernte Renderflächen in 128-m-Zellen zusammen. Die Wandkollisionen bleiben auf den ursprünglichen Gebäuden. Die Zahl der Zeichenaufrufe ist an einigen Orten weiterhin höher als zu Beginn. Gemessen wurde je ein Bild bei gleicher Position. Die Zahl der Primitive und die Kosten der transparenten Netze bleiben relevant.

| Blick | Ausgangsstand | Mit Möbeln | Optimiert | Primitive vorher → nachher |
|---|---:|---:|---:|---:|
| Panorama | 872 | 943 | 893 | 1 546 740 → 1 552 791 |
| Einfahrt | 884 | 954 | 890 | 1 454 038 → 1 458 943 |
| Tal | 483 | 524 | 449 | 793 328 → 811 048 |
| Glace | 655 | 690 | 635 | 1 180 188 → 1 185 631 |
| Festbaum | 692 | 738 | 604 | 956 897 → 1 035 993 |
| Trampolin | 477 | 498 | 420 | 590 861 → 574 426 |
| Feld | 755 | 807 | 748 | 1 075 355 → 1 102 728 |

## Forward+ unter Vulkan

Zusätzliche Stichprobe mit Mesa llvmpipe auf Linux. Für die Vorschau wird die Abholung übersprungen.

![Panorama](panoramaPC.webp)

| Wagen | Netz |
|---|---|
| ![Vitrine](cartPC.webp) | ![Netz](netPC.webp) |

## Reproduktion

Mit Godot 4.8 Stable und leeren lokalen Profilen. Keine privaten Inhalte laden. Die reine Blender-Neuerzeugung ist optional.

```sh
blender -b --factory-startup -P tools/model_fete.py
godot --headless --path game --editor --import --quit
export ROW_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- festival
export CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- walk evening stroll full_route portable
```

Für die zusätzlichen Spielfeldansichten nach `festival` die Argumente `preview sideline` ergänzen. Für die PC-Ansichten vor `-s` zusätzlich `--rendering-method forward_plus --rendering-driver vulkan` und hinter `festival` nur `preview` angeben. Das Vergleichsskript für den Ausgangsstand ausserhalb des Projektordners behalten.

![Sitzgruppe unter Vulkan](gardenPC.webp)

## Tests und Grenzen

25 Python-Tests einschliesslich vier synthetischer CityGML-Tests. Godot-Import und Start, world_graphics, world_corridor, save_integrity, lighting, chair_landing für beide Bühnengrössen, grill_choices, grill_reel, stage_reel, derby und check_route sind lokal bestanden. Kein Test auf einem physischen Android-Gerät oder Gaming-PC und keine vollständige Kampagnenabnahme.

Die private Referenzsammlung und der regionale CityGML-Ausschnitt lagen nicht im Arbeitsbereich. Keine Fotos, amtlichen Gebäudedaten oder privaten Zuordnungen wurden übernommen. Der sichtbare Gebäudestand verwendet nach wie vor die zuletzt dokumentierten Grundrisse und geschätzten Dächer.

`tools/inspect_citygml.py` ist eine lokale Vorprüfung für den genehmigten Ausschnitt. Als Eingabe dienen eine GML-Datei oder ein ZIP mit genau einer GML-Datei sowie die private JSON-Datei mit dem ursprünglichen LV95-Zentrum in `east` und `north`. Die Ausgabe muss ausserhalb des Repositories liegen. Das Werkzeug übersetzt explizite 3D-Polygone mit Aussen- und Innenringen nach X Ost, Y Höhe über der vorhandenen Referenzhöhe, Z Süd. Es meldet den medianen Bodenversatz zum Höhenraster. Es löst keine externen Verweise auf, korrigiert keine Höhen und ersetzt keine Spielgebäude. Die Festplatzterrasse wird erst im Spiel berücksichtigt.

Nächster Schritt nach Bereitstellung ist die Prüfung der Objekt- und Flächenzahlen, der Quelle und der Achsen anhand eines Hintergrundgebäudes. Dessen Originaldach lokal mit dem bisherigen Dach vergleichen und nur die passende Renderfläche ersetzen. Die vier Häuser separat gegen die aktuellen Umbauten abgleichen. Weitere sichtbare Schwächen sind die hellen Hallendächer im Tal, die einfachen Stoff- und Polsteroberflächen und die Baumkronen aus der Nähe. Keine Freigabe.
