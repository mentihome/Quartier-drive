# Passziel, Schussabbruch und Spielerwechsel

[Spielcode e30799a](https://github.com/mentihome/Quartier-drive/commit/e30799ac3c509800532d5010440868200ef2561f) · [Pässe im Video](review/passziel-050/Passziel-e30799a.mp4) · [Schussabbruch im Video](review/passziel-050/Schussabbruch-e30799a.mp4) · [Ballkontur und ganzes Heimderby im vorigen Stand](BALLSICHT_050.md)

## Im Spiel

Im Heimderby zu Beginn mit W auf den Ball zulaufen, dann mit D auf den rechten Flügel ziehen. Ein türkisfarbener Pfeil über dem Mitspieler zeigt, an wen Q oder die Taste «Pass» den Ball spielen wird. Den Weg nach links einschlagen, um den anderen Mitspieler anzuspielen. Steht ein Gegner höchstens 1,25 Meter von der direkten Passlinie entfernt, erscheint ein gelbes Ausrufezeichen über dem Pfeil. Der Abstand gilt für den aktuellen Moment. Auch ein zunächst freier Pass kann abgefangen werden.

![Der weiter entfernte Mitspieler ist das aktuelle Passziel](review/passziel-050/Passziel-e30799a.jpg)

Die beiden kleinen «FC»-Beschriftungen entfallen. Das Spiel nutzt dieselbe Richtungswahl für die Anzeige und den Pass. Sobald die Figur zum Pass ansetzt, bleibt das Ziel bis zur Annahme oder zum Ballverlust fest. Während des Aufladens eines Schusses hat die Zielhilfe für den Schuss Vorrang.

Die Schusstaste gedrückt halten und auf der Taste loslassen, um zu schiessen. Zum Abbrechen den Finger oder die Maus neben der Taste loslassen. Der andere Daumen kann die Bewegung weiterhin steuern. Tab wechselt auch nach einer Berührung der Schusstaste die Figur. Der Wechsel hat während der Mannschaftspartie Vorrang vor der Tastaturnavigation durch die Schaltflächen.

## Was im Vergleich zu 1127c9d auffiel

Der ältere Test für das Loslassen ausserhalb der Taste begann am Anstoss. Dort stand die Figur zu weit vom Ball entfernt, um einen unbeabsichtigten Schuss zu erkennen. Der neue Test läuft zuerst in Schussweite. Er prüft die Schussauslösung selbst, die Ballgeschwindigkeit, den nächsten Wechsel und das Ende der Partie.

Beide Videovergleiche verwenden Godot 4.8 mit dem öffentlichen Kader und demselben M06-Testpunkt. Die linke und rechte Aufnahme jeder Szene verwenden jeweils dasselbe Eingabeskript. Nach dem Dialog bewegen ausschliesslich Eingaben und die laufende Simulation die Spieler und den Ball. Die Filme zeigen Ausschnitte der 1280 × 720 grossen Aufnahmen mit Vergleichstext, Standbildern und markierten Zeitlupen. Die Aufnahmerate von 30 Bildern pro Spielsekunde ist kein Leistungstest.

- Im [Flügeltest](../tools/wing-proof/choice.gd) kommt das erste Zuspiel bei Rolle 2 an. Im zweiten Versuch kehrt die Laufrichtung kurz vor dem Pass um. Der weiter entfernte Mitspieler ist das neue Ziel. Der Gegner fängt den Ball ab. Beide Ergebnisse sind in beiden Versionen gleich.
- Im [Abbruchtest](../tools/wing-proof/cancel.gd) beginnt der zweite Finger in der Mitte der Schusstaste. Der Test sendet nach 21 Physikschritten direkt das Loslassen 120 Bildpunkte tiefer, ohne ein zusätzliches Bewegungsereignis. Beim Messpunkt sieben Schritte später betrug die Ballgeschwindigkeit vorher rund 13,95 m/s. Tab liess die Steuerung bei Rolle 0. Mit der Korrektur stand der Ball beim selben Messpunkt still. Tab übergab die Steuerung an Rolle 2.
- Der [Regressionstest](../game/tests/pass_preview.gd) prüft beide Seiten, die Passwahl mit Taste und Touch, zwei abgefangene Querpässe, eine zweite Berührung beim Aufladen, Mausfreigaben innerhalb und ausserhalb der Schaltfläche, Tab und das unveränderte Profil beim Abbruch. Die Läufe mit 15, 30 und 60 simulierten Bildern pro Sekunde behalten jeweils 60 Physikschritte pro Sekunde.

## Geprüfte Versionen

Die Spielversion trägt die Kennung `e30799ac3c509800532d5010440868200ef2561f`, das Verzeichnis `game/` die Kennung `2120b2550b82573abbc020c1a35ef92a2ce8b34b`. Die Integrationsbasis ist `c507e7498d883fa9c84985547e60067b4f535dcd`. Geprüft wurde mit Godot 4.8 stable `6b1d9928d`. Die [Quellen der Geodaten](GEODATEN.md) gelten auch für die Bildausschnitte.

| Testumgebung | Ergebnis für e30799a |
|---|---|
| Gemeinsames Projekt | 29 Python-Tests, Import, Start, drei Durchläufe der neuen Eingabefälle, M06 über C04 bis M07, Training, Turnier mit vier Neustarts und Wiederaufnahme nach Abbruch bestanden. |
| Linux x64 | Das exportierte Spiel bestand beide Routen bis M07 und M16 inklusive C08. Die vorbereiteten Testdateien blieben unverändert. Die Laubhilfe bestand mit Wechsel der Physikfrequenz und Wiederherstellung eines fehlerhaften Testslots. |
| Windows x64, Android ARM64 und Linux x64 | Der Linux-Editor prüfte je Paket erfolgreich das Dribbling, drei Tore im Heimderby und die neuen Pass- und Eingabefälle. Die APK trägt die App-ID `ch.mentihome.quartierdrive`, Version 0.5.0 und Versionscode 5. Debug-Zertifikat wie bei 4da3110, Signaturen v2 und v3 geprüft. |

Der [vorherige Stand 1127c9d](https://github.com/mentihome/Quartier-drive/actions/runs/52443687304) bestand separat die Windows-Startprüfung ohne Grafik und den Android-Emulatortest mit Update von Versionscode 4 auf 5. Die Spielstanddatei blieb beim Update bytegleich. Bei zwei Kaltstarts waren Schritt 6, Figur 2, 137 QF und die Kontakte 0 und 1 vorhanden. Auch die Sicherungen wurden verglichen. In der lokalen Testreihe dieses vorigen Stands bestanden 116 Godot-Aufrufe einschliesslich beider Turnierausgänge mit und ohne Marktbesuch, M01–M27 und N03.

## Prüfung wiederholen

Im Projektverzeichnis mit Godot 4.8 und einem frischen öffentlichen Checkout ausführen. Für die Paketprüfung `BINARY` auf den passenden Export setzen.

```bash
set -euo pipefail
python3 -m unittest discover -s tests
bash tools/check_game.sh
for rate in 15 30 60; do
  profile=$(mktemp -d)
  XDG_DATA_HOME="$profile" godot --headless --path game --fixed-fps "$rate" \
    -s tests/pass_preview.gd --quit-after 1050 2>&1 | tee "$profile/run.log"
  grep -F 'PASS PREVIEW PASS' "$profile/run.log"
  if grep -E 'ERROR:|Assertion failed|leaked at exit' "$profile/run.log"; then exit 1; fi
done
python3 tools/wing-proof/pack.py "$BINARY" e30799ac3c509800532d5010440868200ef2561f
```

Die beiden kurzen Vergleichsabläufe lassen sich als externe Testskripte auf beide Spielstände anwenden. Für jedes Skript in einer grafischen Sitzung unter Linux ein leeres Verzeichnis verwenden.

```bash
for scene in choice cancel; do
  profile=$(mktemp -d)
  XDG_DATA_HOME="$profile" godot --path game --audio-driver Dummy \
    --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30 \
    --write-movie "$profile/$scene.avi" -s "$PWD/tools/wing-proof/$scene.gd" --quit-after 960
  echo "$profile/$scene.avi"
done
```

## Testgrenzen

Die Tests simulieren Finger, Maus und Tastatur. Für echtes Multitouch, das Loslassen am Bildschirmrand, die Lesbarkeit bei schmalem Sichtfeld und die Bildrate auf PC und Android ist ein Gerätetest nötig. Ein APK-Update im Emulator deckt kein privat signiertes Gerät ab. Die öffentliche Testbesetzung ersetzt keine Freigabe der Modelle aus #9 und #10.
