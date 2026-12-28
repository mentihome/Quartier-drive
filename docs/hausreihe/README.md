# Vier Doppelhäuser am Quartierweg

[30 Sekunden mit der Spielfigur](Hausweg.mp4) · [Übersicht](rowAfter.webp) · [Nachtansicht](Nacht.webp) · [Stein und Holz](SteinHolz.webp)

## Umsetzung der Höhenkorrektur

Die Reihenfolge beginnt bei den Garagen. Vorne bezeichnet hier die strassenseitige Hälfte, hinten die hangseitige Hälfte. Die Ausrichtung folgt den bestehenden Grundrissen.

| Haus | Vorne | Hinten |
| --- | --- | --- |
| 1 | Erdgeschoss und Dachstudio | Erdgeschoss und Dachstudio |
| 2 | Erdgeschoss und Dachstudio | Erdgeschoss und Dachstudio |
| 3 | Aufgestockt | Erdgeschoss und Dachstudio |
| 4 | Erdgeschoss und Dachstudio, violetter Putz | Aufgestockt |

Aus den Fotos lassen sich die Höhen nur schätzen. Für die niedrigen Hälften liegt der Dachansatz an der Wand bei 3,65 m, für die hohen bei 6,03 m. Die Dachneigung beträgt rund 31 Grad. Das Dachstudio ist von aussen am schmalen Giebelfenster und den Dachfenstern zu erkennen. Es wurde kein neuer Innenraum angelegt. Die beiden hohen Hälften verwenden eine helle Steinoberfläche unten und senkrechte Holzschalung oben. Die genaue Steinart, Fensteraufteilung und Farbgebung sind Annäherungen.

Die bestehende Karte, Kollisionskörper, Zugangspunkte und Speicherlogik bleiben erhalten. Die alten Kollisionskörper reichen bei den niedrigen Hälften teilweise über die sichtbare Traufe hinaus. Auf Dachhöhe ist die Kollisionsform deshalb nur eine Näherung. Der Rundgang prüft den Weg auf Strassenniveau.

## Vergleich aus Godot 4.8

Stand vor dem Umbau ist `a5d8b81`. Die fünf Ansichten der Reihe verwenden dieselben Kamerapositionen, 19 Uhr, GL Compatibility auf Hoch und 1280 × 720. Die bewegten Figuren und Blätter können sich unterscheiden. Die letzte Zeile vergleicht die Dachuntersicht zwischen den beiden letzten Modellständen um 22 Uhr.

| Ansicht | Vorher | Nachher |
| --- | --- | --- |
| Reihe | ![](rowBefore.webp) | ![](rowAfter.webp) |
| Zweites Haus | ![](secondBefore.webp) | ![](secondAfter.webp) |
| Drittes Haus | ![](thirdBefore.webp) | ![](thirdAfter.webp) |
| Viertes Haus | ![](fourthBefore.webp) | ![](fourthAfter.webp) |
| Hintere Hälfte | ![](backBefore.webp) | ![](backAfter.webp) |
| Giebel im Streiflicht | ![](loftBefore.webp) | ![](loftAfter.webp) |

[Terrasse bei Nacht](Terrasse.webp) · [Drittes Haus in Forward+](Forward.webp) · [Perspektive der Spielfigur](Spielkamera.webp)

Die Forward+-Aufnahme und das Einzelbild der Spielfigur stammen aus der Runde vor dem letzten Versatz der Dachuntersicht um fünf Zentimeter. Das Video folgt der normalen Spielfigur mit automatisierter Bewegung und Kameradrehung vom ersten zum letzten Haus. HUD und Beschriftungen sind ausgeblendet. 360 Einzelbilder mit festem Zeitschritt ergeben 30 Sekunden bei 12 Bildern/s. Die niedrige Grafikstufe im Video und Forward+ liefen auf llvmpipe. Reale Android- und PC-Leistungswerte stehen aus.

## Reproduktion

Das Modell mit Blender 4.3.2 aus dem Projektstamm neu erzeugen. Bei einem neuen Export die SHA-256-Prüfsumme in ASSET_REGISTRY.json abgleichen. Die Fassaden verwenden die vorhandenen Stein- und Tannenholztexturen der Spielwelt. Die neue GLB enthält vier Wandvarianten und einen wiederverwendeten Dachaufbau.

```sh
blender -b --factory-startup -P tools/model_home.py
godot --headless --path game --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 -s tests/world_graphics.gd
```

Für Aufnahmen einen aktiven Bildschirm und für jeden Durchlauf frische Zielordner verwenden.

```sh
export ROW_CAPTURE=$(mktemp -d) CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- festival zone preview studios
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- houses
```

Für die Nachtbilder `studios` durch `gable night` ersetzen. Für den Vergleich auf dem älteren Stand das aktuelle Aufnahmeskript verwenden. Für die Einzelbilder der Spielkamera `houses stills` wählen und auf 1280 × 720 umstellen.

Zum freien Rundgang im selben Projekt `godot --path game -- --tour-play` starten und von den Garagen der Quartierstrasse folgen.

## Tests und Abnahme

- Nach der letzten Korrektur bestanden 26 Python-Tests, der Godot-Import und Spielstart, die Prüfung der vier Kombinationen von Vorder- und Hinterhaus, der Quartierweg, die Speicherintegrität und die freie Festplatzprobe. Der Grafiktest zählt sechs niedrige und zwei aufgestockte Hälften und prüft die Höhen der Fenster.
- Vor dem letzten Versatz der Dachuntersicht bestanden auch Licht, Rollstuhlrouten, Grillentscheidungen, Bühnen- und Grillfilm, Derby, Festgeschichte, Tourmodi und die Route von den Garagen zum Baum.
- Die Aufnahmen verwenden ausschliesslich das bestehende Spiel mit Testfiguren. Die privaten Fotos sind weder Texturen noch Bestandteil der Dokumentation. Ein massgenauer Abgleich der Fassaden und eine Leistungsabnahme auf Zielgeräten stehen aus.
