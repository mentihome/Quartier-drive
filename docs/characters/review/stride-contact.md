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
