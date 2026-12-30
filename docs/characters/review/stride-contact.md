# Standbein, Greifring und Kistenübergabe im Quartier

Arbeitsstand für #9 auf #21, Basis `8222976`. Die beiden Änderungen `bdc30b9` und `deae446` betreffen die Darstellung der Spielfigur und der Rollstuhlroute. Keine Änderung an Hauptskript, Missionszielen, Spielständen, Adressen, Paketkennung oder Eingaben. Die separate Zeitkorrektur aus #24 ist hier nicht enthalten. Keine Freigabe für Zielgeräte.

## Aufnahmen und Messverfahren

![Standbein am Bühnenaufgang, Korrektur aus und an](stride-ramp.jpg)

Links läuft die Spielfigur ohne Beinkorrektur, rechts mit Korrektur. Beide Durchläufe verwenden die gebündelte fiktive Rolle, die reale Hauptszene und dieselben Bewegungsbefehle. Die Kamera ist für den Vergleich gesetzt. Das Bildpaar zeigt die Füsse von unten an der Rampe und die Abstiegsrichtung. Die Standhöhenmessung verwendet in beiden Durchläufen zuerst die unveränderte Ruhepose. Der Test tastet den Abstand zwischen Knöchel und begehbarer Oberfläche im mittleren Teil jeder Standphase ab. Er vergleicht ausserdem die horizontale Verschiebung zwischen zwei aufeinanderfolgenden Messpunkten desselben Standbeins.

| Messung bei 30 festen Zeitschritten pro Sekunde | Ohne | Mit |
| --- | ---: | ---: |
| Mittlerer absoluter Höhenfehler, 200 Stichproben | 23,12 mm | 2,26 mm |
| Mittlere horizontale Verschiebung, 181 Paare | 3,89 mm | 2,26 mm |

Der Unterschied zwischen den Endpunkten der Spielerkapsel blieb unter 0,1 mm. Die Fusskorrektur betrifft ausschliesslich die animierte Darstellung. Zwei Abfragen in der Physikphase ermitteln die Bodenebenen. Die Standphase hält eine begrenzte Position im Weltraum. Eine starke Drehung gibt den Kontakt frei, damit die Knie nicht über Kreuz gezogen werden. Beim Abstellen der Kiste folgen der Kniebeuge die Bein- und danach die Armberechnung. Mit `deae446` blieben die 90 geprüften Handpunkte bei vollem Gewicht innerhalb von 1 mm am Sollgriff. Das prüft weder einzelne Finger noch den Kontakt während der gesamten Überblendung.

![Rollstuhl an der Rampe, vorher und nachher](rim-ramp.jpg)

Für das zweite Bildpaar hat der Aufnahmetest der fiktiven Rollstuhlrolle dieselben zwei Wegpunkte an der vorhandenen kleinen Bühne vorgegeben. Links läuft die Höhenberechnung aus `8222976` mit neutralen Werten für die drei neuen Darstellungsparameter. Rechts folgt die Route dem befahrbaren Aufbau. Die Kamera bezieht sich in beiden Durchläufen auf das Gelände. Die beiden Bildreihen entstanden mit dem ersten Code-Commit. Der Folgecommit betrifft Kiste und Standbein.

Die gewöhnliche autonome Route bleibt am bisherigen Story-Anker. Die Prüfung setzt die Teststrecke vor Beginn der Fahrt und lässt die vorhandene Routensteuerung hin- und zurückfahren. Auf der Bühne versank die Figur vorher um 60 cm. Beim Übergang zwischen Gelände und Rampe beträgt der grösste gemessene Abstand des Modellursprungs zur Kollisionsfläche noch 61,1 mm. Der Reifen kann eine Kante bereits vor der Achse berühren. Der Ursprung misst daher keine vollständige Radkollision. Bei 150 geprüften Schub- und 29 Drehzeitpunkten blieben die Handpunkte innerhalb von 1 mm am rechnerischen Greifring. 144 Rückholzeitpunkte wurden gegen die freie Handbahn geprüft.

## Nachstellen

Godot 4.8 stable unter Linux mit leeren Testdaten verwenden. Der Vergleich verweigert bestehende Spielstände und lokale Figuranbindungen. Aus dem Repository-Stamm ausführen.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path game --editor --import --quit
godot --headless --path game --quit-after 120
godot --headless --path game --fixed-fps 30 -s "$PWD/tools/characters/check_stride.gd" --quit-after 1400
```

Das Erfolgssignal lautet `STRIDE PASS`. Für die Standbeinbilder in einer grafischen Sitzung ein weiteres leeres Testprofil verwenden.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --path game --resolution 960x540 --fixed-fps 30 --disable-render-loop -s "$PWD/tools/characters/check_stride.gd" --quit-after 1400 -- --pictures
```

Die PNG-Dateien liegen im Godot-Benutzerordner unter `stride-off-*.png` und `stride-on-*.png`. Die Messungen verwenden feste Zeitschritte. Daraus lässt sich keine Bildrate auf Android oder PC ableiten.

## Offene Punkte

