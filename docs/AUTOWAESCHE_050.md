# Ein Auftrag am Waschplatz

[Godot-Spielvideo · 35,4 Sekunden](review/wash-050/Autowaesche-bc3f35c.mp4) · [Startmenü des Linux-Exports](review/wash-050/Start-bc3f35c.jpg) · [Spielcode bc3f35c](https://github.com/mentihome/Quartier-drive/commit/bc3f35cc172de4e9d53c551d5308461f0be40940)

## Selber spielen

Den normalen Spielstand mit einer Erwachsenenrolle öffnen. Tagsüber mit freien Händen am Markt zum blauen Punkt vor dem Schild «Autowäsche» gehen. In der Proberunde gibt es keine bezahlten Aufträge.

1. Mit **V** oder der eingeblendeten Taste annehmen. Die Kundin fährt zur Garage und kommt anschliessend zu Fuss ans Schild. Wer auf der Fahrbahn steht, hält das Auto auf.
2. Die Strasse überqueren und beim blauen Ring am Schlauch das Sprührohr aufnehmen. Mit der linken Maustaste oder dem Finger direkt auf den Schlamm drücken und langsam darüberstreichen. Der Wasserstrahl folgt dem Treffer auf der Karosserie. Die Reihenfolge ist frei.
3. Wer unterbrechen will, legt das Sprührohr ab oder öffnet das Menü. Bereits gereinigte Stellen bleiben erhalten. Nur die beauftragte Figur kann weitermachen. Im Inventar stehen Rolle, Fortschritt und nächster Weg.
4. Nach der letzten Stelle legt die Figur das Rohr selbst ab. Zurück ans Schild gehen und die Kundin ansprechen. Erst die Abnahme bucht 12 QF für die ausführende Rolle. Am nächsten Spieltag kann jemand anderes übernehmen.

| Schmutz vor dem ersten Strahl | Nach dem Neustart mit acht sauberen Stellen |
| --- | --- |
| ![Verschmutzte Türen vor dem Waschen](review/wash-050/Schmutz-bc3f35c.jpg) | ![Die untere Hälfte bleibt sauber](review/wash-050/Pause-bc3f35c.jpg) |
| ![Wasser und Sprühnebel an der Tür](review/wash-050/Waschstrahl-bc3f35c.jpg) | ![Saubere Seite vor dem Gang zum Schild](review/wash-050/Sauber-bc3f35c.jpg) |

## Wo das Auto abbiegt

[Direkter Filmvergleich · 14,4 Sekunden](review/wash-050/Anfahrt-bc3f35c.mp4). Zuerst läuft f8c1bb0. Nach 7,2 Sekunden beginnt dieselbe Strecke in bc3f35c. Beide Ausschnitte beginnen im selben Bild der automatisierten Fahrt und enthalten 108 Bilder mit Spielton.

| f8c1bb0 | bc3f35c |
| --- | --- |
| ![Die gerade Zufahrt schneidet den Grünstreifen](review/wash-050/Zufahrt-f8c1bb0.jpg) | ![Einfahrt von der Strasse](review/wash-050/Zufahrt-bc3f35c.jpg) |
| ![Vorherige Fahrt quer zum Strassenverlauf](review/wash-050/Kurve-f8c1bb0.jpg) | ![Die Räder lenken in die Kurve ein](review/wash-050/Kurve-bc3f35c.jpg) |

Die [Fahrkurve](../game/world/market/wash_drive.gd) folgt der Zufahrt, einem Kreisbogen und der geraden Einfahrt. Für den engen Bogen lenken die Hinterräder gegen. Alle vier Räder drehen sich entsprechend ihrem Weg. Der Ausgleich der Höhenunterschiede verwendet die Geländehöhe mit einem Zuschlag für den Strassenbelag. Bei 501 Fahrzeugpositionen lag die nächste Radmitte mindestens 22,4 cm innerhalb der äusseren Randlinie. Diese Stichprobe prüft die simulierten Kontaktpunkte. Ein Test der sichtbaren Reifen anhand der vollständigen Strassengeometrie steht aus.

## Sprühstrahl, Abnahme und Parkplatz

Die ersten beiden linken Aufnahmen stammen aus lokalen Godot-Proben vor dem ersten Commit der Wäsche. Die rechte Spalte stammt aus dem Film von bc3f35c. In der letzten Zeile haben beide Aufnahmen denselben Weg und dieselbe Filmzeit von 5,81 s. Rechts am Bildrand war die erste Parkbucht leer. Der Fehler entfernte auch das Hindernis für die Spielerfigur.

| Vorher | Nachher |
| --- | --- |
| ![Frühe Probe mit harter Schlammkante](review/wash-050/Strahl-Probe.jpg) | ![Feinere Spritzer und ablaufende Kanten](review/wash-050/Waschstrahl-bc3f35c.jpg) |
| ![Die Figur verdeckt den Gast](review/wash-050/Abnahme-Probe.jpg) | ![Beide Rollen im Gespräch mit sichtbarem Kontostand](review/wash-050/Abnahme-bc3f35c.jpg) |
| ![c12be57 mit leerer Bucht](review/wash-050/Parkplatz-c12be57.jpg) | ![bc3f35c mit geparktem Wagen](review/wash-050/Parkplatz-bc3f35c.jpg) |

## Was die Aufnahme belegt

Godot 4.8 zeichnet die normale Hauptszene unter Linux mit GL Compatibility in 1280 × 720 auf. Das Testskript [wash_walk.gd](../game/tests/wash_walk.gd) bewegt eine öffentliche Testfigur automatisiert. Nach dem Start überspringt es den Prolog. Die erste Hälfte benutzt simulierte Touch-Eingaben am Fahrzeug, die zweite die Maus. Die Originalaufnahme enthält die Geräusche aus dem Spiel. Die Vorschau hier ist auf 768 × 432 verkleinert. Die vorgegebenen 15 Bilder/s sind keine Leistungsmessung.

- Die ersten 352 Bilder zeigen den Weg zum Schild, die [Anfahrt](review/wash-050/Kurve-bc3f35c.jpg), die Aufnahme des Sprührohrs und acht gewaschene Bereiche.
- Bei 23,47 s wechselt der Film zum nächsten Godot-Prozess mit demselben Speicherplatz und 100 QF. Es folgen 179 Bilder mit der zweiten Hälfte, Rückweg und Abnahme. Die Leerbilder nach dem Entladen der Szene fehlen. Ein absichtlich ungültiger Speicherplatz verhindert zunächst die Auszahlung. Der nächste Versuch schreibt 112 QF.
- Ein dritter Start ohne Bildausgabe prüft die gespeicherten 112 QF, den Schutz vor doppelter Auszahlung, die Nachtsperre und die erneute Verfügbarkeit am nächsten Tag.
- Zwei weitere Prozesse ohne Bildausgabe prüfen einen zweiten Auftrag. Eine andere Rolle reinigt am Folgetag in umgekehrter Reihenfolge. Nach dem Laden haben die beiden Rollen je 112 QF. Die übrigen vier behalten je 100 QF.

## Daten und Kollisionen

Die [Marktanker](../game/world/market/README.md) liefern den Weg, den Parkplatz und das Sprührohr. Die zwei Karosserieteile sind Trefferflächen für den Strahl. Das Material zeigt den Stand einer Maske mit 16 Bereichen. Jeder tatsächlich gespülte Bereich wird einzeln gespeichert. Die Nummer, der Tag, die ausführende Rolle, die Maske und die Bezahlung liegen im optionalen Feld `summer.car_wash`. Ältere Profile ohne dieses Feld bleiben gültig. Die Belege `car_wash/<Nummer>` müssen lückenlos zu den abgeschlossenen Aufträgen passen. Bei einem Schreibfehler bleiben Auftrag, Geld und Kassenbuch auf dem vorherigen Stand.

[wash_traffic.gd](../game/tests/wash_traffic.gd) prüft eine Person in der Zufahrt, das Weiterfahren, vier Zusammenstösse mit dem stehenden Auto über Tastatur und simulierte Touch-Steuerung, den zweiten Garagenzugang, den Weg der Nachtwache, einen Rollenwechsel und falsche Belege. Beim Laden in der Parkbucht wartet das Fahrzeug, bis der Platz frei ist. Für den gesamten Testlauf `bash tools/check_game.sh` mit Godot 4.8 und getrenntem Testprofil verwenden.

## Grenzen von bc3f35c

Die Kundin erscheint neben dem Auto und geht zum Schild. Das Öffnen der Tür und das Aussteigen sind noch nicht animiert. Gewaschen wird die verschmutzte Seite zum Schlauch. Das bisherige Modell ist kantig. Die Handmessung erfasst einen Zielpunkt am Griff und keine einzelnen Finger. Die simulierten Berührungen ersetzen keinen Gerätetest. Beim erzwungenen Ende der Titelaufnahme mit `--quit-after` meldet Godot zwei belegte Ressourcen der Umgebungsaufnahme. Das ist getrennt von der Korrektur in 772eefb. Dort wartet der Waschtest nach dem Stoppen der Tonkanäle auf den Audiomischer. Reguläres Beenden über die Schaltfläche lief in allen drei geprüften Fenstergrössen ohne diese Meldung.


## Geprüfter Stand

Der Teststand [bc3f35c](https://github.com/mentihome/Quartier-drive/commit/bc3f35cc172de4e9d53c551d5308461f0be40940) hat denselben Spielbaum wie die temporäre GitHub-Prüfrevision 6b9c054 auf c507e74. [Windows und Android](https://github.com/mentihome/Quartier-drive/actions/runs/52420194330) und [Aufnahmen und Renderer](https://github.com/mentihome/Quartier-drive/actions/runs/52420194340) sind bestanden. Die Windows-EXE wurde ohne Bildausgabe geprüft. Auf dem x86-64-Emulator blieb das synthetische Profil beim Upgrade bytegleich. Zwei Kaltstarts luden Schritt 6, Rolle mit Index 2, 137 QF und zwei Kontakte. Ein ARM64-Gerät mit bestehender Installation wurde nicht verwendet.

Lokal bestanden 29 Python-Tests und 102 Godot-Aufrufe. Vier vollständige Durchgänge von M01 bis M27 mit N03 prüfen beide Turnierausgänge, am Haus und am Markt. Die sechs Erwachsenen erreichten jeweils M07. Ein separater Modellwechsel behielt Rolle, Kontakt und Ausrüstung über zwei Neustarts. Die sechs Läufe zum Schutz der Spielstände verwendeten je zweimal die Fenstergrössen 1280 × 720, 1024 × 768 und 1560 × 720. Die Grafikziele auf der Zielhardware und die visuelle Freigabe bleiben offen.
