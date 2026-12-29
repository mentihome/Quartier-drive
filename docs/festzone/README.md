# Vom Glacestand zum Festplatz · #10

[30 Sekunden aus der Spielkamera](weg.mp4) · [Vitrine in Forward+](cartPC.webp) · [Bühne in Forward+](stagePC.webp) · [Totale in Forward+](courtyardPC.webp)

Die Aufnahmen stammen aus `game/world/main.tscn` in Godot 4.8. Gleiche Kamera, 19 Uhr, vorbereitete kleine Bühne, generischer Spielstand, HUD ausgeblendet. Für die Vergleichspaare lief GL Compatibility auf Hoch bei 1280 × 720. Die Bilder sind als WebP gespeichert. Figuren und Laub bewegen sich zwischen den Aufnahmen.

| Blick | Vorher · 1149d48 | Nachher |
|---|---|---|
| Totale | ![Platz vorher](courtyardBefore.webp) | ![Platz nachher](courtyardAfter.webp) |
| Glacestand | ![Wagen vorher](cartBefore.webp) | ![Vitrine nachher](cartAfter.webp) |
| Haus | ![Haus vorher](patioBefore.webp) | ![Haus nachher](patioAfter.webp) |
| Bühne | ![Bühne vorher](stageBefore.webp) | ![Bühne nachher](stageAfter.webp) |
| Baum | ![Sitzplatz vorher](groveBefore.webp) | ![Sitzplatz nachher](groveAfter.webp) |
| Feuerstelle | ![Schale vorher](hearthBefore.webp) | ![Plancha nachher](hearthAfter.webp) |

## Änderungen nach der Sichtprüfung

1. [Vitrine](cartTrial-iteration.webp), [Bühne](stageTrial-iteration.webp) und [Platz](courtyardTrial-iteration.webp) nach der ersten Runde. Die gestreifte Markise und der Holzkasten sind einem dunklen Korpus mit gebogener Scheibe, Schalen, Lüftungsrippen und Messingbeschlägen gewichen. Das Haus beim Wagen erhielt violetten Putz und ein transparentes Glasdach. Das offene Tragwerk gibt den Blick hinter der Bühne frei. Die Plancha trägt einen eigenen Ring und einen belüfteten Sockel.
2. [Wagen mit Rankbogen](cartAfter-iteration.webp), [seitliche Verkleidung](stageAfter-iteration.webp) und [Baumleuchten](courtyardAfter-iteration.webp). Beete verbinden den Stand mit der Terrasse. Der Sonnenton ist weniger orange. Der zweite Export beschränkt UV-Daten auf eine Auswahl der Metallteile. Die GLB-Datei schrumpfte gegenüber Runde eins von 2,40 auf 1,45 MB. Vor dem Umbau waren es 0,69 MB.
3. Die Wege und der Stand erhielten ein durchlaufendes Pflaster mit Fugen, Regenreaktion und Kontaktverschattung. Die [erste Metallfassung](plateTrial.webp) zeigte eine gewölbt wirkende Platte. In der letzten Nahaufnahme erhält die ebene Kochfläche eine eigene Normale. Film und Profilbilder entstanden unmittelbar vor dieser letzten Korrektur.

## Aufwand im Bühnenbild

Die Messung lief auf Mesa llvmpipe mit CPU-Rendering, teilweise parallel zu anderen Testläufen. Gleiche Bildgrösse von 1280 × 720, drei Aufwärmbilder, zwölf gemessene Intervalle zwischen fertig gezeichneten Bildern ohne PNG-Speicherung. Statischer Speicher laut Godot, kein gesamter Prozess- oder Grafikspeicher. Die Zeiten sind keine Geräteprognose.

| Profil | Zeichenaufrufe | Primitive | Median | Maximum | Statischer Speicher |
|---|---:|---:|---:|---:|---:|
| [Forward+ Hoch](stagePC.webp) | 428 | 753 119 | 2 854 ms | 3 664 ms | 176,9 MB |
| [GL Niedrig](stageLow.webp) | 238 | 248 461 | 994 ms | 1 238 ms | 149,9 MB |

Gegenüber der Ausgangsszene steigt die Last in GL Hoch an der Bühne von 404 auf 427 Zeichenaufrufe und von 688 114 auf 749 464 Primitive. Das niedrige Profil blendet die feinen Rippen und das Lampengeflecht aus. Es behält die Silhouetten, die bewegten Kronen und die Lichtkörper. [Wagen auf Niedrig](cartLow.webp) · [Platz auf Niedrig](courtyardLow.webp)

## Reproduktion

Godot 4.8, aktiver Bildschirm, leere Testprofile und öffentliche Spielfiguren. Für den Ausgangsstand nur das Kameraskript auf 1149d48 übernehmen. Die Spielaufnahme verwendet den Bewegungscontroller mit automatisierter Eingabe. Die kleine Bühne wird vor dem Weg als Missionsentscheidung gesetzt. Die Figur läuft vor der Aufnahme zum Start. Für das Video werden 360 Einzelbilder mit zwölf Bildern pro Sekunde abgespielt.

```bash
export ROW_CAPTURE=$(mktemp -d) CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- festival zone preview
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- tour portable
```

Für den niedrigen Messlauf im ersten Aufruf `measure portable` anhängen. Für Forward+ vor -s die Optionen `--rendering-method forward_plus --rendering-driver vulkan` und am Ende nur `measure` ergänzen. Jeweils neues Ausgabeverzeichnis wählen.

## Offene Abnahme

Die Hauszuordnung folgt dem vorhandenen Standplatz des Wagens. Vitrine, Bogen und Fassade sind anhand der sichtbaren Zielbilder modelliert. Für eine genaue Rekonstruktion fehlen die privaten Detailansichten aus dem angekündigten Archiv. Die Materialien kombinieren vorhandene Texturen und eigene Shader. Die wiederholten Fenster, der regelmässige Blütenschmuck und die vereinfachten Geländeübergänge bleiben sichtbar. Der nächste Schritt ist ein Vergleich der Fensterachsen, Terrassentiefe und Vitrinenmasse mit den Detailansichten. Zusätzlich stehen Messungen auf Android und einer PC-GPU aus. Eine Übertragung auf weitere Quartiere ist noch nicht freigegeben.

## Sicht aus der Spielkamera

[Stand](walk-022.webp) · [Rückweg](walk-046.webp) · [Abzweigung](walk-149.webp) · [Baum](walk-177.webp) · [Bühne](walk-214.webp) · [Feldrand](walk-260.webp) · [Festplatz](walk-320.webp) · [Schlussbild](walk-355.webp)

Die Einzelbilder verwenden GL Hoch bei 1280 × 720 mit `tour stills` auf derselben Eingabefolge. Die vollständige Aufnahme auf Niedrig erreicht alle 13 Wegpunkte. Die Perspektive bleibt bei der regulären Verfolgerkamera.

## Funktionsprüfung

- Godot 4.8 Import und Start sowie 26 Python-Tests bestanden.
- Grafiktest mit Vitrine, Glasdach, Aufbau der Bühne nach Missionsentscheidung, Profilwechsel und Regen bestanden.
- Wege, Licht, Spielstandintegrität, beide Bühnengrössen mit Rollstuhl, Grillentscheidungen, Bühnenablauf, Derby und Routenprüfung bestanden.
- Der separate Fest-Storytest prüfte C09 und C10, die alternativen Entscheidungen und die Spielstände. Der Abgleich mit dem gemeinsamen Stand 2763947 aus #21 ist in 24373f6 enthalten.