* An der kleinen Bühne sind die drei sichtbaren Treppenstufen in `neighborhood.gd` Dekoration. Die Kapsel läuft auf dem Gelände bis zur senkrechten Bühnenkollision. Die Rampenprüfung nutzt den vorhandenen schrägen Collider. Für #8 und #10 bleibt eine abgestimmte begehbare Treppengeometrie mit getrennten Trittflächen nötig.
* Die Bühnenzufahrt ist eng. Vor dem Lautsprecher muss die Wendefläche in der Welt geprüft werden. Die Teststrecke enthält keine selbstständige Suche nach einer freien Bühnenzufahrt.
* Die Abtastung ist auf den gesteuerten Zweibeiner und eine Rollstuhlroute begrenzt. Im aktiven Fall kommen bis zu zwei beziehungsweise drei kurze Bodenabfragen je Physikschritt hinzu. Übergänge, abrupte Richtungswechsel, Fussball und längere Sitzungen auf Zielgeräten bleiben für die visuelle und technische Abnahme offen.

## Nachtest mit dem gemeinsamen Stand 0e2aac3

Für den neuen Test wurde #21 einschliesslich #24 eingebunden. Der Abschnitt oben dokumentiert den früheren Stand. Auf dem aktualisierten Bewegungscontroller ergaben sich 215 Höhenmessungen und 195 horizontale Paare. Die mittlere Höhenabweichung sank mit der Fusskorrektur von 26,06 auf 3,75 mm. Die horizontale Abweichung sank von 1,86 auf 0,94 mm. Kiste, Wendung und Handpunkt am Greifring bestanden die bisherige Kontaktprüfung. Der Testaufbau setzt die Endpunkte der Rollstuhlroute weiterhin selbst. Kollisionsflächen der sichtbaren Treppenstufen und der selbständige Weg zur Rampe bleiben offen.

![Drei Momente aus der Hauptszene. Links bisherige Führung, rechts Führung nach dem animierten Ellbogen.](elbow-turn.jpg)

Der rechte Ellbogen lag beim Wenden der Zange zeitweise eng am Oberkörper. Die Armsteuerung verwendet beim Grillieren jetzt die animierte Ellbogenposition mit einem seitlichen Versatz proportional zur Oberarmlänge. Die Projektion auf die Ebene senkrecht zur Griffachse behält das Handziel bei. Für den Fall einer verschwindenden Projektion bleibt die bisherige Richtung verfügbar.

Für beide Bildspalten wurde die gebündelte fiktive Rolle adult0 in einer frischen Sitzung in der Hauptszene bei X −28,82 und Z −12,35 aufgestellt. Godot 4.8, Compatibility, 960 × 540, Stufe 1, Spielminute 973 beim Aufstellen, 15 feste Zeitschritte pro Sekunde. Start über die normale Grillaktivität, Kamera für den Vergleich gesetzt, Bedienoberfläche weitgehend ausgeblendet. Die Aufnahme zeigt eine Testbewegung. Der sichtbare Grill ist die bisherige Requisite des Clips. Sie belegt keine M11-Abnahme oder Gerätebildrate.

Der Test in `game/tests/grill_contact.gd` prüft je 85 Posen der sechs gebündelten Erwachsenen. Er misst die seitliche Auslenkung des Ellbogens gegenüber der Schulter in Oberarmlängen. Die kleinste Auslenkung stieg von 0,043 auf 0,084, die grösste von 0,407 auf 0,562. Die Abstände von Handpunkt zu Griffachse und Flügeli-Mitte zu Zangenspitze blieben unter der bisherigen Grenze von 5 mm. Das prüft die Knochenziele. Fingerauflage, Stoffkontakt und natürliche Übergänge sind gesondert zu beurteilen.

## Kiste auf dem gemeinsamen Stand 550bfe3

![Greifen, Hocke und Anheben in der Hauptszene mit der fiktiven Rolle adult0. Links bisher, rechts mit angepasster Hocke und Handhaltung.](crate-hands.jpg)

Die bisherige Prüfung der Handziele konnte bestehen, während der Oberkörper in die Kiste eintauchte. Jetzt verschiebt die Figur das Becken abhängig von der Entfernung zur Kiste. Beim Hocken bleiben die Füsse länger am Boden verankert. Die Arme greifen seitlich um die Knie herum. Die Ausrichtung der Handfläche bestimmt das Ziel des Handgelenks, und vier Finger jeder Hand folgen der Seitenwand. Die sichtbare Kiste wird weiter vor dem Körper getragen. Die Positionsdaten für Missionen, Ablage und Speichern bleiben bei Life.

Beide Spalten stammen aus Godot 4.8, Compatibility, 768 × 432, 15 feste Schritte pro Sekunde. Die Aufnahme verwendet frische Sitzungen, Stufe 1, Startminute 973 und dieselbe Testkamera mit weitgehend ausgeblendeter Oberfläche. Links läuft der Stand e7732f1. Nach dem Weg über die Bühne steht die Figur bei X −31 und Z −5,52, die Kiste bei X −31 und Z −6. Die Kamera blickt aus dem Versatz (1,65 / 0,47 / −1,49) zum Spieler mit 0,07 m Höhenversatz, FOV 47°. Die Bilder zeigen die Schritte 408, 410 und 414 der gesteuerten Sequenz ab Schritt 0. Die einfache Box ist das vorhandene Spielobjekt.

