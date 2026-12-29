# Rasenhilfe nach dem Markttag

[Spielstand 35548e8](https://github.com/mentihome/Quartier-drive/commit/35548e8b3ebd51206c7ce9b567eef686f023a624) mit [korrigierter Bedienhilfe fe652a0](https://github.com/mentihome/Quartier-drive/commit/fe652a0dbffe44f06a0d4d3796f5688a0beaaaf2) in #21 · Godot 4.8 stable

## Rasenhilfe in der laufenden Geschichte

[Spielvideo mit Originalton](review/garden-050/Rasenhilfe-fe652a0.mp4) · 36,87 Sekunden · [Griff und Spindel](review/garden-050/Maehen-fe652a0.jpg) · [Garten nach der Hilfe](review/garden-050/Nachher-fe652a0.jpg)

| Hinweis und Taste überlappen in 35548e8 | Getrennt in fe652a0 |
| --- | --- |
| ![Bedienhilfe vor der Korrektur](review/garden-050/Steuerung-35548e8.jpg) | ![Bedienhilfe nach der Korrektur](review/garden-050/Steuerung-fe652a0.jpg) |

Beide Aufnahmen zeigen dieselbe Stelle beim Greifen. In der ersten Fassung lag die Taste im Hinweistext. Godot platziert sie jetzt mit 18 logischen Pixeln Abstand darunter. Die Bedienflächen für Apfelkorb, Mäher, Hinweis und Auftragsbuch wurden während der Aktionen auf Überschneidungen geprüft. Die drei Fenstergrössen für den vollständigen Schnitt waren 1280 × 720, 1024 × 768 und 1560 × 720. Die Messungen erfassen die Spieloberfläche innerhalb des jeweiligen Bildausschnitts.

Der Film enthält die ersten 553 aufeinanderfolgenden Bilder der Godot-Aufzeichnung in GL Compatibility. Die 24 leeren Bilder beim Beenden sind weggelassen. Originalton mit 21 dB mehr Pegel, keine Musik. Für GitHub wurde die Auflösung von 1280 × 720 auf 896 × 504 verkleinert. Die vorgegebenen 15 Bilder je Sekunde betreffen die Abspielgeschwindigkeit. Das Rendern auf dem CPU-Rechner dauerte 6 Minuten und 26 Sekunden.

## So geht die erste Runde

1. In M01 die zweite Erwachsenenfigur wählen. Tagsüber beim ersten Nachbarn am Festplatz mit **G** grüssen. Über **E → Kann ich dir helfen? → Freiwillig mähen** die Arbeit für Garten 01a übernehmen. «Beim Fest helfen» führt weiter zum bisherigen Auftrag. Wer lieber erst den Brief liest, kann bei einem Storygespräch über «Witeri Frage» ins persönliche Gespräch gelangen.
2. Bei der eigenen Haushälfte 02a einen Korb mit sechs Äpfeln füllen und vorne am Parkplatz drei Gäste bedienen. Die [Verkaufsrunde](review/market-050/README.md) zeigt die Steuerung mit der ersten Figur. Der Gartenauftrag bleibt offen, während der Korb verkauft wird. Beide Tätigkeiten lassen sich auch einzeln spielen.
3. Dem grünen Quadrat zur anderen Haushälfte 01a folgen. Beim Apfelbaum durch den Durchgang neben dem Blumenbeet gehen. Hinter den Griff des Handmähers treten. Mit **R** oder der Taste am unteren Bildrand greifen. Die Kamera schwenkt tiefer zum Arbeitsbereich. Die Handflächen bewegen sich zum Bügel.
4. Mit WASD oder dem linken Touchbereich vorwärts schieben. Die Spindel läuft mit der Bewegung. Den Mäher rückwärts zurückziehen, mit **R** loslassen, einen kleinen Schritt zur Seite machen und für die nächste Bahn wieder greifen. Seitliches Lenken funktioniert auch beim Schieben. Beim Loslassen bleibt die bisher gemähte Fläche erhalten. Über das Inventar ist der prozentuale Fortschritt abrufbar.
5. Erst wenn kein hohes Gras mehr übrig ist, bedankt sich der Nachbar. Ein zweites Mähen ist nach zwei weiteren Spieltagen und einem neuen Gespräch möglich. Die zweite Figur ist im Test von 100 auf 112 QF und von null auf zwei Sympathiepunkte gekommen. Der erste Punkt stammt vom Gruss, der zweite von der fertigen Rasenhilfe. Das Clubkonto blieb bei 250 QF.

## Verhalten bei Unterbrechungen

| Zeitpunkt | Erwarteter gespeicherter Stand |
| --- | --- |
| Die erste Zusage kann nicht gespeichert werden | Gespräch bleibt offen, noch kein Gartenauftrag |
| Nach drei Bestellungen und vor dem Mähen | Korb am Markt leer, 112 QF, drei persönliche Buchungen |
| Menü und Figur wechseln nach der ersten Bahn | 28 von 112 Feldern, nur die helfende Rolle darf weitermachen |
| Kaltstart | Mäher parkt am Ausgangspunkt, Arbeitsfläche und Guthaben bleiben erhalten |
| Schreiben der letzten beiden Felder scheitert | 110 Felder, weiterhin ein Sympathiepunkt, Griff wird gelöst |
| Nochmals über die letzte Stelle fahren | 112 Felder, zwei Sympathiepunkte, keine weitere Zahlung |
| Erneuter Kaltstart | Fortschritt, Beziehung und Kasse unverändert |

## Daten und Modell

Der aktuelle Spielstand kann ohne `summer.care` geladen werden. Ein vorhandener Eintrag enthält `id` (aktuell `cut/01a`), `role`, `accepted`, `finished` und `cuts`. Die Tagesnummer 0 bei `finished` bezeichnet einen offenen Auftrag. Das 112-stellige Schnittmuster ist zeilenweise in acht Spalten zu lesen. Die Zellen liegen 21 cm auseinander. Leere, zu lange oder widersprüchliche Schnittmuster, unbekannte IDs und unpassende Rollen werden verworfen. Der letzte Schnitt und die Beziehung werden zusammen über den bestehenden Speicherplatz geschrieben. Die Kasse und das alte M03-Training behalten ihre eigenen Regeln.

[Blender-Quelle](../tools/hand_mower.py) und [Modell](../game/world/market/HandMower.glb) enthalten die Knoten `Frame`, `Wheels` und `Reel`. Der Ursprung liegt auf dem Boden unter der Radachse. Die beiden Handziele in Godot sind (−0,245 / 0,99 / 0,92) und (+0,245 / 0,99 / 0,92) in Metern. Für Ersatzmodelle von #9 oder #10 zuerst Griffweite, Radachsen, Bewegungsrichtung und Kontakt mit dem Boden prüfen. Die Flächenprüfung arbeitet mit der tatsächlichen Bewegung nach der Spielerkollision. Das ortsgebundene Rattern wird im Spiel erzeugt. Keine Aufnahmen oder Musikdateien erforderlich.

## Reproduktion

`tools/check_game.sh` startet den Eingabetest [lawn_help.gd](../game/tests/lawn_help.gd) in drei getrennten Prozessen. Für die ununterbrochene Aufnahme aus demselben Szenenbaum gibt es eine zweite Variante. Nur mit den öffentlichen fiktiven Figuren und ohne lokale Privatdateien verwenden.

```bash
export XDG_DATA_HOME=$(mktemp -d)
mkdir -p "$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS"
touch "$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS/care-test"
godot --headless --editor --path game --import --quit
godot --headless --path game -s tests/lawn_help.gd --fixed-fps 15 -- --prepare
godot --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility \
  --disable-vsync --path game -s tests/lawn_help.gd --fixed-fps 15 \
  --write-movie "$XDG_DATA_HOME/garden.avi" -- --film
godot --headless --path game -s tests/lawn_help.gd --fixed-fps 15 -- --check
```

## Grenzen

Die erste Fläche ist rund 1,68 × 2,94 m gross. Fünf Erwachsene dürfen die Hilfe übernehmen. Garten 01a hat aktuell einen Auftrag gleichzeitig. Weitere Gärten, individuelles Gartenkönnen, Laub und Wäsche stehen aus. Die Messung des Handflächenpunkts bestätigt weder Fingerbeugung noch natürliche Schritte beim Rückwärtsgehen. Die Kameraführung im Video und die Touch-Eingaben sind automatisiert. Geräte-Touch und Bildraten auf echter PC- und Android-Hardware sind offen.
