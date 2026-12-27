# Sommerquartier · Abnahme zu #10

[Trikotkiste von der Garage zum Baum, 20 s](Quartier.mp4) · [Erste Einstellungen von C00 und C03 bei Tag und Nacht, 22,875 s](Kamerafahrten.mp4)

Alle Bilder und beide Videos stammen aus derselben Hauptszene am lokalen Kombinationscommit `d53590a4e744b6b275373cf7ad9c74f9a6fae9ef`. Godot 4.8 Stable, Linux, GL Compatibility, Mesa llvmpipe. Zwölf synthetische Figuren aus #14. © OpenStreetMap contributors (ODbL) und © swisstopo, [Geodaten](../../game/world/DATA-LICENSE.md).

| Motiv | 09.30 | 19.10 | 21.20 |
|---|---|---|---|
| Garagenhof von oben | ![Garagenhof von oben](./entrance-570.webp) | ![Garagenhof von oben](./entrance-1150.webp) | ![Garagenhof von oben](./entrance-1280.webp) |
| Häuser | ![Häuser](./house-570.webp) | ![Häuser](./house-1150.webp) | ![Häuser](./house-1280.webp) |
| Festplatz | ![Festplatz](./tree-570.webp) | ![Festplatz](./tree-1150.webp) | ![Festplatz](./tree-1280.webp) |
| Kleine Bühne | ![Kleine Bühne](./stage-570.webp) | ![Kleine Bühne](./stage-1150.webp) | ![Kleine Bühne](./stage-1280.webp) |
| Glacestand | ![Glacestand](./cart-570.webp) | ![Glacestand](./cart-1150.webp) | ![Glacestand](./cart-1280.webp) |
| Grill, Leinwand und Trampolin | ![Grill, Leinwand und Trampolin](./garden-570.webp) | ![Grill, Leinwand und Trampolin](./garden-1150.webp) | ![Grill, Leinwand und Trampolin](./garden-1280.webp) |
| Fussballplatz | ![Fussballplatz](./pitch-570.webp) | ![Fussballplatz](./pitch-1150.webp) | ![Fussballplatz](./pitch-1280.webp) |

Die Standbilder zeigen gezielt vorbereitete Missionsstände nach den Bauaktionen M03 und M12. Die Spielfigur holt die Kiste über die Türaktion. Ab dem Garagenausgang zeigt der Clip den Weg mit automatisierter Bewegungseingabe und Ablage am Baum. Die Kamera dreht danach zum Festplatz. Die Benutzeroberfläche ist für die Aufnahme ausgeblendet. Die Filmsequenzen zeigen nur die Eröffnungen. StoryFilm aus #7 steuert Zeit, Eingabe und Kamerarückgabe. Das Quartier liefert die Transformation für die ersten 6 bzw. 5,5 Sekunden, bei C03 erst nach dem Torbau.

## Gemeinsamen Stand nachstellen

Grafik `58d0b5c` auf `c507e74`, dazu #7 `afd387d` und #14 `d14e63d`. Der Kombinationscommit bleibt lokal. Auf einem temporären Testbranch ab dem Grafikstand lassen sich die Quellen mit den beiden PR-Ständen und dem [Übergabepatch für #8 und #9](combined.patch) rekonstruieren. Der Patch befindet sich im Dokumentationscommit von #15. Vor dem Wechsel ausserhalb des Checkouts speichern.

```sh
git merge --no-ff --no-edit afd387d d14e63d
git apply --check "$PATCH"
git apply --index --include=game/scripts/chair_route.gd "$PATCH"
git write-tree  # 632720422e8f686ee5bf8a49b2a96c880b46c17c
```

Ohne den ersten Teil dividiert die Rollstuhlroute beim Stellen der Figuren mit Zeitschritt null durch null. Der Routentest prüft jetzt auch die Radtransformationen. Der zweite Teil betrifft nur den Test aus #14. Dieser scheitert unverändert in Zeile 59, weil die gemeinsame Story einen gültigen Auswahlschlüssel erwartet. Die angepasste Testkopie trifft die erste gültige Wahl und beendet C03 vor dem nächsten Schritt. Beide Anpassungen liegen ausserhalb des Grafikcodes.

## Tests und Aufnahmen wiederholen

- [Grafikbranch](feature.txt) nach Import und Start mit 120 Frames. Vier Python-Tests und sechs Godot-Skripte bestanden. Befehle in [WORLD-GRAPHICS](../WORLD-GRAPHICS.md).
- [Kombination](combined.txt) mit der Korrektur für den Rollstuhl. Zehn Python-Tests und zehn Godot-Skripte bestanden. Zusätzlich bestand die angepasste Kopie von cast_quality mit und ohne drei Testmodelle. characters und world_corridor liefen zusätzlich mit allen zwölf Modellen. Die Kamera kehrte nach den Tag- und Nachtproben zur Spielfigur zurück.
- Pro Durchlauf ein frisches XDG_DATA_HOME verwenden. Das Atelier mit `python tools/characters/fixture_cast.py "$MAKEHUMAN" "$ATELIER" --full` aus #14 erzeugen (Blender 4.3.2, MakeHuman CC0-Basis a8bc2d54ff0ac92e78ff71431b1023eda42bf482). Nur dieses Atelier unter `godot/app_userdata/NEIGHBORS/atelier` im jeweiligen Testprofil einbinden. Kein privates Profil verwenden.
- Im Repository-Stamm mit leerem Ausgabeordner und gesetztem CORRIDOR_CAPTURE starten. Die Bilder werden nach dem Zeichnen des Viewports gespeichert.

```sh
godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 -s "$PWD/tools/capture_corridor.gd" -- views cast
godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 800x450 -s "$PWD/tools/capture_corridor.gd" -- walk cast
godot --path game --audio-driver Dummy --fixed-fps 8 --resolution 640x360 -s "$PWD/tools/capture_corridor.gd" -- film cast
```

WebP mit Qualität 85, stumme H.264-Clips mit CRF 27. Reihenfolge im Film C00 morgens und nachts, dann C03 morgens und nachts. Der feste Aufnahmetakt ist keine Messung der Bildrate.

## Aufwand und offene Punkte

Bei C00 mit Fortschritt 0,7, 800 × 450 und zwölf Modellen ergab der Modus `profile cast` nach fünf Bildern je Stufe folgende Momentaufnahme.

| Stufe | Zeichenaufrufe | Primitive |
|---|---:|---:|
| Sparmodus | 585 | 314868 |
| Standard | 893 | 894204 |
| Hoch | 953 | 1036734 |

Blatt- und Grasinstanzen folgen der Qualitätsstufe. Kleine Blätter werfen keine Einzelschatten. Die Softwaregrafik unterstützt keinen VSync-Wechsel. Android-Hardware, PC-GPU, Speicher unter Dauerlast und Bildzeiten sind offen. Der Test deckt die Hauptwege und den Wendebereich von child0 ab. Steile Nebenwege und Kollisionen an rein dekorativen Objekten bleiben ungeprüft. Die Gebäude sind stilisiert, die Fernhügel angenähert. Die Aufnahmen belegen weder eine fotorealistische Ortsrekonstruktion noch einen kompletten Missionsdurchlauf.