Der oben beschriebene Test in `tools/characters/check_stride.gd` dreht die Figur beim Tragen zusätzlich um rund 41°. Bei 30 festen Schritten pro Sekunde blieben die Handziele in 90 Messungen mit vollem Gewicht innerhalb von 1 mm. In der mittleren Greifphase blieb der seitliche Abstand zur Körpermitte über 32 cm. Die drei geprüften Wirbelsäulenpunkte lagen mindestens 30 cm ausserhalb der Box. Der Test prüft auch, ob die lokale Transformation des sichtbaren Kindes beim Loslassen zurückgesetzt wird.

Die Messung von Gelenken deckt keine vollständigen Haut- oder Stoffoberflächen ab. Offene Punkte sind der Daumenkontakt, andere Ausgangswinkel, sehr schnelle Wendungen während des Loslassens und Greifen während der Fortbewegung. Die erweiterte Führung betrifft nur die Getränkekiste. Die anderen Gegenstände verwenden die bisherige Handsteuerung.

## Nachtest an der Rampenkante und beim Abbremsen

Die Bodenabfrage folgte bisher dem animierten Knöchel. An der oberen Rampenkante konnte sie dadurch die nächste Fläche treffen, obwohl der Standfuss noch auf der Schräge verankert war. Solange der Fuss feststeht und in Reichweite liegt, läuft die vorhandene Bodenabfrage jetzt durch den Kontaktpunkt. Beim Clipwechsel berücksichtigt die Höhe zusätzlich die Neigung der Schuhsohle relativ zur Ruhepose. Dafür werden die Abstände zu Zehen und Ferse näherungsweise aus dem Erwachsenenrig übernommen. Es kommen keine weiteren Physikabfragen hinzu.

Der 30-Hz-Test mit der fiktiven Besetzung liefert für 215 Messungen eine mittlere absolute Knöchelhöhenabweichung von 2,13 mm gegenüber 3,75 mm in 8eaf234 und 26,06 mm bei abgeschaltetem Ausgleich. Die Grenze für diese feste Teststrecke liegt jetzt bei 3 mm. Die mittlere horizontale Abweichung stieg gegenüber 8eaf234 leicht von 0,94 auf 0,97 mm. Ohne Korrektur waren es 1,86 mm. Gemessen werden Standphasen an einer konkreten Rampe. Die Sohlenform, alleinstehende Stufen und schnelle Wendungen bei grossen Zeitschritten bleiben gesondert zu prüfen.

## Zusammenführung mit ad929f7 aus #21

![Die fiktive Rolle adult0 an der Getränkekiste und am festen Grill im gemeinsamen Quartier.](crate-kettle.jpg)

Die bisher gezeigte einfache Kiste wurde in #21 durch die Flaschenkiste ersetzt. Die obige Bildreihe zeigt den Stand nach dem Zusammenführen. Die Hocke nutzt jetzt die Beckenverschiebung und Knieführung des gemeinsamen Kandidaten. Der Oberkörper erhält mehr Abstand zur Kiste bei einer kurzen frontalen Annäherung. Der seitliche Verlauf der Hände, die Ausrichtung der Handgelenke und der Stützpunkt an der Rampe bleiben erhalten. Die gemeinsame Grillsteuerung stellt die Zange auf die Rosthöhe ein und blendet die mobile Schale an der Station aus.

Die Aufnahme verwendet den obigen Aufbau mit ausgeblendeter Bedienoberfläche und der fiktiven gebündelten Besetzung. Die letzte Reihe zeigt die Übung am festen Grill mit zwei Testkameras. Der Lauf startet die Übung durch `practice_at_kettle()` am Ende des Wegs. Das ist keine Abnahme der M11-Mission. Für weitere Prüfungen auf demselben Stand sind die öffentlichen Tests `res://tests/crate_contact.gd` mit beiden in `tools/check_game.sh` aufgeführten Abständen und `res://tests/free_grill.gd` vorgesehen. Die Handflächen folgen Zielen an der Aussenwand. Die Finger umschliessen die Grifföffnungen noch nicht einzeln.

## Im Stand zur Getränkekiste drehen

![Gleicher Drehwinkel mit der fiktiven Rolle adult0. Links die bisherige Drehung auf beiden Sohlen und rechts die abwechselnden Schritte.](crate-turn.jpg)

Der gemeinsame Stand aus #21 mit 374c96e führt die Spielfigur vor dem Griff zur Getränkekiste. Solange der Spieler sich im Stand ausrichtet, führt der Beinlöser jetzt zwei bis vier Schritte entlang des tatsächlich zurückgelegten Drehwinkels aus. Beim Schwingen steigt der Knöchel an. Das andere Bein behält seine Richtung und die Hüfte wandert zur Stützseite. Die Steuerung bestimmt weiterhin Drehgeschwindigkeit, Abbruch, Laufweg und Zeitpunkt der Übergabe. Der Löser verwendet dieselben beiden Bodenabfragen wie bisher.

Beide Spalten zeigen die Hauptszene in Godot 4.8 mit dem Compatibility-Renderer bei 768 × 432 und 30 festen Schritten pro Sekunde. Links läuft 9388d80. Start am ursprünglichen Standort der Kiste mit 79 cm Abstand in positiver Z-Richtung, Drehwinkel 140°, Uhrzeit 18 Uhr. Nach 15 Vorlaufbildern erfolgt die normale Aktion in Schritt 6. Die Bilder zeigen die Schritte 8, 10, 16 und 40. Die Testkamera blickt mit 38° Öffnungswinkel aus dem Versatz (−1,77 / 0,25 / 0,84) auf den Startpunkt mit Versatz (0 / −0,47 / −0,03). Für die letzte Zeile wechselt der Blick auf die Hände.

