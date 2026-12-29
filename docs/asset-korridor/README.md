# Vier Häuser am Quartierweg · #10

Die Vergleichsbilder zeigen den gemeinsamen Stand ffa01d9 und 5a09b2c. Godot 4.8 Stable, GL Compatibility auf Hoch, 1280 × 720, 19 Uhr, trocken. Die Kameras sind fest. Die Figuren bewegen sich frei. Die vier Paare sind WebP-Kopien aus der Hauptszene.

| Blick | Vorher | Nachher | Zeichenaufrufe | Primitive |
|---|---|---|---|---|
| Hang | ![Hang alt](panoramaBefore.webp) | ![Hang neu](panoramaAfter.webp) | 793 → 800 | 1 498 129 → 1 488 608 |
| Haus 2 | ![2 alt](secondBefore.webp) | ![2 neu](secondAfter.webp) | 560 → 529 | 1 192 936 → 1 111 187 |
| Haus 4 | ![4 alt](fourthBefore.webp) | ![4 neu](fourthAfter.webp) | 333 → 324 | 554 098 → 487 649 |
| Strasse | ![Weg alt](laneBefore.webp) | ![Weg neu](laneAfter.webp) | 698 → 690 | 1 739 002 → 1 693 685 |

[Beide Spielläufe nebeneinander](weg.mp4) zeigen M01 ab der Abholung an der Garage. Links ist der Ausgangsstand, rechts der neue Stand. Die Eingaben sind automatisiert. Das kleine GL-Profil läuft bei festem Zeitschritt, 12 Bilder pro Sekunde und 640 × 360 je Lauf. Messungen einzelner Frames auf Mesa llvmpipe erlauben keine Aussage zur Bildrate auf Android oder PC.

## Gartenrand

![Blick auf die neuen Steinmodelle](lawnAfter.webp)

Die erste Kamera für diese Detailansicht stand in einer Baumkrone. Das Bild oben hat daher einen eigenen Standort und ist vom Vorher-Nachher-Vergleich ausgenommen.

## Herkunft und Reproduktion

- Die bestehende Blender-Datei wird mit `blender -b --factory-startup -P tools/model_home.py` aus dem Projektstamm erzeugt. Die vier Grundrisse bleiben erhalten. Haus 2 erhält eine Holzgalerie, Haus 4 eine gestreifte Markise. Die bisherigen Wandkollisionen reagieren jetzt bei allen vier Häusern beidseitig. Die Ergänzungen am Balkon sind rein visuell.
- [Terrain3D](https://github.com/TokisanGames/Terrain3D) auf Revision `2d1bf6272afee3fc11f05051eb8289544d6cf922` lokal auschecken und `blender -b --factory-startup -P tools/stone_assets.py -- /pfad/zu/Terrain3D` ausführen. Das Skript prüft die Hashes der drei Rock-GLBs und der beiden gepackten Rock023-Karten, richtet die Ursprünge aus und behält UVs bei. Godot bindet Albedo, Normalen und Rauheit ein. Die drei Varianten besitzen 248, 290 und 246 Dreiecke vor den Import-Detailstufen.
- Die erste Aufnahme zeigte regelmässige Kegel im Wald. Die zweite Runde ersetzt sie durch zwei in Blender gerenderte Nadelbaumvarianten aus EZ Tree mit je sechs Dreiecken pro Fernbaum. Sie folgen dem bisherigen Gelände. Für Nahaufnahmen sind weiterhin voll modellierte Nadelbäume erforderlich. [Anleitung und Lizenzen](../../game/world/oak/SOURCES.md) und [Prüfsummen](../../ASSET_REGISTRY.json).
- Import mit `godot --headless --path game --editor --import --quit`. Für beide Revisionen dasselbe Aufnahmeskript ausserhalb des Spielverzeichnisses nutzen. Ohne private Profile starten.

```sh
export ROW_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- views
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_row.gd" -- walk
```

## Offene Punkte

Die Netzwerkregel blockierte die offiziellen Downloads von Poly Haven, ambientCG und swisstopo. Die konkret gewünschten Poly-Haven-Modelle und Materialien, Grass004, RoofingTiles012A, die regionale CityGML-Kachel und feinere Höhenwerte fehlen. Rock023 stammt aus der unabhängig lizenzierten Terrain3D-Demo. Im Hintergrund fallen weiterhin vereinfachte Nachbargebäude und runde Laubbaumgruppen auf. Als Nächstes die Dach- und Wandanschlüsse der benachbarten Gebäude gegen die genehmigte Kachel prüfen und die Nahvegetation mit echten Zweigmodellen vergleichen. Keine visuelle oder technische Freigabe.

## Lokale Tests

21 Python-Tests, Headless-Import und Start mit Godot 4.8, `world_graphics`, `save_integrity`, `lighting`, `world_corridor`, `conversation`, `chair_landing` mit kleiner und grosser Bühne und `tools/check_route.sh` bestanden. Geprüft wurden unter anderem vier Türzugänge, Wald- und Materialressourcen, Gesprächskamera, Bühnenrampe und alle 968 Strassensegmente. Kein kompletter Durchlauf aller Missionen.

## Forward+ auf Vulkan

| Hang | Galerie |
|---|---|
| ![Hang](panoramaPC.webp) | ![Haus 2](secondPC.webp) |

Zusätzlicher Start mit `--rendering-method forward_plus --rendering-driver vulkan` vor `-s` und `-- preview` am Ende. Diese Stichprobe überspringt die Abholung und nutzt den Startzustand der Figuren. Die vier Vergleichspaare oben verwenden dagegen durchgehend GL Compatibility. Die anschliessend übernommene Änderung e9d4f79 von #21 entfernt das Android-spezifische Lichtlimit. Eine Prüfung auf Android steht aus.
