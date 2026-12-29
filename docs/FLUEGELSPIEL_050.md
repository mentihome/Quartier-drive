# Dribbling im Heimderby

[Spielcode bc8db1c](https://github.com/mentihome/Quartier-drive/commit/bc8db1ca36feb4dcbec4b40ba476078eaf4251ee) · [Vergleich](review/fluegel-050/Dribbling-bc8db1c.mp4) · [M06 bis M07](review/fluegel-050/Heimderby-bc8db1c.mp4) · [Voriger Test mit Grümpelturnier und Bühne](LAUBHILFE_050.md)

## Selbst spielen

Im Heimderby zuerst mit W zum Ball laufen. Sobald der Ball am Fuss ist, nach rechts ziehen. Bleibt der Verteidiger in der Mitte, kann man am Flügel weiterlaufen. Q spielt den Pass. Der gelbe Ring springt bei erfolgreicher Annahme zum Empfänger. Mit der Laufrichtung in die Ecke zielen und E nach kurzem Halten loslassen. Auf dem Touchscreen übernehmen der linke Daumen, «Pass» und «Schuss» diese Eingaben. Bei einem Richtungswechsel um 180 Grad ohne Abbremsen rollt der Ball weiter. Wer sich Zeit zum Stoppen nimmt, riskiert einen Ballverlust an den heranlaufenden Gegner.

## Derselbe Lauf in zwei Spielständen

![Rechter Flügel im Heimderby](review/fluegel-050/Dribbling-bc8db1c.jpg)

Der [Eingabetest](../tools/wing-proof/cut.gd) beginnt in einem leeren Testprofil bei M06. Nach dem Dialog läuft die ausgewählte Figur in beiden Ständen mit denselben Steuereingaben nach vorne, nach rechts, schräg Richtung Tor und dann nach einer kurzen Pause zurück. Der Test setzt weder Ball noch Gegner, Torstand oder Matchuhr. Beide Aufzeichnungen verwenden Godot 4.8 unter Linux/X11 mit 1280 × 720 Pixeln, GL Compatibility und 60 Physikschritten pro Sekunde. Das Spielverzeichnis von 2c7f84c blieb im Nachweis-Commit ec38a22 unverändert. Der Vergleich zeigt die mittleren Ausschnitte der beiden Godot-Aufnahmen mit 30 Bildern pro Spielsekunde, zuerst in Spielzeit und dann mit halbem Tempo. Die Bildmitte folgt im Spiel dem Ball und der aktiven Figur.

| Messpunkt, Schritte ab null | Alter Ballabstand | Neuer Ballabstand |
|---|---:|---:|
| 105 · Ende des Laufs nach rechts | 1,63 m | 0,61 m |
| 140 · Diagonale zum Tor | 3,35 m | 0,61 m |
| 160 · Stillstand | 5,76 m | 0,60 m |
| 200 · Konter nach Ballverlust | 8,51 m | 2,82 m |

Abstand in der Spielfeldebene zwischen Körpermittelpunkt und Ballmitte, gerundet auf Zentimeter. Die Werte gehören zu den gefilmten Läufen. Die CPU wählt den Schusswinkel mit der Systemzeit. Nach einem Zweikampf können Wiederholungen daher abweichen. Eine ergänzende Messung ergab rechts einen minimalen Abstand von 1,66 m zwischen der Spielerfigur und den beiden Mitspielern. In der Kameraprojektion können sie sich kurz verdecken. Für andere Wege ist die Kollisionsfreiheit damit nicht nachgewiesen.

## Was sich geändert hat

- Die 3-gegen-3-Ballführung berechnet beim ersten Kontakt, bei einer engen Kurve und im weiteren Lauf ungefähr alle 0,16 Sekunden einen Impuls. Dazwischen rollt der Ball mit Reibung. Normales Tempo und Sprint haben einen Vorlauf von etwa 0,60 und 0,72 m. Eine harte gegnerische Klärung kann durch blosses Vorbeilaufen nicht mehr unmittelbar übernommen werden.
- Bei einem Pass aus dem Sprint verkürzt die Figur den letzten Kontakt. Zuvor lief der Ball ebenso schnell weiter wie der Passgeber und die Aktion brach nach 0,26 Sekunden ab. Beim Empfänger führt die Ballannahme ein Zuspiel von hinten in einem Bogen zum vorderen Fuss. Das ist eine geführte Annahme, eine physikalische Kollision mit dem animierten Schuh steht aus.
- Stillstand, eine vollständige Kehrtwende, Schuss, Pass, Figurenwechsel und Ballgewinn durch den Gegner beenden das Dribbling. Der Dribbelparcours und das Einzelduell behalten ihre Steuerung.
- Der Linux-Export von 9c2c13e scheiterte in der 90-Sekunden-Proberunde. Während der 55 Physikschritte vor dem ersten Lauf hatte der Gegner schon 2,25 m zurückgelegt und konnte vor dem Pass schiessen. Seit bc8db1c wartet die KI auch beim ersten Anstoss im Heimderby bis zum ersten Schritt oder höchstens 2,5 Sekunden. Der gleiche Schutz gilt nach Toren und im Turnier.

## Spieltests

**Derby im Film.** Die zusammenhängende Aufnahme beginnt am vorbereiteten Heimderby. Der [Ablauf](../game/tests/wing_derby.gd) wartet 55 Physikschritte vor dem Anstoss, 38 vor dem zweiten und 68 vor dem dritten Angriff. Auf dem rechten Flügel geht der erste Pass von Figur 0 zu Figur 2. Beim zweiten Tor folgt ein direkter Schuss nach links. Im letzten Angriff passt Figur 2 aus dem Sprint zurück an Figur 0. Nach dem 3:0 läuft C04 bis zum Ende. In M07 bewegt sich die ursprüngliche Figur mit aktiver Spielkamera mehr als 1,2 m. Der gespeicherte Schritt 21 ist unmittelbar vor und nach dem Film identisch. Der Test beginnt am M06-Kontrollpunkt, die Kampagnentests beginnen am Anfang.

| Prüfung auf bc8db1c | Ergebnis |
|---|---|
| Import, Start, Python | Godot 4.8.stable.official.6b1d9928d und 29 Python-Tests erfolgreich |
| [Ballführung](../game/tests/close_control.gd) | Sieben Wege bei je 15, 30 und 60 simulierten Bildern pro Sekunde, 60 Physikschritte pro Sekunde. Richtungswechsel nach rechts und links, Ballverlust unter Druck, Pass, Schuss, Wechsel, Sprint und Kehrtwende. Beim geprüften Zuspiel blieb der Ball in allen neun Messungen mehr als 44 cm von der Körpermitte entfernt. Der Spielstand blieb nach jedem Verlassen des Testspiels identisch. |
| [Schussrichtungen](../tools/check_shot_aim.gd) | Parade, Tor und Fehlschuss ergaben bei allen drei simulierten Bildraten dieselben protokollierten Geschwindigkeiten und Ergebnisse. |
| [Turnier](../game/tests/cup_60.gd) | Vier Spiele bei 60 Physikschritten pro Sekunde, neun Angriffe, eine Niederlage gegen die KI und vier Neustarts. |
| Kampagne | M01–M27 zweimal mit je 27 einmaligen Zahlungen. Sieg 120 QF und Platzierung 50 QF für den Club. In beiden Läufen anschliessend N03 mit Tagebuch, Garage, Meldung, Neuladen und 45 QF. Sechs Rollen im Derby bestanden. |
| Linux-Paket | Nativer Start ohne Bildausgabe, Weg über Garage, Brief und Derby bis M07. Danach in einem frischen Profil 5 400 Schritte mit drei Pässen, drei Toren, Bühnenprobe, C08 und M16. Die vorbereiteten Testdateien blieben unverändert. |
| Windows- und Linux-Paket | Jeweils beide neuen Fussballtests direkt aus den eingebetteten Spieldaten mit dem Linux-Editor ausgeführt. Die [Prüfung](../tools/wing-proof/pack.py) kontrolliert vor der ersten Eingabe die Kennung. Das belegt das Verhalten des Paketinhalts unter Linux. Eine native Windows-Sichtprüfung steht aus. |
| Android ARM64 | Beide Fussballtests mit dem Inhalt aus `assets/` im Linux-Editor bestanden. Der Test liest das APK und lädt die unveränderten Ressourcen aus einer temporären Datei. Android-spezifische Eingaben, Treiber und Installation sind dabei nicht aktiv. APK mit Versionscode 5, Version 0.5.0 und App-ID `ch.mentihome.quartierdrive`. Integrität und Signaturen v2 und v3 bestätigt. Derselbe Testschlüssel wie bei 2c7f84c. Nur ein getrenntes Testgerät ohne private Installation verwenden. Bestehende App und Speicherstände erhalten. |

In einem weiteren Durchlauf mit dem eingebetteten Linux-Paket wurden die Physikschritte beim Neustart von 60 auf 30 und wieder zurück auf 60 gewechselt. Die [Laubhilfe](LAUBHILFE_050.md) übernahm alle gespeicherten Gruppen. Bei einem beschädigten vierten Testslot lud das Spiel die Sicherung und archivierte die fehlerhafte Datei unverändert. Slot 1 blieb bytegleich.

Die [erste GitHub-Prüfung](https://github.com/mentihome/Quartier-drive/actions/runs/52437621837) brach beim künstlichen Remis ab. Der alte Test setzte die Uhr auf 0,01 s, während sie beim Anstoss noch stillstand. Der angepasste [Remis-Test](../game/tests/field_story.gd) prüft zuerst das Warten, dann den automatischen Start ohne Eingabe und schliesslich die unveränderten Buchungen, C04 bis C06 und die Rückkehr ins Quartier. Er wurde lokal erfolgreich ausgeführt. Der Folgecommit ändert nur Testdateien, Nachweise und Dokumentation. Die Exportfilter schliessen `tests/*` aus.

## Nachspielen

Die Tests verwenden jeweils ein neues lokales Profil. Im Projektverzeichnis mit Godot 4.8 im Suchpfad ausführen.

```bash
python3 -m unittest discover -s tests
bash tools/check_game.sh
bash tools/check_shot_aim.sh
for fps in 15 30 60; do
  XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps "$fps" -s tests/close_control.gd --quit-after 1600
done
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 -s tests/wing_derby.gd --quit-after 960
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game -- --tour
python3 tools/leaf-proof/pack.py ./NEIGHBORS-0.5.0-bc8db1c.x86_64 bc8db1ca36feb4dcbec4b40ba476078eaf4251ee --rates 60 30 --recover
python3 tools/wing-proof/pack.py ./NEIGHBORS-0.5.0-bc8db1c.apk bc8db1ca36feb4dcbec4b40ba476078eaf4251ee
python3 tools/wing-proof/pack.py ./NEIGHBORS-0.5.0-bc8db1c.exe bc8db1ca36feb4dcbec4b40ba476078eaf4251ee
python3 tools/wing-proof/pack.py ./NEIGHBORS-0.5.0-bc8db1c.x86_64 bc8db1ca36feb4dcbec4b40ba476078eaf4251ee
```

Um den Richtungswechsel zu vergleichen, den [Treiber](../tools/wing-proof/cut.gd) ausserhalb des Projekts ablegen und seinen absoluten Pfad als `DRIVER` setzen. Auf einem Rechner mit Bildausgabe je Spielstand genau einmal mit eigenem `OUT` als absolutem Pfad zu einer neuen AVI-Datei aufrufen.

```bash
SIDE=1 XDG_DATA_HOME=$(mktemp -d) godot --path game --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 30 --write-movie "$OUT" -s "$DRIVER"
```

## Gemessene Bildrate

Zwei aufeinanderfolgende Messfenster je Profil auf der Strecke an der Bühne. Der eingebaute Messdialog misst die Zeit zwischen gerenderten Bildern. Godot 4.8 lief unter Linux/X11 mit 768 × 432 Pixeln und Mesa llvmpipe. Keine Aufzeichnung, feste Bildrate oder VSync. Die Figur bewegte sich mit den normalen Laufeingaben. Bei der zweiten Messung mit niedrigen Einstellungen lief kurzzeitig zusätzlich der Remis-Test.

| Grafik | Bilder | Sekunden | FPS | p95 Bildzeit |
|---|---:|---:|---:|---:|
| GL Compatibility niedrig | 92 | 20,1 | 4,6 | 297,6 ms |
| GL Compatibility niedrig | 91 | 20,1 | 4,5 | 341,8 ms |
| Forward+ hoch | 19 | 20,7 | 0,9 | 1 259,9 ms |
| Forward+ hoch | 19 | 21,3 | 0,9 | 1 629,6 ms |

Die CPU berechnete auch die Grafik. Der Lauf bei niedrigen Einstellungen legte insgesamt 51,08 m zurück, der Lauf bei hohen Einstellungen 10,59 m. Unterschiedliche Strecken und die zusätzliche Last begrenzen die Vergleichbarkeit. Diese Messungen lassen keine Hochrechnung auf ein Smartphone oder eine PC-Grafikkarte zu.

## Einordnung

Spielstand `bc8db1ca36feb4dcbec4b40ba476078eaf4251ee`, Spielverzeichnis `a164a022d5f08363adc50918c4bea2d5f7a5f0ed`, Basis `c507e7498d883fa9c84985547e60067b4f535dcd`. Die Änderung nach dem Export unter `game/tests/` betrifft nur den Remis-Test. Der Laufzeitcode blieb identisch. Die Aufnahmen sind automatisierte echte Spielszenen mit öffentlichen Testfiguren und ohne Ton. Der durchgehende Film hat 15 Bilder pro Spielsekunde bei 60 Physikschritten. Das Aufnahmetempo ist keine Leistungsmessung. Die bisherigen [Messwerte auf einem Software-Renderer](LAUBHILFE_050.md) gelten für den dort bezeichneten Stand. 60 FPS am PC, 30 FPS auf Android, menschliche Testpartien, realer Gerätewechsel, visuelle Abnahme und freigegebene neue Figuren und Fahrzeugmodelle bleiben offen. Kein Merge oder Release.
