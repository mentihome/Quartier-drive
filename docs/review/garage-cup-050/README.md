# M05 · Mit dem Trottinett zum Derby

[20,7 Sekunden aus Godot mit Spielton](fahrt.mp4) ·
[Steuerung und Berührungen](../../../game/tests/garage_cup.gd) ·
[Speicherprüfung mit zwei APKs](../../../tools/garage-proof/continuity.py)

In [db18224](https://github.com/mentihome/Quartier-drive/commit/db18224573662e85c468479c6e7e930d1b01636d)
bietet die Startfahne zwei Wege an. Wer zu Fuss geht, bestätigt die gewohnten
Fahnen. Auf dem Trottinett zählt die Durchfahrt durch das jeweils goldene Tor.
Die Strecke führt auf der Wiese hinter der Leinwand zum Rand des Fussballfelds.

Links ziehen oder WASD zum Lenken. Loslassen bremst, Sprint erhöht das Tempo.
Die Kamera folgt den Kurven, bis man die Sicht selbst dreht. Im abgebildeten Stand db18224
konnte bei einem Seitenblick «Wenden» erscheinen, obwohl die Figur zum Tor
fuhr. Die anschliessende Korrektur prüft, ob die Fahrtrichtung durch die
markierte Toröffnung führt. Der Test dreht die Kamera in zwölf Schritten
und prüft jeden Blickwinkel mit vier verschiedenen Lenkrichtungen. Absteigen mit E oder der Aktionstaste
setzt die Mission zu Fuss fort. Über das Menü lässt sich die Fahrt mit einer
anderen erwachsenen Figur fortsetzen.

## Vier Abschnitte aus den exportierten Spieldaten

| Abschnitt | e968ae4 · bisheriger Weg | db18224 · Trottinett |
| --- | --- | --- |
| Start | ![Bestätigung](start-before.jpg) | ![Beide Startmöglichkeiten](start-after.jpg) |
| Wiese | ![Weg am Grill](wiese-before.jpg) | ![Weg zur ersten Kurve](wiese-after.jpg) |
| Kurve | ![Zweite Fahne](kurve-before.jpg) | ![Freie Fahrt](kurve-after.jpg) |
| Ziel | ![Letzte Bestätigung](ziel-before.jpg) | ![Ergebnis und M06](ziel-after.jpg) |

Godot 4.8 unter Linux hat die jeweiligen APK-Spieldaten geladen. Beide Wege
starten mit derselben öffentlichen Figur an derselben Stelle in M05. Der
Test setzt den Einstieg und steuert danach über die Spielaktionen. Die Bilder
zeigen vergleichbare Abschnitte. Strecke und Kamerawinkel unterscheiden sich.
Die Reihen liefen mit festen 15 Bildern pro Sekunde für die Aufzeichnung.

![Seitenblick über die Blicksteuerung mit einer weiteren Spielfigur](seite.jpg)

Die linke Sohle steht auf dem Brett. Der rechte Fuss stösst ab. Das Radpaar
folgt der Geländeneigung. Die Hände folgen den beiden drehbaren Griffen.
Die Kameradrehung in der Seitenansicht kommt aus der normalen Blicksteuerung.
[Blender-Quelle des Trottinetts](../../../tools/garage_scooter.py)

## Was im Film zu hören ist

Die Fahrt startet nach der Auswahl ungefähr bei Sekunde vier. An allen vier
Toren lief das räumliche Rollgeräusch auf dem Effektkanal. Das Tempo steuert
Tonhöhe und Pegel. Beim Zieleinlauf um Sekunde elf endet das Geräusch. Ab
Sekunde 15 ist die Zeitentafel im Vereinslog zu sehen.

Bild und Ton kommen aus derselben Sitzung mit PulseAudio. Die Ausgabe enthält
keine nachträglich unterlegte Tonspur, private Musik, Sprachaufnahmen oder
Referenzbilder. Auf dem CPU-Renderer schwankt die Dauer zwischen zwei
aufgezeichneten Bildern. Beim Kodieren bleiben deren Zeitstempel erhalten.
Die maximale Amplitude der aufgenommenen PCM-Spur lag bei −19,1 dBFS.
[Herkunft des Rollgeräusches](../../../game/audio/effects/SOURCES.md)

## Prüfweg

- 225 Messpunkte im Test mit Figurenwechsel und Neustart. Auf dem APK-Inhalt
  zusätzlich sechs Erwachsene bei simulierten 30 und 60 Bildern pro Sekunde.
  Über 3 243 Messpunkte lagen die maximalen Abweichungen der Handmitte zum
  jeweiligen Griff unter 2 cm und des linken Knöchels zum Ziel unter 1 mm.
  Gemessen im Skelett nach der Korrektur. Damit ist nicht jede Überschneidung
  von Kleidung, Händen oder Schuhen mit dem Modell ausgeschlossen.
- Die Kampagne durchläuft M01 bis M27 und N03 auf zwei Wegen. Der Meisterweg
  fährt mit simulierten Touch-Eingaben, der Platzierungsweg geht zu Fuss.
  27 einmalige Hauptauszahlungen pro Durchlauf. Das Überschreiten der
  Richtzeit von acht Sekunden blockiert die Geschichte nicht.
- Die Paketprüfung mit dem Godot-Editor auf Linux verwendet die eingebetteten
  Daten von EXE, APK und Linux-Binärdatei. Der Test fährt gegen den Rand,
  steigt ab, wechselt die Figur und startet den Spielbaum vor dem Ziel neu.
  Nach der Ankunft und einem zweiten Neustart bleiben die 10 QF erhalten.
- Der getrennte Speichertest lädt einen angefangenen Fussweg aus e968ae4
  und eine Sicherung vor Tor vier aus db18224 in neuen Prozessen. Er beschädigt
  ausschliesslich eine selbst erzeugte Testdatei. Beide Fälle behalten Figur 3
  und starten mit 164 QF. Nach M05 bleiben 174 QF, 5 zusätzliche Vereinsfranken
  und 10 zusätzliche Rufpunkte. Auch die Buchungen und Zwischenzeiten bleiben
  beim erneuten Öffnen gleich.

Für die Wiederholung auf Linux zwei eigene Test-APKs mit vollständigen
Commitstempeln verwenden. Die Skripte brauchen den Godot-4.8-Editor.
Die Spieldaten werden nur in temporären Verzeichnissen gelesen und getestet.

```bash
export GODOT=godot
alt=$(git rev-parse e968ae4)
neu=$(git rev-parse db18224)
python3 tools/garage-proof/continuity.py "$APK_ALT" "$alt" "$APK_NEU" "$neu"
python3 tools/wing-proof/pack.py "$APK_NEU" "$neu"
```

[Android- und Windows-Prüfung](https://github.com/mentihome/Quartier-drive/actions/runs/52503711363)
und [Grafikprüfungen](https://github.com/mentihome/Quartier-drive/actions/runs/52503711395)
für den Spielstand db18224. Der Android-Emulator prüfte die Aktualisierung
von 0.4.0 auf 0.5.0 mit Schritt 6, Figurenindex 2, 137 QF und zwei Kontakten. Die Windows-EXE erreichte ohne Bildausgabe M07 und in einer weiteren Tour M16. Zwei Editorprozesse unter Windows prüften in M01 die Rückkehr nach einem Schreibfehler und einem Neustart.

Offen sind die Fahrt auf einem ARM64-Gerät und einem PC mit eigener GPU,
die Beurteilung der Lautstärke über Kopfhörer und Telefon sowie der Vergleich
der Kontaktpunkte mit den nächsten Figuren aus #9. Das Trottinett steht
bisher nur für den Garage-Cup bereit.
