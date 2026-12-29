# Der letzte Schritt vor dem Schuss

[Vergleichsfilm mit zwei Spielsituationen](review/schuss-050/proof.mp4) · [Dribbling als Einzelbild](review/schuss-050/shot-close.jpg) · [Schrittwechsel aus #9](characters/review/stride-phase.md)

![Links fliegt der Ball bereits weg. Rechts erreicht die Figur ihn mit dem letzten Schritt.](review/schuss-050/shot-early.jpg)

## Im Spiel

Im Heimderby M06 und im Turnier legt das Loslassen von E oder der Schusstaste die Richtung und die Stärke fest. Wer früh auslöst, macht einen längeren Schritt. Ein schneller Rückpraller lässt sich am Fuss stoppen, solange die Figur ihn erreicht. Ein Ball hinter der Figur bleibt frei. Bei Ballverlust, Tab oder Fokusverlust verfällt der Auftrag. Nach einem Zweikampf ist ein neuer Tastendruck nötig.

## Zwei Aufnahmen aus derselben Hauptszene

Links läuft `5b448d97d360a237d013ac1e15f7145c6391c1a3` mit den Schrittwechseln aus [#30](https://github.com/mentihome/Quartier-drive/pull/30). Rechts läuft `1f15d0a6be42f753423aee932bcc06aa070fcf12`. Die Eingabe und die feste Seitenkamera im Test stimmen überein. Die Spielkamera bleibt unverändert. Die Figuren stammen aus dem öffentlichen Spiel. Der stumme Film zeigt pro Seite und Situation 46 Godot-Bilder in zehnfacher Zeitlupe. Die Aufnahme entstand unter Linux mit Godot 4.8, GL Compatibility, 960 × 540 und 60 Physikschritten pro Spielsekunde.

| Abstand zwischen Figur und Ballmitte beim Loslassen | Vorher | Mit Anlauf | Geschwindigkeit beim Abschuss |
|---|---:|---:|---:|
| 1,55 m aus dem Lauf | sofort | 19 Schritte der Physik · 0,317 s | 12,5 m/s |
| 0,71 m beim Dribbeln | sofort | 6 Schritte der Physik · 0,100 s | 12,5 m/s |

## Prüfen

In einem sauberen öffentlichen Checkout mit Bildschirm und Godot 4.8 als `GODOT` ausführen. Das [Skript](../tools/wing-proof/shot_reel.gd) für den alten Stand ausserhalb des Projektordners behalten. Für einen Lauf beim Dribbeln `--early` durch `--close` ersetzen. Für die beiden alten Läufe hinter dem Trenner zusätzlich `--before` übergeben. Je Lauf leere Ordner verwenden.

```bash
export NEIGHBORS_FRAMES="$(mktemp -d)"
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --path game -s "$PWD/tools/wing-proof/shot_reel.gd" --resolution 960x540 --rendering-method gl_compatibility --display-driver x11 --audio-driver Dummy --fixed-fps 60 --disable-vsync --quit-after 275 -- --early
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 60 -s tests/shot_feet.gd --quit-after 2600
bash tools/check_shot_aim.sh
```

- [Eingabe](../game/tests/shot_step.gd) mit 15, 30 und 60 simulierten Bildern pro Sekunde geprüft. Richtungswechsel, Zweikampf, Rollenwechsel, Rückpraller und Abbruch bestanden.
- [Kontakt](../game/tests/shot_feet.gd) bei sechs Rollen mit ruhendem Ball, Dribbling und schnellem Rückpraller geprüft. Die grösste absolute Abweichung zur Balloberfläche betrug beim Abschuss im separaten Lauf 12,6 mm. Gemessen wurde der nächste Schuhvertex zur Ballmitte abzüglich 22 cm Radius. Die Grenze im Test beträgt 30 mm. Vor und nach dem Abschuss sind Überschneidungen weiterhin möglich.
- Auf dem Linux-Prüfrechner bestanden die Spielpakete aus EXE, APK und Linux-Export je vier Fussballtests sowie je 46 Anläufe auf Hindernisse. Der native Linux-Export spielte die Teststrecken bis M07 und M16. Die Kampagnenprüfung durchlief M01 bis M27 mit jeweils einer Auszahlung.

## Offene Abnahme

Standbein, Hüfte und Ausschwingen im bewegten Bild prüfen. Die Kontaktmessung gilt für die sechs getesteten Figuren am Abschusspunkt. Die Zielbildraten, das private Android-Upgrade, der Vergleich mit den privaten Referenzen und die endgültigen Modelle bleiben offen. Die Änderung betrifft weder die Spielstandstruktur noch die Paketkennung.
