# Die Wiese gegenüber Haus 3 · #10

Godot 4.8, dieselbe Hauptszene mit generischen Figuren und vorbereiteter kleiner Bühne. Alle Paare zeigen 19 Uhr bei trockenem Wetter, 1280 × 720, vertikales Sichtfeld 49°, GL Compatibility auf Hoch. Die Kamera ist fest. Personen und Wind bewegen sich. Quelle sind unbeschnittene Viewport-Aufnahmen, hier als WebP.

| Blick | [Vorher 18ed052](https://github.com/mentihome/Quartier-drive/tree/18ed052) | [Nachher 8634170](https://github.com/mentihome/Quartier-drive/tree/8634170) |
|---|---|---|
| Unter der Eiche | ![Zuvor](oldPark-picnic.webp) | ![Eiche](parkGL-picnic.webp) |
| Querstrasse | ![Zuvor](oldPark-court.webp) | ![Wiese](parkGL-court.webp) |
| Tor und Waldrand | ![Zuvor](oldPark-pitch.webp) | ![Waldrand](parkGL-pitch.webp) |
| Eingang | ![Zuvor](oldPark-gate.webp) | ![Eingang](parkGL-gate.webp) |

Der Grafikstand enthält #21 bis 4ae6047. Der letzte Abgleich betrifft Tests, CI und Dokumentation. Die Missionen, die Kollisionsflächen, beide Spielorte und die Speicherdaten bleiben bei #8. Der GLB-Import liefert Instanzgeometrie mit automatischen Detailstufen. Der Festbaum und die kleineren Wegbäume haben eigene Geometrien. Für die 111 Bäume an der Waldkante werden zwei in Blender erzeugte Ansichten der Eichen auf gekreuzten Flächen verwendet. Das spart Geometrie, bleibt aus der Nähe und von oben sichtbar vereinfacht.

## Was kostet der Wechsel?

| Standort | Zeichenaufrufe vorher → nachher | Primitive vorher → nachher |
|---|---:|---:|
| Festbaum | 831 → 825 | 1’886’129 → 1’638’341 |
| Wiese | 926 → 903 | 2’479’722 → 2’085’899 |
| Heimfeld | 605 → 611 | 877’454 → 600’124 |
| Eingang | 1’275 → 1’294 | 2’818’821 → 2’700’313 |

Einzelne Bilder mit Mesa llvmpipe. Die Zähler umfassen weitere Renderdurchgänge und erfassen keine Kosten der überlappenden Blattflächen pro Pixel. Es fehlen Bildzeiten auf PC-GPU und Android-Hardware.

## Reproduktion

Vom Repository-Stamm mit Godot 4.8 und Linux. Pro Stand ein separates Ausgabeverzeichnis anlegen. Das Panorama-Skript beider Versionen enthält dieselben acht Kamerapositionen. Für den Rundgang steuern Eingaben die Figur in M01. Der Zeitablauf ist fest eingestellt.

```sh
godot --headless --path game --editor --import --quit
export CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 --disable-vsync -s "$PWD/tools/terrace_review.gd" -- panorama preview
export CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 800x450 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- walk evening stroll
```

[Quellen, Lizenzen und Blender-Ablauf](../../game/world/oak/SOURCES.md) · [Geodaten](../../game/world/DATA-LICENSE.md) · © OpenStreetMap contributors (ODbL) und © swisstopo.

## Grenzen

Die Festwiese ist ein Zwischenstand. Die vorgegebene Qualität ist noch nicht erreicht. Das Gelände und die Hauskörper basieren weiterhin auf der bisherigen Kartengrundlage. Der direkte Zugriff auf Poly Haven und ambientCG ist in dieser Umgebung gesperrt. Ground037 stammt aus der lizenzdokumentierten Terrain3D-Demo. Die amtliche CityGML-Datei ist weiterhin ausstehend. Die verwendeten Eichen sind Anpassungen einer spezialisierten Baumbibliothek. Bühne, Bänke und Trampolin benötigen weitere Arbeit. Als nächstes das nahe Bühnenholz samt Podest und Bank gegen ein geprüftes, masshaltiges Modell mit gescanntem Holz tauschen. Dabei die M12-Varianten und den Weg von M01 freihalten und dieselben Kameras erneut prüfen.

## Grafikprofile

| Standort | PC · Forward+ Hoch | GL Compatibility · Klein |
|---|---|---|
| Baum und Bühne | ![PC](parkHigh-picnic.webp) | ![Klein](parkLow-picnic.webp) |
| Haus 3 | ![PC](parkHigh-home.webp) | ![Klein](parkLow-home.webp) |

Die Profilbilder sind zusätzliche Stichproben auf Mesa. Für Forward+ entfällt der Anlauf der Spielfigur vor dem Aufstellen der festen Kamera. Positionen von Figuren und der Zustand animierter Objekte dürfen dadurch voneinander abweichen. Die eigentlichen Vorher-Nachher-Paare oben nutzen denselben Anlauf. Für die Profilbilder mit der Version dieses Skripts jeweils ein neues Ausgabeverzeichnis anlegen.

```sh
export CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --rendering-method forward_plus --rendering-driver vulkan --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 --disable-vsync -s "$PWD/tools/terrace_review.gd" -- panorama preview oak stationary
export CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 --disable-vsync -s "$PWD/tools/terrace_review.gd" -- panorama preview oak portable
```

## Spielweg und Prüfungen

[Third-Person-Weg in M01](weg.mp4) · Bei der Garagenausfahrt trägt die Figur die Kiste schon. Sie geht ohne Sprint über die Quartierstrasse und gibt die Kiste an der Eiche ab. Die letzten Sekunden zeigen die Wiese mit Schwenk der Spielkamera. Aufnahme aus Godot mit 348 Bildern, 12 Bildern/s und 800 × 450 Pixeln, hier auf 640 × 360 verkleinert. Die Figuren sind generische Testmodelle. Auf der Strasse kommt ein NPC der Spielfigur sehr nahe. Das bleibt für die Bewegungsabstimmung mit #8 offen.

Lokal bestanden mit Godot 4.8 Stable auf Linux bei 8634170

- 11 Python-Tests und 20 Godot-Prüfungen mit Import und Start im leeren Profil. Einschliesslich Spielstandwiederherstellung, M01–M27, N03, sechs Derby-Startrollen und Belohnungen.
- Separater Lauf von tools/check_route.sh mit unveränderten Kontrollspeicherständen. Route von Garage zu Festbaum, Derby, C04 und M07.
- world_graphics.gd zusätzlich mit aktivem GL-Renderer für die Position der Eiche. Der Headless-Dummy liefert die Instanztransformation nicht zurück. 1’305 Kollisionstests auf dem 14 × 22 m grossen Platz, maximale gemeldete Höhendifferenz 0,0 m.

[CI des Spielcodes](https://github.com/mentihome/Quartier-drive/actions/runs/52264739384) · [Kameravergleich](https://github.com/mentihome/Quartier-drive/actions/runs/52264739381)

Der [Android-Job für 8634170](https://github.com/mentihome/Quartier-drive/actions/runs/52264739384/job/161627080363) hat das Debug-APK geprüft und das Update von 0.4.0 im x86-64-Emulator mit wiederhergestelltem Testspielstand bestanden. Die mobile Renderer-Prüfung in CI nutzt Mesa. Das ersetzt keine Messung auf Android-Hardware.
