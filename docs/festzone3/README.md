# Festplatz am Bühnenrand

[Vorheriger Rundgang](../festzone2/weg.mp4) · [Aktueller Rundgang](weg.mp4) · [Blick aus der Spielkamera](walk-214High.webp)

Die Referenzzone ist weiterhin in Arbeit. Vergleichsbasis ist der zusammengeführte Stand `911c08b` mit dem gemeinsamen Branch bis `770509f`. Die Modellschritte liegen in `044a225` und `4225f39`. Die vorhandenen Positionen der drei Sitzgruppen und die Interaktion mit dem Picknickkorb bleiben erhalten. Es gibt keine neuen Kollisionskörper.

## In der bestehenden Spielwelt ausprobieren

Godot 4.8 vom Projektstamm aus starten. Der erste Befehl importiert die Modelle in einem frischen Checkout.

```sh
godot --headless --path game --editor --import --quit
godot --path game -- --tour-play --festival-zone
```

Die freie Proberunde beginnt bei der Vitrine mit der grossen Bühne in M15. Der Weg führt über die Zufahrt und die Quartierstrasse zum Baum. Neben dem gepflasterten Weg lässt sich der Picknickkorb aufnehmen und beim Picknick abstellen. Der Modus lässt die normalen Speicherstände unberührt. Für das niedrige Profil `--tour-low` am Ende ergänzen. Für Forward+ vor dem doppelten Bindestrich `--rendering-method forward_plus --rendering-driver vulkan` einsetzen.

## Bildvergleich

Godot 4.8, 19 Uhr, kleine Bühne, GL Compatibility auf Hoch, 1280 × 720. Beide Seiten nutzen dieselben Kamerakoordinaten. Figuren und bewegtes Laub können abweichen. Die letzte Zeile zeigt den Zwischenschritt nach dem Tischumbau und die folgende Korrektur des tragbaren Korbs.

| Blick | Vorher | Nachher |
| --- | --- | --- |
| Bank | ![](benchBefore.webp) | ![](benchAfter.webp) |
| Tisch | ![](dinnerBefore.webp) | ![](dinnerAfter.webp) |
| Festplatz | ![](courtyardBefore.webp) | ![](courtyardAfter.webp) |
| Hängesessel | ![](groveBefore.webp) | ![](groveAfter.webp) |
| Bühne | ![](stageBefore.webp) | ![](stageAfter.webp) |
| Spielkamera, Bild 177 | ![](walk-177Before.webp) | ![](walk-177After.webp) |

Die Aufnahme steuert über die Bewegungsrichtung den normalen Spieler mit 13 Wegpunkten, vorbereiteter M12-Auswahl und ausgeblendetem HUD. Die 360 direkt gerenderten Bilder ergeben 30 Sekunden bei 12 Bildern/s in 640 × 360. Die Wiedergaberate ist fest vorgegeben.

## Sichtprüfung und Korrekturen

1. Das bisherige Holz zeigte Querstreifen. Die Blender-Bohlen verwenden jetzt die längs ausgerichteten Farb-, Relief- und Rauheitsdaten des vorhandenen Tannenholzmaterials. Im ersten Render überstrahlte die Tischplatte. Die Farbausgabe berücksichtigt jetzt den Farbraum des Renderers und die Laterne erhält einen eigenen Dämpfungsfaktor.
2. Im Gras fehlten Bodenkontakt und Abstufungen hinter der Bühne. Die Beine folgen dem Gelände. Die vorhandene Kontakttextur umfasst jetzt auch Bänke und Füsse. Die Randbepflanzung spart den Schatzsuchpunkt aus.
3. In der normalen Spielkamera fiel ein Würfel neben der Bank auf. Der Picknickkorb hat nun ein Weidengeflecht mit Boden, Henkel und Stoff. Die zuerst radial verzogene Stoffzeichnung folgt jetzt einem rechtwinkligen Raster. [Nahaufnahme](basketFinal.webp) · [Forward+](basketPC.webp)