Der Test in `tools/characters/check_stride.gd` unterbricht die Annäherung nach elf Bildern, damit der anschliessende separate Greiftest mit derselben Kiste läuft. Bei +140° und −140° ergaben sich je vier Wechsel und 46 bis 48 mm maximale Knöchelhebung über der örtlichen Standhöhe. Die grösste horizontale Bewegung des Stützknöchels zwischen zwei aufeinanderfolgenden Messungen mit demselben Gegenfuss über 20 mm betrug 0,48 mm. Gemessen werden Gelenke, keine Sohlenflächen. `res://tests/crate_approach.gd` prüft separat das Erreichen der Kiste, Abbruch und Hindernisse.

Die Schritte gelten für die automatische Ausrichtung im Stehen ab rund 18°. Bei freien Richtungswechseln, während des Laufens und beim Tragen gilt weiter die bisherige Bewegung. Ein Abbruch mitten im Schritt kann die Füsse abrupt in die normale Pose zurückbringen. Bei niedrigen Bildraten kann ein kurzer Schritt zwischen zwei sichtbare Bilder fallen. Eine Leistungsabnahme auf Hardware steht aus.

## Platz zwischen Knien und Unterarmen

Bei kurzem Griffabstand lenkte die Kniehilfe den Oberschenkel bis in die Unterarmbahn. Der seitliche Anteil der Knieausrichtung ist jetzt auf 0,20 begrenzt. Der Kistentest in `tools/characters/check_stride.gd` prüft zusätzlich den Abstand jedes Kniegelenks zur Strecke zwischen Ellbogen und Handgelenk auf derselben Seite. Bei der fiktiven Rolle adult0 und 49 cm Ausgangsabstand stieg das Minimum über die 75 Schritte von 53 auf 158 mm. Die Testgrenze beträgt für diese feste Strecke 135 mm.

Damit die Knie zur anderen Seite hin nicht die Kiste berühren, wurde auch der vorhandene Test `res://tests/crate_contact.gd` mit `--fixed-fps 15`, `--close` und den sechs Rollen 0 bis 5 ausgeführt. Der kleinste Abstand zwischen Kniegelenk und Box betrug 83 mm bei Rolle 3. Die Grenze im Spieltest liegt bei 60 mm. Beide Prüfungen verwenden die fiktive Besetzung und messen Abstände am Skelett. Eine sichtbare Durchdringung beliebiger Kleidung kann dadurch nicht ausgeschlossen werden.

## Nachtest mit dem Kiesweg aus 62073e3

#21 hat die Sohlenkorrektur und das Abtasten am Standfuss übernommen und berücksichtigt zusätzlich den sichtbaren Belag. Der Kistentest liest wie die Gangprüfung die Höhe des Belags. Auf der Rampenstrecke sank die mittlere absolute Höhenabweichung der 215 Messungen auf 1,51 mm, die mittlere horizontale Abweichung von 195 Standphasenpaaren auf 0,91 mm. Ohne Beinlöser wurden 23,91 und 1,86 mm gemessen. Die Drehung mit vier Stützwechseln und der Mindestabstand zum Unterarm blieben im Test unverändert.

## Kistengriff und Armhaltung

![Godot im Spiel, bisherige Fassung links und neue Fassung rechts](crate-grasp.jpg)

Die vier Bildpaare zeigen die fiktive Spielfigur adult0 im Hauptspiel vor der Bühne. Links läuft 6e4a932, rechts die angepasste Armführung. Beide verwenden dieselbe gebündelte GLB-Datei. Der Test setzt die Figur vor der Strecke ein und die Kiste an den Bühnenzugang. Anschliessend steuern reproduzierbare Eingaben die Bewegung. Am Ende der Annäherung löst die normale Aktion den Griff bei knapp 60 cm Abstand aus. Die Aufnahmen nutzen dieselben Testkameras bei gleicher Tageszeit und 15 festen Schritten pro Sekunde. Auflösung pro Einzelbild 784 × 441. Die Bilder zeigen die ungedrehte Kiste.

Der Daumen liegt oberhalb der Leiste, die anderen Finger krümmen sich durch die Öffnung. Beim Lösen bewegt sich die Hand zunächst seitlich. Der Ellbogen senkt sich unter Last und weicht in der Hocke dem Knie aus. In 96 Handproben beim Gehen mit der Kiste sank der mittlere seitliche Abstand von Schulter zu Ellbogen von 197 auf 145 mm. Die Höhenänderung und die Handform sieht man besonders im zweiten und dritten Bildpaar.

### Test mit der gebündelten Besetzung

