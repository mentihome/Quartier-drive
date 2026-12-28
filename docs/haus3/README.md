# Haus 3 · Strassenseitige Aufstockung

[30 Sekunden mit der Spielfigur](Haus3.mp4) · [Zufahrt](Zufahrt.webp) · [Forward+](Morgen.webp) · [Seitenansicht](Seite.webp)

![Blick von der Zufahrt](Zufahrt.webp)

## Modell

Nur die vordere Hälfte des dritten Hauses wurde umgebaut. Sie hat jetzt eine flache Dachkante, einen dunklen Geschossabschluss, graue Fassadenplatten mit schmalen Fugen und tief liegende Fenster. Unten sind heller Putz, zwei kleine Fenster, eine Holztür und ein eingefasstes Beet zu sehen. Die Dachfläche hinter der Kante, die abgewandten Fenster, die Masse und die Farbtöne sind geschätzt. Die vorhandenen Kollisionskörper bleiben erhalten und bilden die Dachkante nur näherungsweise ab.

Die bisherige Werkstattaktion an der Zufahrt und die versetzte Haustür öffnen denselben Raum. Die Türnummer und das Speicherformat bleiben gleich. Der Weg zum Haus folgt dem bisherigen Gelände. Der Vergleich der GLB-Indexdaten und Vertexattribute mit dem vorherigen Stand ergab identische Daten für die 39 übrigen Teilmodelle. Das private Foto ist weder Textur noch Teil der Dokumentation.

## Vergleich

Godot 4.8, GL Compatibility auf Hoch, 19 Uhr und 1280 × 720. Die linke Spalte wurde vor dem Umbau auf Basis von `eb58f3f` mit den gleichen Kameraeinstellungen aufgenommen.

| Ansicht | Vorher | Nachher |
| --- | --- | --- |
| Zufahrt | ![](frontageBefore.webp) | ![](frontageAfter.webp) |
| Ecke | ![](cornerBefore.webp) | ![](cornerAfter.webp) |
| Front | ![](thirdBefore.webp) | ![](thirdAfter.webp) |
| Reihe | ![](rowBefore.webp) | ![](rowAfter.webp) |

Beim [ersten Durchlauf](Zwischenstand.webp) waren die schmalen Plattenfugen aus der Entfernung unterbrochen. Die aktuelle Version filtert die Fugen im Shader nach Pixelbreite. Der Vergleich mit [Morgenlicht um 07.08 Uhr](Front.webp) zeigt den Baumschatten auf der Fassade.

## Prüfung

- 26 Python-Tests, Godot-Import, Spielstart, Grafik, Quartierweg, Speicherintegrität und der neue Werkstatttest bestanden. Der Test bewegt die Figur zu beiden Zugängen, betritt die Werkstatt und prüft die Rückkehr.
- Während der Modellrunde liefen zusätzlich Licht, Rollstuhlzugänge, Grillentscheidungen, Bühnen- und Grillfilm, Derby, Festgeschichte, Tourmodi und die Benchmarkroute durch.
- Das Video verwendet die normale Spielkamera mit automatisierter Bewegung und ausgeblendeter Anzeige. Das dritte Haus ist ab etwa Sekunde 16 gut sichtbar. Die Aufnahme entstand vor Ergänzung des zweiten Interaktionspunkts. Sie zeigt die endgültige Fassade. 360 Bilder bei 12 Bildern/s, 640 × 360, niedriges Profil. Die Aufnahmen per llvmpipe erlauben keine Leistungsabnahme für Android oder PC.

## Wiederholung im gemeinsamen Projekt

```sh
godot --headless --path game --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 -s tests/workshop_entry.gd
export ROW_CAPTURE=$(mktemp -d) CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- festival zone preview extension
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- houses
```

Für die Nahaufnahme `extension` durch `approach morning` ersetzen und 1280 × 800 wählen. Für Forward+ die Vulkan-Optionen `--rendering-method forward_plus --rendering-driver vulkan` vor `-s` setzen und `extension morning` verwenden. Für jede Aufnahme ein frisches Zielverzeichnis anlegen.
