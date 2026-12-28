# Quartiereingang und Strasse · #10

Die Hauptszene läuft in Godot 4.8 Stable mit GL Compatibility und Mesa llvmpipe. Die Bilder zeigen jeweils den ganzen Frame in 1280 × 720, als WebP komprimiert. Gleiches Sichtfeld von 49°, dieselben fünf festen Kameras, Stufe Hoch, trockenes Wetter. Der Spielstand für die Bilder ist vorbereitet (Schritt 20, kleine Bühne, HUD ausgeblendet). Die Startkamera C00 im Spiel fährt vom Eingang zur Festwiese. Sie bewegt sich unabhängig von den festen Vergleichskameras.

| Ansicht | Vorher · bd488de | Nachher |
|---|---|---|
| Einfahrt um 19 Uhr | ![Einfahrt vorher](pre-gate-1140.webp) | ![Einfahrt nachher](finalP-gate-1140.webp) |
| Garten und Vordächer | ![Strasse vorher](pre-garden-1140.webp) | ![Strasse nachher](finalP-garden-1140.webp) |
| Hang | ![Hang vorher](pre-slope-1140.webp) | ![Hang nachher](finalP-slope-1140.webp) |
| Häuserzeile | ![Häuser vorher](pre-ridge-1140.webp) | ![Häuser nachher](finalP-ridge-1140.webp) |
| Festwiese | ![Festwiese vorher](pre-picnic-1140.webp) | ![Festwiese nachher](finalP-picnic-1140.webp) |
| Einfahrt um 9.30 Uhr | ![Tag vorher](pre-gate-570.webp) | ![Tag nachher](finalP-gate-570.webp) |
| Einfahrt um 21.20 Uhr | ![Nacht vorher](pre-gate-1280.webp) | ![Nacht nachher](finalP-gate-1280.webp) |

## Grenzen des Vergleichs

Die Eingangsperspektive zeigt auch die kartierten Gebäude rechts der Strasse und deren Zufahrt. Von hier aus verdecken sie Teile des Festgeländes. Die Gelände- und Gebäudegrundlage bleibt unverändert. Veranden, Dachaufbau, Bepflanzung, Fahrzeuge und Sonnenlauf sind gestalterische Annäherungen. Für einen amtlichen Formvergleich fehlen lokal die CityGML-Daten. Fassaden und Baumkronen wiederholen sich noch sichtbar. Die beiden kompakten Fahrzeuge besitzen einfache Kollisionskörper. Die letzte Parkbucht bleibt für M01 frei. Die neue Vegetation und die Veranden sind Dekoration.

© OpenStreetMap contributors (ODbL) und © swisstopo. [Quellen und Lizenzen](../../game/world/DATA-LICENSE.md). Neue Geometrie aus eigenem Code, keine privaten Referenzdateien oder externen Fahrzeugmodelle.

## Wiederholen

Aus dem Projektstamm mit leerem Profil und einem leeren Ausgabeordner starten. Dasselbe aktuelle Skript für beide Revisionen ausserhalb des Checkouts unter $REVIEW bereitstellen. Vorher mit Godot 4.8 importieren.

```sh
godot --headless --path game --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$VIEWS" godot --path game --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 -s "$REVIEW" -- panorama
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$WALK" godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 800x450 -s "$PWD/tools/capture_corridor.gd" -- walk evening
```

[Vergleichsskript](../../tools/terrace_review.gd) · [Missionsweg](../../tools/capture_corridor.gd). Für Tageslicht den Parameter `evening` weglassen. Die lokalen Videos bei a4a6983 verwenden zusätzlich `cast` und zwölf synthetische [Testfiguren](../summer-review/README.md) im separaten Profil. Die Spielfigur holt das Material in M01. Die Aufnahme beginnt nach Verlassen der Garage. Das Testskript steuert die Figur mit Bewegungseingaben und aktiviert den Sprint. Die UI ist ausgeblendet. 12 Bilder pro Sekunde sind das Aufnahmeformat und keine Leistungsmessung.

## Rendering-Aufwand

Einzelbild am Eingang um 19 Uhr im vollständigen 15-Bilder-Lauf. Die Zähler umfassen alle Renderdurchgänge und können von Lauf zu Lauf leicht variieren.

| Revision | Zeichenaufrufe | Primitive |
|---|---:|---:|
| bd488de | 1’295 | 1’254’344 |
| a4a6983 mit neuer Ausstattung | 1’702 | 1’956’740 |
| 94ef81e mit kürzerer Detail- und Schattendistanz | 1’496 | 1’437’727 |

Die Nachher-Bilder zeigen 94ef81e. Der Aufwand liegt weiter über dem alten Stand. Beim Wechsel der Sichtweite können Details sichtbar umspringen. Tests auf einem Android-Gerät und einer PC-Grafikkarte stehen aus.
