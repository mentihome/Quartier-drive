# Vom Festplatz zum ersten Derby

**NEIGHBORS 0.5.0 · [PR #21](https://github.com/mentihome/Quartier-drive/pull/21) · [Spielcode 5e671ad](https://github.com/mentihome/Quartier-drive/commit/5e671ad15574b7f300407621c96b45311d2760db)**

[Derby als MP4 ansehen](derby.mp4) · [Prüfprotokoll der Kampagne](campaign.log) · [GitHub-Testlauf](https://github.com/mentihome/Quartier-drive/actions/runs/52254338385) · [Renderläufe](https://github.com/mentihome/Quartier-drive/actions/runs/52254338611)

## Drei Ansichten aus Godot 4.8

Derselbe Eingabetest trägt die Trikotkiste von der Garage an den Festbaum. Die Bilder stammen aus den beiden CI-Videos. Der geänderte Kamerawinkel und die neue Lage des Festplatzes verändern den Bildausschnitt. Die Auswahl folgt jeweils der gleichen Bildnummer.

| [Vorher · 15ec046](https://github.com/mentihome/Quartier-drive/actions/runs/52254338611/artifacts/18033391457) | [Nachher · 5e671ad](https://github.com/mentihome/Quartier-drive/actions/runs/52254338611/artifacts/18034440050) |
| --- | --- |
| ![Ankunft auf der Quartierstrasse](before-0030.jpg) | ![Schulterkamera an der Quartierstrasse](after-0030.jpg) |
| ![Früherer Weg zum Baum](before-0170.jpg) | ![Neue Querachse gegenüber dem vorletzten Haus](after-0170.jpg) |
| ![Frühere Ansicht nach der Abgabe](before-0300.jpg) | ![Blick vom Baum zur Wiese nach der Abgabe](after-0300.jpg) |

Der Zeitaufwand ist gestiegen. Beim Software-Rendering auf unterschiedlichen CI-Runnern lagen 95 % der Bildzeiten einschliesslich Auslesen und JPEG-Komprimierung bei höchstens 248 bzw. 479 ms. Der Spitzenwert des statischen Godot-Speichers stieg von rund 111 auf 222 MB. Vergleich auf identischer Hardware und Messung der tatsächlichen Bildrate auf dem Handy stehen aus.

## Zwei Korrekturen am Vorspann

Die Filmkamera zeigt den Trainingsball bei 15,85 Sekunden und die Einladung bei 23 Sekunden. Die Ansichten wurden direkt aus dem Godot-Viewport gespeichert. Der erste Vergleich reicht von f018528 bis 5e671ad. Der zweite reicht von 5e671ad bis zur Einladungskorrektur in diesem Commit. Die Buchstaben befanden sich zuvor hinter dem Papier. Beide Seiten tragen nun Text und Papier im selben lokalen Koordinatensystem.

| Vorher | Nachher |
| --- | --- |
| ![Weisser Trainingsball](ball-before.jpg) | ![Kleinerer Ball mit sichtbaren Feldern und angepassten Händen](ball-after.jpg) |
| ![Verdeckte Schrift](invitation-before.jpg) | ![Einladung am Festbaum](invitation-after.jpg) |

## M06 und M07

![Angekommener Pass mit Spielerwechsel](pass.jpg)

![Handschlag mit der Kapitänin](handshake.jpg)

![Rückkehr zur Pokalsuche](return.jpg)

Der [Aufnahmetest](../../../game/tests/derby_reel.gd) beginnt mit einem synthetischen M06-Stand beim Festbaum. Von dort laufen die Eingaben ohne Schnitt am Bühnenbereich vorbei zur Wiese. Der Test wählt den Anpfiff, passt über die rechte Seite und schiesst dreimal über die reguläre Aktion. Er wartet C04 ab, prüft die gespeicherte nächste Aufgabe und läuft zurück. Die 506 Bilder ergeben bei 15 festen Bildern pro Sekunde rund 34 Sekunden ohne Ton. Die zusätzlichen elf [Filmstandbilder](https://github.com/mentihome/Quartier-drive/actions/runs/52254338611/artifacts/18032234466) stammen aus separat aufgerufenen Zeitpunkten. Sämtliche Figuren sind fiktiv.

## Kampagnentest

Der [durchgängige Test](../../../game/tests/campaign_walk.gd) beginnt mit einem leeren Profil und verwendet die Bewegungs- und Interaktionssteuerung. Er setzt keine Mission, Belohnung, Spielzeit oder Ballposition. Nach einem Neustart in der Garage trägt die Figur die Kiste weiter. Der Weg führt über Vereinsgründung, Platzbau, drei Trainingsübungen, Kontrollpunkte und einen Derbysieg zur Pokalsuche. An der Wäscheleine werden beide Antworten ausprobiert. Nach zwei Gesprächen, dem Schuppen und dem zweiten Baum folgt C06. Ein erneuter Start bestätigt M11. Die Tore in diesem Test entstehen durch direkte Winkelschüsse. Der Pass mit Spielerwechsel ist ein eigener Test im Video.

Vom Projektstamm aus lassen sich die Tests mit Godot 4.8 reproduzieren.

```bash
python -m unittest discover -s tests -v
bash tools/check_game.sh
xvfb-run -a bash tools/record_derby.sh /tmp/neighbors-field-review
```

Der letzte Befehl benötigt ffmpeg, eine öffentliche Arbeitskopie und einen freien Zielordner.

## Grenzen

- Der komplette Test beschreibt einen Lösungsweg. Weitere Entscheidungen, Nachtmissionen und M11–M27 sind nur teilweise geprüft. Der bestehende Sommer-Test simuliert Teile davon.
- Der Torwart lässt sich mit einem wiederholten Winkelschuss schlagen. Zweikämpfe, Abstände und Ballannahme brauchen weitere Arbeit. Beim Handschlag verdecken Köpfe einen Teil der Anzeigetafel. Haare, Gesichtsausdruck, Durchdringungen und weit entfernte Gebäude fallen weiterhin auf.
- Die ARM64-APK wurde mit dem Debugschlüssel signiert und auf Paket, Inhalt und Ausrichtung geprüft. Lokale Builds und CI-Builds können verschiedene Signaturen haben. Eine vorhandene Installation mit anderem Zertifikat lässt sich damit nicht aktualisieren. Bei einer Deinstallation können Spielstände verloren gehen.
- Linux x86-64 startete lokal 120 Frames ohne Grafik. Windows x86-64 wurde exportiert. Android-Gerät, Windows-Laufzeit, PC-GPU, Speicherverbrauch unter Last und Upgrade einer echten 0.4.0-Installation stehen aus.
- Die privaten Vorlagen waren für einen direkten Bildvergleich nicht verfügbar. Visuelle Abnahme, Zusammenführung und Veröffentlichung bleiben offen.