Im Projektstamm mit Godot 4.8 und einem separaten Benutzerverzeichnis pro Aufruf ausführen. Für jede der sechs Rollen wird die nahe Aufnahme einschliesslich Gehen, Halt und Ablage in zwei Orientierungen geprüft. Die Vierteldrehung legt die längere Kistenseite in Bewegungsrichtung. Ohne Ausgleich lag in einer Zwischenfassung das Kniegelenk von adult3 dabei bis zu 12 mm innerhalb der Kistenhülle. Die Spielfigur führt die Last nun in dieser Stellung 55 mm weiter vorn und setzt die Hüfte beim nahen Griff zurück. Die Position des abgelegten Gegenstands und die Missionsauswertung bleiben unverändert.

```bash
for role in 0 1 2 3 4 5; do
    for direction in "" "--across"; do
        XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 \
            -s tests/crate_contact.gd --quit-after 620 -- "--role=$role" --close $direction
    done
done
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 \
    -s tests/crate_approach.gd --quit-after 1350
```

Der Test misst die Gelenke nach der Korrektur. Pro Lauf ergaben sich 116 Handproben bei vollem Griff ausserhalb der Hocke. Der äussere Gelenkpunkt des Mittelfingers muss unter der Unterkante der Leiste und innerhalb der Seitenwand liegen. Der letzte Daumenansatz muss über der Leiste liegen. Die Messung prüft einen Teil der Hand und den Abstand vom Kniegelenk zur Hülle. Hautkontakt, Überschneidungen der einzelnen Finger und alle Zwischenstellungen der Ablage bleiben gesondert zu beurteilen. Das Journal dreht die Kiste weiterhin unmittelbar. Der Test des Journals prüft vier Annäherungen und den Griff nach dem Drehen. Die Spielaufnahmen und der Testlauf sind keine Leistungsmessung auf Zielhardware.

Mit der langen Kistenseite quer zur Laufrichtung betrug der kleinste Abstand vom Kniegelenk zur Kistenhülle 82,8 mm. Nach einer Vierteldrehung waren es 66,6 mm. Alle zwölf Läufe bestanden den Grenzwert von 60 mm. Zusätzlich liefen die ungedrehte Standardprobe und die schräge Annäherung. Beim Drehen über das Journal bleibt der Handpunkt innerhalb der bisherigen Toleranz von 40 mm zur Seitenebene. Der CI-Lauf enthält zusätzlich die nahe Vierteldrehung mit adult3.

### Nachprüfung auf dem gemeinsamen Stand 488e7cc

Bei 60 Hz fiel der Abstand zwischen Knie und Unterarm vor dem Zupacken kurz unter 135 mm. Beim Abstellen verfehlte die kürzeste getestete Reichweite den Griff um bis zu 26,7 mm. Die Schulter folgt jetzt in den letzten Graden der Armstreckung um bis zu 35 mm im Skelett. Ober- und Unterarm behalten ihre Längen. Das Knie öffnet sich weniger stark und das Handgelenk bleibt bis kurz vor dem Griff weiter aussen. Das Vergleichsbild oben zeigt die erste Änderung am Griff vor dieser Nachkorrektur.

Sechs fiktive Erwachsene, zwei Ausrichtungen, identischer Ablauf wie oben. Für die dichtere Abtastung im Schleifenaufruf `--fixed-fps 60`, `--quit-after 920` und hinter dem Trenner zusätzlich `--dense` verwenden.

| Hz | Richtung | Kleinster Abstand Knie zur Kistenhülle | Kleinster Abstand Knie zur Unterarmachse | Handproben aufrecht pro Rolle |
|---|---|---:|---:|---:|
| 15 | Ausgangslage | 80,9 mm | 172,4 mm | 116 |
| 15 | Vierteldrehung | 64,8 mm | 152,4 mm | 116 |
| 60 | Ausgangslage | 78,0 mm | 151,5 mm | 470 |
| 60 | Vierteldrehung | 61,5 mm | 141,9 mm | 470 |

Alle 24 Durchläufe bestanden. Bei voller Griffstärke blieb die Distanz des rechnerischen Handpunkts zum Ziel unter 0,01 mm. Für den CI-Lauf sind die dichten Proben für adult3, die Ablage mit adult1 und die Vierteldrehung mit adult5 ausgewählt. Die kleinste Reserve von 1,5 mm zur 60-mm-Grenze ist knapp. Die Prüfungen erfassen weder jedes Gefälle noch jede mögliche Drehung während der Übergabe.

### Dreistufiger Bühnenaufgang

![Seitliche Godot-Aufnahmen desselben Weges vor und nach dem Einbau der Trittflächen](stage-steps.jpg)

Links die Stufen aus 3d430d4 ohne Kollision, rechts der neue Aufgang. Steuerung, Testkamera und Licht sind identisch. Aufnahmen der fiktiven adult0 in der Hauptszene, feste 30 Hz, Schritte 57, 74, 91 und 115 ab dem Losgehen bei z = −3,48. Die linke Figur steckt vor der Bühnenwand fest. Rechts erreicht sie die Plattform und kehrt um. Die Positionen unterscheiden sich wegen der Kollision.

Die drei sichtbaren Stufen teilen nun ihre Masse mit einem konvexen Körper. Dadurch kann die Spielerkapsel über eine durchgehende Fläche bis zum Bühnenboden gleiten. Auf dieser Fläche verwendet die Beinkorrektur die horizontalen Tritte in 20, 40 und 60 cm Höhe. Die seitliche Rampe, die Weltposition der Bühne, die Steuerung und das Speicherformat bleiben gleich.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 \
    -s tests/stage_steps.gd --quit-after 950
