# Haus 1 und Werkstatt · #10

Vergleich der bestehenden Hauptszene auf Basis von #21 bei 8222976 und dem optimierten Modell in f1ea40b. Godot 4.8 Stable, GL Compatibility auf Hoch, 1280 × 720, vertikales Sichtfeld 49°, unbeschnittene WebP-Kopien aus dem Viewport. Kleine Bühne, trockenes Wetter, generische Figuren, HUD ausgeblendet. Für die Standbilder stehen die Kameras fest. Kamera und Uhrzeit stimmen in allen 18 lokalen Paaren überein. Die NPCs können unterschiedliche Positionen einnehmen.

| Blick | Vorher | Nachher |
|---|---|---|
| Haus 3, 19 Uhr | ![Zuvor](Before-home-1140.webp) | ![Werkstatt](After-home-1140.webp) |
| Terrasse, 9.30 Uhr | ![Zuvor](Before-porch-570.webp) | ![Eingang](After-porch-570.webp) |
| Giebel, 9.30 Uhr | ![Zuvor](Before-eaves-570.webp) | ![Ortgang](After-eaves-570.webp) |
| Haus 1, 19 Uhr | ![Zuvor](Before-street-1140.webp) | ![Gaube](After-street-1140.webp) |
| Einfahrt, 19 Uhr | ![Zuvor](Before-gate-1140.webp) | ![Überblick](After-gate-1140.webp) |
| Haus 3, 21.20 Uhr | ![Zuvor](Before-home-1280.webp) | ![Nacht](After-home-1280.webp) |

## Beobachtungen und Korrekturen

1. Beim ersten Export stand die Rückseite im Vorgarten. Der Blender-Export spiegelt die Tiefenachse und kehrt die Flächenreihenfolge um. Die Tür liegt wieder am vorderen Grundrisssegment.
2. An der Terrasse ragte Gras durch die Dielen. Die Bepflanzung spart die Deckflächen aus. Fenster haben eigene UVs mit winkelabhängiger Spiegelung und zurückversetzter Stoffschicht. Der Blick durch die Scheiben ist eine Shader-Annäherung. Die bisherigen bespielbaren Innenräume bleiben erhalten.
3. Der Strahltest erkannte die Aussenwand nur aus dem Inneren. Die beiden ursprünglichen Trimeshes haben jetzt beidseitige Kollisionen. Die letzten Meter ab dem Interaktionspunkt und die Position der Wand werden separat geprüft.
4. Die runden Dachziegel besitzen nur die sichtbaren Flächen. Ziegellagen und Lamellen entfallen auf Klein. Die geschlossene Dachhaut bleibt in jeder Stufe bestehen.

5. Der erste vollständige Blender-Export ad6df43 erhöhte den Aufwand im Nahbereich. Schmale Sprossen und Giebelbretter sind in f1ea40b ohne doppelte Fasen modelliert. Die sichtbaren Ziegellagen werfen keine zusätzlichen Schatten auf die darunterliegende Dachhaut. Das GLB umfasst jetzt 31’085 statt 64’717 Dreiecke vor der Godot-LOD-Erzeugung und 1’681’732 statt 3’490’600 Bytes.

## Aufwand in der Abendaufnahme

| Kamera | Aufrufe Basis → erster Export → optimiert | Primitive Basis → erster Export → optimiert |
|---|---:|---:|
| Eingang | 895 → 862 → 861 | 1’479’949 → 1’595’566 → 1’491’222 |
| Strasse | 775 → 742 → 737 | 1’868’396 → 2’013’755 → 1’850’379 |
| Haus 3 | 566 → 518 → 514 | 1’220’294 → 1’303’013 → 1’191’845 |
| Terrasse | 518 → 481 → 472 | 888’874 → 1’086’456 → 859’049 |

Mesa llvmpipe, einschliesslich Schatten und weiterer Durchgänge. Am Eingang verbleiben rund 0,8 % mehr Primitive gegenüber der Basis. An den drei übrigen Blickpunkten sinken beide Zähler. Die Zielwerte 1080p60 auf PC und 30 Bilder/s auf Android sind auf Hardware zu prüfen. Für die Bildrate fehlen noch Gerätewerte für Schatten, Transparenz und Vegetation.

## Reproduktion

Von der Projektwurzel auf Linux mit Godot 4.8. Für den Vergleich das neue Aufnahmeskript auch mit dem alten Spielstand verwenden. Jedes Verzeichnis muss leer sein.

```sh
godot --headless --path game --editor --import --quit
export CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 --disable-vsync -s "$PWD/tools/terrace_review.gd" -- panorama homes stationary
export CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 800x450 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- walk evening stroll full_route portable
```

## Herkunft

[Blender-Generator](../../tools/model_home.py), Blender 4.3.2, `blender -b -P tools/model_home.py`. Eigenes GLB und eigene [Materialkarten](../../tools/world_surfaces.py) für Putz, Holz, Ziegel und Gesteinskörnung. Der bestehende Boden nutzt [ambientCG Ground037](../../game/world/oak/SOURCES.md). Grundrisse und Wege © OpenStreetMap contributors, ODbL. Höhenmodell © swisstopo. [Kartennachweis](../../game/world/DATA-LICENSE.md). Die Masse basieren auf den Grundrissen im Spiel. Kein amtlicher CityGML-Import, keine privaten Fotos.

Die Häuser 2 und 4 und die angebauten Nachbargebäude haben noch die bisherigen Fassaden. Keine visuelle Freigabe. Nächste Prüfung am Übergang zum Bestand und an den Dachanschlüssen. Die Figurenbewegung und die Stadt im Hintergrund bleiben erkennbar vereinfacht.

## Profile der optimierten Fassung

| Standort | Forward+ Hoch | GL Compatibility Klein |
|---|---|---|
| Querstrasse | ![PC](leanHigh-home.webp) | ![Klein](leanSmall-home.webp) |
| Haus 1 | ![PC](leanHigh-street.webp) | ![Klein](leanSmall-street.webp) |

Für diese Stichprobe im ersten Aufnahmebefehl nach `stationary` zusätzlich `preview` angeben. Für die linke Spalte vor `-s` die Optionen `--rendering-method forward_plus --rendering-driver vulkan` ergänzen. Für die rechte Spalte hinter `preview` die Option `portable` verwenden. Das Android-Profil wurde auf dem Linux-Softwaregerät aufgerufen.

## Spielweg

[30 Sekunden Spielweg in M01](weg.mp4) mit automatisierten Eingaben, Schulterkamera und ausgeblendetem HUD. Von der Garage zur Übergabe am Baum und weiter zum Feld. Für den ganzen Weg beim Lauf mit der Spielfigur zusätzlich `full_route portable` verwenden. Die Aufnahme umfasst 360 Bilder bei 12 festen Bildern pro Sekunde, für GitHub von 800 × 450 auf 640 × 360 verkleinert. Das ist keine Messung der Spielgeschwindigkeit.

Python-Tests, Godot-Import und Start, `tools/check_game.sh` und `tools/check_route.sh` lokal bestanden.