Die zwei neuen GLBs sind eigene Arbeiten aus [model_picnic.py](../../tools/model_picnic.py) und [model_hamper.py](../../tools/model_hamper.py). Beide lassen sich mit Blender 4.3.2 im Hintergrund über `blender -b -P tools/model_picnic.py` und `blender -b -P tools/model_hamper.py` erzeugen. Nach einem erneuten Export die Hashwerte im Assetregister prüfen. Die GLBs verwenden Godot-LOD. Die drei Tischgruppen teilen sich ihre Geometrie über MultiMesh. Kleinteile haben verkürzte Sichtweiten und im niedrigen Profil entfallen die Nieten.

## Grafikprofile und Grenzen

| Ansicht | Forward+ Hoch | GL Niedrig |
| --- | --- | --- |
| Bank | ![](benchPC.webp) | ![](benchLow.webp) |
| Tafel | ![](dinnerPC.webp) | ![](dinnerLow.webp) |

Die niedrige Stufe behält die Kontaktschatten, verliert aber die langen dynamischen Schatten. Die neuen Details haben einen messbaren Preis. Bei der Bühnenansicht auf GL Hoch stieg die Zahl der Zeichenaufrufe von 442 auf 473 und die Zahl der gemeldeten Primitive von 763 269 auf 792 395. In GL Niedrig meldete Godot 253 Aufrufe und 263 577 Primitive. Vor einer Freigabe die Pflanzengruppen und Geschirrteile auf Zielhardware einzeln vermessen.

[Messwerte der einzelnen Kamerapositionen](measurements.json) aus Godot 4.8 mit Mesa llvmpipe. Bei 1280 × 720 lagen die Mediane der zwölf gemessenen Bühnenbilder bei 2 956 ms für Forward+ Hoch und 1 235 ms für GL Niedrig. Auf der CPU liefen Aufnahmen und Tests gleichzeitig. Diese Zeiten sind keine belastbare Leistungsprognose für GPU oder Android. Auf einem echten Gerät stehen Bildzeiten, Speicherbedarf und Dauerlast noch aus.

## Prüfungen und offene Punkte

- Nach dem Korbumbau bestanden 26 Python-Tests, Godot-Import und Start, Grafik-, Weg-, Speicher-, Licht-, Rollstuhl-, Derby- und Festgeschichtstests. Die freie M15-Probe prüft zusätzlich den neuen Korb, Aufnehmen, Abstellen, Bewegung und das Ausbleiben eines Spielstands.
- Vor dem Korbumbau liefen ausserdem Grillentscheidungen, Grill- und Bühnenfilm, Tourmodi und die Benchmarkroute mit geschützten Speicherdateien durch.
- Die Beete wirken in der Nahsicht noch regelmässig. Als Nächstes die wiederholten Blütenformen im Vordergrund von Bild 177 aufbrechen und dabei die zusätzlichen Zeichenaufrufe zurücknehmen. Das Bühnenholz und die Scheinwerfer bleiben im Vergleich zu den Zielbildern vereinfacht.
- Das private Referenzpaket lag lokal nicht vor. Die Abfrage der amtlichen Gebäudedaten war mit HTTP 403 blockiert. In dieser Runde wurden weder Hausmasse verändert noch neue Geodaten importiert. Die visuelle Freigabe bleibt offen.

## Reproduktion

Für Bilder und Film jeweils einen aktiven Bildschirm und getrennte leere Testprofile verwenden.

```sh
export ROW_CAPTURE=$(mktemp -d) CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- festival zone preview picnic
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- tour portable
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 -s tests/festival_zone.gd --quit-after 180 -- --tour-play --festival-zone
```

Für das Vorher-Bild auf `911c08b` das aktuelle Aufnahmeskript verwenden. Für die Messung beim ersten Befehl `portable measure` anhängen oder die Vulkan-Optionen vor `-s` einsetzen und nur `measure` anhängen. Die Einzelbilder aus der Spielfigurperspektive nutzen beim zweiten Befehl `tour stills` und 1280 × 720.