```

Zwei Startabstände, Aufstieg und Rückweg. Der Test prüft die Höhe der Kapsel, die Rückkehr auf den Platz und die Auflagepunkte für die Füsse. Alle drei Stufen wurden erfasst, mit 121 Proben über beide Wege. Der höchste Punkt der Kapselunterkante lag 60,1 cm über dem Ausgangsniveau. Diese Messung belegt keine lückenlose Sohlenauflage im Schwung. Lange Schritte können eine Stufe überspringen. Schräge Annäherung und Sprint über die seitlichen Kanten sind offen.

## Griff an der Grillzange und Abgleich mit e687b7d

![Freies Grillieren im Quartier, alter Griff links und geschlossene Hand rechts](tongs.jpg)

Beide Bildspalten zeigen die fiktive Rolle adult0 am bestehenden Kugelgrill, aufgenommen in Godot 4.8 mit GL Compatibility und Mesa llvmpipe. Der Ablauf startet die Hauptszene und wählt die Übung über den Dialog. Tageszeit, Kamerapositionen und Animationszeiten sind vorgegeben. Die Bedienoberfläche ist bis auf die Quellenangabe ausgeblendet. Links läuft die Griffsteuerung aus 9c7830d, rechts die neue. Die Zange berührte zuvor einen berechneten Punkt mitten in der Hand. Die Finger blieben offen und die Griffschienen schnitten durch den Handrücken.

Die Hand folgt jetzt der Längsachse. Der Unterarm erreicht den Griff über das Handgelenk. Die Finger schliessen sich um die beiden Schienen, der Daumen liegt gegenüber. Bei maximaler Reichweite rücken Zange und Grillgut zusammen in Reichweite. Die geänderte Darstellung beeinflusst weder die Eingabe noch die Bewertung der Grillrunde. Die Zange dreht sich weiterhin innerhalb der Hand. Die Unterarmdrehung und die Abstände zwischen Fingerkuppen und Schienen brauchen weitere Arbeit.

Geprüft mit den fiktiven Rollen und frischen Spielständen im gemeinsamen Projekt, jeweils mit Godot 4.8 und dem Parameter `--headless --path game`.

| Test | Befund |
| --- | --- |
| `--fixed-fps 60 -s tests/grill_contact.gd` | 6 × 85 Posen. Der nächstgelegene verformte Hautpunkt liegt je Pose 9,34 bis 13,67 mm von einer Schienenachse entfernt. Die sechseckigen Griffe haben 9 mm Aussenradius. Der grösste Winkel zwischen Unterarm und Hand beträgt 38,88 Grad aufgerundet. |
| `--fixed-fps 15 -s tests/free_grill.gd` | Alle sechs Rollen erreichen die Station, greifen, grillieren oder brechen ab. Auch Annäherung vom Rand und tragbarer Grill geprüft. |
| `--fixed-fps 60 -s tests/crate_contact.gd -- --across --dense --role=3` | Beim Anheben der weit entfernten Querkiste schrumpfte der Abstand des rechten Kniepunkts auf 57,97 mm. Das Becken bleibt beim Übergang länger hinten. Der minimale Abstand beträgt jetzt 66,10 mm. |
| Dieselbe Kistenprüfung über alle sechs Rollen mit und ohne `--close` | Alle zwölf Durchläufe erfüllen die unveränderten Grenzwerte. Kleinster Abstand zwischen Kniepunkt und Kiste 61,46 mm, zwischen Kniepunkt und Unterarmachse 151,54 mm. |

Die Messung prüft die Hautpunkte im Bereich des Griffs. Sie erfasst keine vollständige Dreieckskollision oder Kontaktkräfte. Ein kleiner Luftspalt bleibt möglich. Die Aufnahme ist kein Nachweis der Bildrate auf Mobilgeräten. Das gemeinsame Kistenverhalten von #8 samt zusätzlicher Kamera und den erweiterten CI-Prüfungen ersetzt die frühere Schulterkorrektur in diesem Zweig. Die Stufenprüfung bleibt erhalten.

## Abstand der Unterkante zum Rost

![Zwei Zeitpunkte am selben Rost mit der fiktiven Rolle adult0 vor und nach der Höhenkorrektur](grate.jpg)

Die Nahaufnahme mit demselben Kamerapfad zeigt links den Stand 86548c0, rechts die zusätzliche Höhenkorrektur. Aus dem früheren Mindestabstand des Mittelpunkts von 32 mm liess sich kein Kontakt der Unterkante mit der Rostebene ableiten. In der linken Bildspalte sank die unterste Spitze bei der Drehung unter diese Ebene. Bei der Bewegung richtet sich der Zuschlag nun nach der Neigung des Werkzeugs und der Skalierung der Figur. Beim tragbaren Modell stammt die Bezugshöhe aus dem Knochen der Schale.

Der Test `--fixed-fps 15 -s tests/free_grill.gd` bestimmt am fest eingebauten Grill die tiefste an den Flügel gebundene Ecke im Weltkoordinatensystem während des vollen Griffs. Vorher lagen die Minima der sechs Rollen zwischen −17,22 und −10,73 mm, danach zwischen +2,73 und +4,26 mm. Der Test verlangt mindestens null und weniger als 20 mm pro Durchlauf. Er prüft die Ebene des stationären Rosts. Die Zwischenräume einzelner Stäbe, die Überblendung und der Kontakt mit den Zangenbacken bleiben offen.

## Schuhkanten beim schrägen Auf- und Abstieg

![Godot, fiktive Rolle 0 am Bühnenaufgang. Links vor und rechts nach der Korrektur, oben beim Aufstieg und unten beim Abstieg](step-edge.jpg)

In der gemeinsamen Hauptszene passiert ein Fuss beim Drehen mit einer Ecke zuerst die nächste Stufe. Die drei Messpunkte entlang der Fussmitte aus `37e9c0d` übersahen das. Dies fiel beim Nachmessen an den verformten Schuhen auf. Die Darstellung verwendet jetzt 14 Randpunkte in Einheiten der Standhöhe des Knöchels. Dieselbe Drehung und Hangneigung wie im Beinlöser richten die Sohle aus. Der Anstieg beginnt auf den letzten 58 mm vor der Kante. Bei 120 mm hoben beide Füsse beim Abstieg teilweise zu früh ab. Die Prüfung läuft nur in der Nähe der Stufen. Kollision, Weg, Spielstand und gemeinsame Steuerung bleiben unverändert.

`game/tests/stage_steps.gd` prüft weiterhin die alten Messpunkte und zusätzlich die an den Fuss gebundenen Meshpunkte nach der Gelenkkorrektur. Das hier verwendete Schuhwerk hat je Eckpunkt genau einen Einfluss. Für jeden Zeitpunkt innerhalb der Stufenfläche zählt der tiefste Abstand zur jeweiligen Oberkante. Der Vergleich verwendet die beiden schrägen Durchläufe bei 30 festen Schritten pro Sekunde. Die Aufnahmen zeigen die fiktive Rolle 0 bei gleichem Bildindex, Licht und Blickwinkel je Zeile. Kamera und Ausblendung der Bedienoberfläche dienen der Sichtprüfung. Die erste Zeile entspricht Prozessbild 477, die zweite 814. Alle Angaben in der Tabelle sind Beträge der tiefsten Überschneidung auf der gesamten Strecke.

| Fiktive Rolle | Vorher in mm | Jetzt in mm | Jetzt innerhalb von ±30 mm |
|---|---:|---:|---:|
| 0 | 110,38 | 9,68 | 167 / 170 |
| 1 | 76,79 | 6,08 | 160 / 163 |
| 2 | 65,78 | 3,80 | 166 / 168 |
| 3 | 81,95 | 2,28 | 167 / 169 |
| 4 | 79,61 | 4,20 | 164 / 166 |
| 5 | 85,36 | 0,00 | 167 / 174 |

Wiederholen aus dem Repository mit leerem Godot-Benutzerdatenordner und dem gebündelten Kader.

```sh
godot --path game --headless --fixed-fps 30 --quit-after 3700 -s res://tests/stage_steps.gd -- --all-roles
```

Für den Vorher-Wert lief eine zusätzliche Messung mit den alten Skripten und denselben Eingaben. Die Untergrenze im Test liegt bei −20 mm und pro Rolle müssen mindestens 90 Prozent der Messungen innerhalb ±30 mm liegen. Der Test allein belegt keinen lückenlosen Bodenkontakt. In der ergänzenden Messung an der Stufenmitte der Strecke gab es bei Rolle 5 im Abstieg noch zwei aufeinanderfolgende Messungen mit rund 177 mm Abstand über dem Holz. Ausserhalb der drei Trittflächen wird der Abstand zum Podest und Kies hier nicht erfasst. Seitliches Gleiten, andere Schuhe, Sprint und andere Frameraten brauchen eigene Prüfungen. Aufzeichnung mit Godot 4.8 Compatibility und Mesa llvmpipe, ohne Leistungsabnahme auf einem Mobilgerät.

## Selbstständiger Bühnenbesuch nach M12

![Gleicher Bühnenbesuch im Spiel. Links die fiktive Rolle auf 012a917, rechts mit der Höhenkorrektur](landing.jpg)

#8 hat in `012a917` bereits die Sohlenkorrektur übernommen. Die neue Auffahrt ist flacher, die Wendefläche ist frei und die Rolle besucht die Bühne selbstständig. Deshalb entfällt die zusätzliche Abtastung der Radbögen aus dem Versuch auf der alten Bühne. Die Zahl der Strahlabfragen pro Aktualisierung bleibt bei drei.

Die erste Fahrt mit fest vorgegebenen Wegpunkten übersah einen kurzen Einbruch am oberen Rand. Auf dem tatsächlichen Weg nach M12 sank das Rad bei 30 festen Schritten pro Sekunde bis zu 29,85 mm in die Bretter. Ein Strahl kann an der Naht die Stirnseite der Rampe treffen. Über dem bereits erreichten Podest bildet dessen sichtbare Oberfläche jetzt auch in diesem Fall die untere Grenze der Radauflage.

Beide Bilder zeigen Prozessbild 798 des gleichen Laufs mit der kleinen Bühne und dem Gespräch an der Rampe. Die Steuerung und die Kameraposition sind gleich. Der Modellursprung liegt bei gleichen horizontalen Koordinaten rechts 33,58 mm höher. Die Vergleichskamera verbirgt die Bedienanzeigen bis auf die Quellenangabe.

`chair_landing.gd` erweitert den vorhandenen Test `stage_visit.gd`. Beide Bühnenvarianten behalten den selbst geplanten Weg, die Wende, die Rückkehr und die bisherigen Kollisions- und Dialogprüfungen. Auf der kleinen Bühne wird für das Gespräch angehalten. Nur der Spieler wird dazu im Test versetzt. Im oberen Meter erfasst ein nachgeschalteter Skelettmodifikator die starr gebundenen Meshpunkte der Hinterräder und der beiden kleinen Rollen im Rahmen. Er misst senkrecht zu den jeweiligen Brettoberseiten und spart die Fugen aus. Die Tabelle enthält die Summe der geprüften Posen und die Extremwerte über beide Bühnen.

| Feste Schritte je Sekunde | Posen | Tiefste Überschneidung | Grösster Abstand |
|---|---:|---:|---:|
| 15 | 72 | 1,48 mm | 10,75 mm |
| 30 | 142 | 1,69 mm | 11,52 mm |
| 60 | 284 | 1,92 mm | 11,54 mm |

```sh
for hz in 15 30 60
do
  godot --headless --path game --fixed-fps "$hz" --quit-after 8300 -s tests/chair_landing.gd
