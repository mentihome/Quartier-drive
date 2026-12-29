# Festzone · Qualitätsrunde 2

[30 Sekunden mit der Spielkamera](weg.mp4) · [Holzfassade in Forward+](closeReview.webp) · [Vitrine in Forward+](cartPC.webp) · [Baum und Platz in Forward+](courtyardReview.webp)

## Selbst spielen

Im bestehenden Checkout mit Godot 4.8 vom Projektstamm starten. Falls die Assets noch nicht importiert sind, zuerst `godot --headless --path game --editor --import --quit` ausführen.

```sh
godot --path game -- --tour-play --festival-zone
```

Der Spieler beginnt an der Vitrine um 19 Uhr. Der Weg zum Baum führt über die Zufahrt zurück zur Quartierstrasse und von dort zur Festwiese. Die vorhandene manuelle Proberunde verwendet die grosse Bühne und M15. Sie läuft ohne reguläre Speicherzugriffe. Das Menü beendet die Runde. Ohne den optionalen Schalter bleibt der Start an der Garage erhalten.

Für das niedrige Profil am Ende `--tour-low` ergänzen. Für Forward+ vor dem doppelten Bindestrich `--rendering-method forward_plus --rendering-driver vulkan` einsetzen.

## Gleicher Blick auf die Spielwelt

Die folgenden Paare stammen aus dem Godot-Viewport der gemeinsamen Hauptszene, GL Compatibility auf Hoch, 1280 × 720 bei 19 Uhr, vorbereitete kleine Bühne, generische Testprofile. Für die linke Spalte auf 20b244f wurde nur die Liste der Kamerapositionen ergänzt. Die rechte Spalte zeigt den letzten GL-Durchgang. Alle Aufnahmen sind als WebP gespeichert. Figuren und Laub bewegen sich während der Aufnahme.

| Blick | Vorher | Nachher |
|---|---|---|
| Holz und Fenster | ![Alt](closeBefore.webp) | ![Neu](closeAfter.webp) |
| Wagen | ![Alt](cartBefore.webp) | ![Neu](cartAfter.webp) |
| Terrasse | ![Alt](patioBefore.webp) | ![Neu](patioAfter.webp) |
| Krone und Stamm | ![Alt](trunkBefore.webp) | ![Neu](trunkAfter.webp) |
| Hängesessel | ![Alt](groveBefore.webp) | ![Neu](groveAfter.webp) |
| Festplatz | ![Alt](courtyardBefore.webp) | ![Neu](courtyardAfter.webp) |
| Bühne | ![Alt](stageBefore.webp) | ![Neu](stageAfter.webp) |

## Was sich beim Vergleich geändert hat

1. [Krone](trunkA.webp), [Beete](cartA.webp) und [Terrasse](closeA.webp). Die Festplatzeiche hat breitere Astwinkel, einen unregelmässigen Stammfuss und eine eigene Rindenbelegung. Die bestehenden Heckenkerne bleiben für die Blickprüfung erhalten. Neue Blatttriebe, Blütenstände und gebogene Halme ersetzen die einfachen Nahdetails. Die Holzstruktur hat einen Massstab von acht Brettern pro 1,28 m.
2. [Wagen](cartB.webp) und [Fassade](closeB.webp). Ein grosses Speichenradpaar und zwei Lenkrollen ersetzen die vier gleichen Räder. Die Holzhelligkeit ist reduziert. Fenster erhalten zusätzliche Profile, die Glasüberdachung eine Rinne mit Haltern. Die Blumenkästen am Haus beim Wagen verwenden Blüten und Blätter anstelle der runden Körper.
3. Radaufstand und Pflaster erhielten lokale Verschattung und mineralische Oberflächendetails. Der Glanz der Scheibe hängt vom Blickwinkel ab. Grasbüschel bilden den Übergang an den Beeten. Die Lampen am Haus leuchten weniger weit in die Holzfläche hinein.
4. In [Forward+ vor der Korrektur](closePC.webp) wirkten die Fenster von innen weiss. [Nach der Korrektur](closeReview.webp) wird die zusätzliche Himmelsfarbe des Kompatibilitätsprofils im linearen Renderer zurückgenommen. Licht im Innern und Überlagerung des Vorhangs wurden getrennt abgestimmt. Die Lichtdurchlässigkeit der Festplatzkrone variiert im linearen Renderer mit Höhe und Blattdichte.

