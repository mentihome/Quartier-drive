# Haus 3 und Zufahrt · Handytest A

[Direkter Vergleich in Godot](Vergleich.mp4) · #5, #10, PR #28

![Oben der Anlauf auf das Beet, unten die Hecke. Links vorher, rechts nachher.](Kollisionen.jpg)

Vorher konnte die Figur bis an die Hauswand laufen oder die Hecke durchqueren. Jetzt bleibt sie vor dem Beet und vor den Sträuchern stehen. Die Zufahrt hat eine vier Meter breite Unterbrechung zwischen den Heckenachsenenden. Der M08-Test geht durch diese Öffnung zum Hinweis. Die Mission selbst bleibt unverändert.

| Abstand des Figurenmittelpunkts zur Vorderkante | Vorher b93e0a3 | Nachher 035f91a |
| --- | ---: | ---: |
| Beet, Sprint | −0,93 m | 0,39 m |
| Beet, Touch | −0,93 m | 0,39 m |
| Hecke, Sprint | −4,92 m | 0,41 m |
| Hecke, Touch | −2,57 m | 0,41 m |

Negative Werte liegen hinter der Kante. Für die beiden Aufnahmen wurde derselbe Testtreiber verwendet. Für den Vergleich auf b93e0a3 nur game/tests/garden_access.gd aus 035f91a übernehmen. Die vier Startpositionen werden gesetzt. Ab dort laufen die Eingaben über den Spielercontroller mit vorhandener Laufanimation. Der Ton stammt aus der zweiten Aufnahme, für die Wiedergabe um 38 dB angehoben. Ausschnitt mit 15 Bildern/s, links und rechts synchron. Keine Messung der Spielgeschwindigkeit.

## Nachstellen mit Godot 4.8 unter Linux

Nach dem Projektimport vom Repository aus in einem leeren Profil ausführen. Für die Aufnahme ist eine grafische Sitzung nötig.

```bash
XDG_DATA_HOME=$(mktemp -d) godot --path game --rendering-method gl_compatibility \
  --resolution 1280x720 --write-movie /tmp/garden.avi --fixed-fps 15 \
  -s tests/garden_access.gd --quit-after 185 -- --tour-play --festival-zone
```

- Vier Anläufe im Video und 46 weitere in obstacles.gd bestanden. Der Vergleich prüft auch die Geschwindigkeit und den tatsächlichen Physikkontakt.
- Beide Werkstattzugänge mit Rückweg, Rollstuhlweg, HUD, Speichern und Neustart geprüft. Sieben synthetische M01-Positionen erlauben nach dem Laden Bewegung. Original und Sicherung bleiben bytegleich, alle sechs Konten unverändert. Beim Beet muss die Figur vor der Fassade stehen. Die Suche berücksichtigt Gebäudegrundrisse nur bei einer Überschneidung mit einem Hindernis.
- Beide Durchläufe von campaign_walk.gd bis M27 bestanden. Je 27 einmalige Auszahlungen, Turniersieg +120 QF oder Platzierung +50 QF, N03 jeweils separat +45 QF mit Neuladen.
- 26 Python-Tests, Import, Start, world_corridor, world_graphics und save_integrity bestanden. Die Prüfungen sind einzeln gelaufen. tools/check_game.sh enthält die neuen Aufrufe.

## Übergabe an #8 und #9

Gemeinsamer Stand cb60096 mit der Hausgeometrie aus #28. Bei der Übernahme die aktuelle Werkstattschwelle und die Kollisionsflächen zusammen halten. FestivalSolids und workshop_threshold bleiben die Schnittstellen. Keine Änderungen an Speicherformat, Story-IDs oder Animationssteuerung.

Linux mit Mesa llvmpipe, GL Compatibility und simuliertem Touch. Auf einem Telefon noch mit derselben signierten Testversion in einem isolierten Testprofil prüfen, ob die Figur an beiden Hindernissen entlanggleitet, durch die Zufahrt zur Werkstatt gelangt und nach einem Kaltstart frei steht. Bildrate und Eingabelatenz auf Zielhardware bleiben offen.