done
```

Die CI nutzt denselben Besuch bei 30 festen Schritten, da der Fehler bei 15 Schritten im Vergleichslauf unsichtbar blieb. Der Test setzt die Grenzen bei 20 mm Einsinken und 45 mm Abstand. Für die kleinen Rollen zählt der tiefste Punkt beider Räder zusammen. Die Auflage jedes einzelnen Vorderrads, Querfahrten, die Berührung der Fingerflächen mit dem Greifring und die Leistung auf realen Geräten bleiben offen.

### Frühere Auffahrt

![Historischer Vergleich mit der früheren höheren Rampe](tyres.jpg)

Dieses Paar dokumentiert den Zwischenstand `7488248` und den Versuch aus `46f309a` auf der früheren Bühne. In dieser separat vorgegebenen Fahrt sank die maximale Überschneidung von 81,4 auf 4,4 mm. Die Geometrie und der Testweg haben sich seither geändert. Für den aktuellen Stand gilt der Vergleich zum selbstständigen Besuch oben.

## Blickkontakt bei Gesprächen

Stand von #21 bis 40f1cee übernommen. Damit liegen Kiste, Grill, Treppen und der letzte Radkontakt bereits im gemeinsamen Spiel. Der nächste Schritt in #9 ergänzt den vorhandenen Kopfmodifikator um eine optionale Augenbewegung. Er gilt auch für gestellte Gespräche mit einem zugewiesenen Partner. Bei anderen Aktionen bestimmen die Clips selbst die Augenbewegung.

### Vertrag für kompatible Figuren

- Zwei unmittelbare Kinder von `head` mit den Namen `Gaze.L` und `Gaze.R`. Die Drehpunkte liegen in den Augäpfeln. Die Blickrichtung in der Ruhepose des importierten Skeletts ist +Z. Lokale Knochenachsen dürfen davon abweichen.
- Beide Augen bleiben getrennt gewichtet. Die Lidsteuerung gehört weiter zum Gesicht. Bei fehlendem oder unvollständigem Paar behält die vorhandene Kopfsteuerung ihre Wirkung.
- Ziel ist das Kopfzentrum des Gegenübers im jeweiligen Koordinatensystem. Die zusätzliche Rotation ist je Auge auf 0,115 rad horizontal und 0,085 rad vertikal begrenzt. Die Drehung klingt am Gesprächsende ab. Animierte Blickwechsel bleiben erhalten und können den Blick kurz vom Gegenüber ablenken. Die Grenzen gelten für den Zusatz zur Animation.
- Aufwand für das erste kompatible Modell sind zwei neue Knochen, zwei Rotationsspuren je Clip und dieselbe Anzahl an Meshes. Der öffentliche Kader bleibt unverändert. Die neuen Geometrien und die Sichtprüfung bleiben ausserhalb des Repositorys.

### Reproduzierbare Prüfung

`godot --headless --path game --fixed-fps 60 -s tests/eye_contact.gd --quit-after 280` prüft drei synthetische Skelette mit null, einem und zwei Augen. In der Variante mit zwei Augen misst der Test die Richtungsabweichung während der Modifikation und vergleicht sie mit derselben Kopfpose und der vorgegebenen Augenanimation ohne Zusatzrotation. Er prüft zusätzlich die Drehpunkte, die unterschiedliche Ausrichtung beider Augen und die Rückkehr zur ursprünglichen Animation.

Bei 15, 30 und 60 festen Schritten pro Sekunde bestanden alle drei Fälle lokal in Godot 4.8. Bei 60 Schritten verringerte sich der Winkelfehler nach 36 Bildern im Test von 0,0453 und 0,0335 auf je 0,0129 rad. Das ist ein kontrollierter Einzelversuch. Die Messung prüft weder die Pupillentextur noch den Blickkontakt zu den tatsächlichen Augen des Partners. Verdeckungen, Detailstufen auf dem Zielgerät und die visuelle Freigabe bleiben offen.