## Spielkamera und Profilvergleich

[Start](walk-022.webp) · [Zufahrt](walk-046.webp) · [Abzweigung](walk-149.webp) · [Baum](walk-177.webp) · [Bühne](walk-214.webp) · [Trampolin](walk-260.webp) · [Rückweg](walk-320.webp) · [Schluss](walk-355.webp)

Der Film verwendet automatisierte Eingaben am normalen Bewegungscontroller, 640 × 360, zwölf feste Schritte pro Sekunde, GL Niedrig. Die acht zusätzlichen Bilder folgen der gleichen Route in GL Hoch mit 1280 × 720. Dieser Aufnahmelauf verwendet den vorbereiteten Zustand mit kleiner Bühne. Die frei spielbare Variante nutzt den bestehenden M15-Rundgang.

Im direkten GL-Vergleich auf Hoch steigt die Zahl der Zeichenaufrufe am Stand von 677 auf 701. Die Primitive sinken von 1 252 681 auf 1 244 163. Am Festplatz steigen die Zeichenaufrufe von 626 auf 644 und die Primitive von 1 350 646 auf 1 360 264. Die zusätzlichen Pflanzen haben einen messbaren Preis.

| Bühnenansicht | Zeichenaufrufe | Primitive | Median | Maximum | Statischer Speicher |
|---|---:|---:|---:|---:|---:|
| [Forward+ Hoch](stageReview.webp) | 442 | 763 269 | 2 953 ms | 3 841 ms | 178,1 MB |
| [GL Niedrig](stageLow.webp) | 246 | 255 359 | 573 ms | 670 ms | 150,7 MB |

Beide Messungen liefen bei 1280 × 720 über Mesa llvmpipe auf der CPU, teilweise parallel mit weiteren Tests. Drei Aufwärmbilder und zwölf Intervalle zwischen fertig gezeichneten Bildern ohne PNG-Speicherung. Der statische Speicher stammt aus Godot und umfasst nicht den gesamten Prozess. Die Werte lassen sich nicht in Geräte-FPS umrechnen. Messungen auf einer PC-GPU und echter Android-Hardware fehlen. [Mobilprofil am Wagen](cartLow.webp) · [Mobilprofil am Baum](courtyardLow.webp)

## Prüfung und offene Punkte

- Godot 4.8 Import und Start, 26 Python-Tests, Grafik, Wegkorridor, Spielstandintegrität, Licht, beide Rampenvarianten, Grill- und Bühnenablauf, Derby, Festgeschichte, Menüwechsel und Route. Der neue Test `game/tests/festival_zone.gd` kontrolliert Startposition, Eingabe, grosse Bühne, Materialbindung und ausbleibende Speicherung.
- [Quellen, Lizenzen und Erzeugung](../../game/world/oak/SOURCES.md) · [Assetregister](../../ASSET_REGISTRY.json)
- Die privaten Detailansichten und der amtliche lokale Gebäudeausschnitt standen nicht als Dateien bereit. Grundrisse, Fensterachsen und Türhöhen bleiben aus dem bestehenden Modell übernommen. Die Räder und die Ausführung der Holzprofile sind Annäherungen. Der Glasaufbau braucht noch einen Vergleich der Abmessungen mit den Detailfotos. An den seitlichen Fassaden und den Übergängen zwischen Gras und Wegen besteht weiterer sichtbarer Bedarf. Die Arbeiten bleiben auf die Festzone beschränkt.

## Aufnahmen wiederholen

Ein aktiver Bildschirm und leere Testprofile sind erforderlich. Für jeden Lauf ein neues Ausgabeverzeichnis wählen.

```sh
export ROW_CAPTURE=$(mktemp -d) CORRIDOR_CAPTURE=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 1280x720 --disable-vsync -s "$PWD/tools/capture_row.gd" -- festival zone preview detail
XDG_DATA_HOME=$(mktemp -d) godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 640x360 --disable-vsync -s "$PWD/tools/capture_corridor.gd" -- tour portable
```

Für die Messung auf Niedrig beim ersten Befehl `portable measure` anhängen. Für die letzte Forward+-Runde vor `-s` die Vulkan-Optionen einsetzen und `detail` durch `review measure` ersetzen. Die Einzelbilder aus der Spielfigurperspektive nutzen beim zweiten Befehl `tour stills` und 1280 × 720.
