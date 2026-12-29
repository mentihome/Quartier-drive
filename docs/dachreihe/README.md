# Quartiereingang und Dachpaare · #10

[Spaziergang mit der Spielfigur (MP4, 30 s)](weg.mp4) · [Panorama in Forward+](entryPC.webp) · [Dachfenster in Forward+](roofPC.webp)

Die Bilder stammen aus der laufenden Hauptszene in Godot 4.8 bei 19 Uhr. Die Kamera steht für jedes Paar am gleichen Ort. GL Compatibility, Profil Hoch, 1280 × 720, HUD ausgeblendet, kleine Bühne im Testspielstand. Die Aufnahmen zeigen den Stand vor dem Umbau auf 22f084a und die Grafik von f1851e7. Der anschliessende Abgleich mit 4711f18 aus #21 betrifft Menü, Tests und Installationswerkzeuge.

| Blick | Vorher | Nachher |
|---|---|---|
| Eingang | ![Eingang vorher](entryBefore.webp) | ![Eingang nachher](entryAfter.webp) |
| Dachpaar | ![Dächer vorher](roofBefore.webp) | ![Dächer nachher](roofAfter.webp) |
| Garagen | ![Garagen vorher](apronBefore.webp) | ![Garagen nachher](apronAfter.webp) |
| Zweites Haus | ![Haus vorher](pairBefore.webp) | ![Haus nachher](pairAfter.webp) |
| Strasse | ![Strasse vorher](streetBefore.webp) | ![Strasse nachher](streetAfter.webp) |
| Draufsicht | ![Plan vorher](planBefore.webp) | ![Plan nachher](planAfter.webp) |

## Was sich beim Vergleich geändert hat

Die längste Kante der hinteren Haushälften verlief quer zur Vorderhälfte. Jetzt bestimmen die beiden Endpunkte der gemeinsamen Wand, welche Häuser zusammengehören. Jedes Paar erhält dieselbe Firstrichtung und Ziegelfarbe. Die Höhen der ursprünglichen Baukörper, ihre Kollisionen, die vier Zufahrten und die Lage des Festplatzes blieben erhalten.

[Erste Runde am Eingang](entryTrial.webp) · [Erste Runde am Dach](roofTrial.webp)

Die erste Aufnahme zeigte zu rotes Laub und Vorhänge in den Dachfenstern. In Runde zwei erhielt das Glas eine eigene Reflexion. Die vier Garagentore erhielten vergraute Einzelbretter und Griffe. Die grossen Hausteile werfen auf Mittel und Hoch Schatten. Die einzelnen Ziegel bleiben vom Schattenpass ausgenommen. Die kupferfarbene Krone nutzt das vorhandene Baummodell.

## Aufwand und Grenzen

| GL Hoch, einzelner Bildausschnitt | Zeichenaufrufe vorher → nachher | Primitive vorher → nachher |
|---|---:|---:|
| Eingang | 903 → 934 | 1 474 040 → 1 486 698 |
| Dachpaar | 519 → 557 | 945 647 → 962 174 |
| Strasse | 812 → 842 | 1 756 746 → 1 772 385 |

CPU-Rendering mit Mesa llvmpipe. Die zusätzlichen Forward+-Ansichten nutzen Vulkan und überspringen das Einsammeln der Ausrüstung. Die MP4 zeigt M01 mit automatisierten Bewegungseingaben, Übergabe und sechs Wegpunkten. Sie nutzt das niedrige GL-Profil bei 640 × 360 mit 12 festen Simulationsschritten pro Sekunde. Die Wiedergaberate ist keine Leistungsmessung. Ein Android-Gerät und ein PC mit dedizierter GPU stehen für die Leistungsabnahme noch aus.

Die Dachfenster sind eine gestalterische Übertragung auf die Reihe. Es fehlt der autorisierte CityGML-Ausschnitt der Kachel 1168-32. Dachhöhen und der Versatz der beiden Hälften bleiben angenähert. Die vier Fassaden wiederholen sich noch stark. Als Nächstes die Traufhöhen und die gemeinsame Dachkante am ersten Haus mit dem Ausschnitt abgleichen und die sichtbare Stufe verkleinern. Danach die zusätzlichen Zeichenaufrufe für die Rahmen und Griffe durch Zusammenfassen der Beschläge senken.

## Reproduktion

Im Projektstamm mit Godot 4.8 als GODOT und einem aktiven Bildschirm ausführen. Leere Testprofile verwenden.

```bash
export ROW_CAPTURE=$(mktemp -d) CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- festival ridge
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- walk evening stroll full_route portable
```

Für den Ausgangsstand nur das Kameraskript aus b10431a auf 22f084a anwenden. Für die Vulkan-Ansichten beim ersten Aufruf vor -s die Optionen `--rendering-method forward_plus --rendering-driver vulkan` einfügen und hinter ridge zusätzlich preview angeben.

## Prüfergebnisse

- Vor dem zweiten Abgleich mit #21 bestanden die Tests für Grafik, Wege, Spielstandintegrität, Beleuchtung, Rollstuhlzugang, Grillentscheidungen, Grill- und Bühnenablauf, Derby und Route. Der Grafiktest mit sichtbarem Renderer prüfte zusätzlich die Richtung aller acht hinteren Dachfenster.
- Nach dem Abgleich bestanden 26 Python-Tests, Import, Start, Grafik, Wege, Menü, Speicherplätze und der Audiotest mit synthetischer Stille über `tools/check_local_music.sh`.
- Die Panorama- und Spielaufnahmen verwenden generische Testprofile. Der Aufbau der Bühne in den Standbildern ist ein vorbereiteter Missionszustand. Im Laufvideo kommt die Bewegung aus dem Spielcontroller.
