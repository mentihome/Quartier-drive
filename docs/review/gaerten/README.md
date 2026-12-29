# Gärten am Hang · #10

[Durchgehender Spielweg mit Ton (MP4)](rundgang.mp4) · [Renderzähler](kosten.csv) · [Routensteuerung](../../../tools/garden_walk.gd)

**Selbst erkunden.** Vom Parkplatz die erste Querverbindung bergauf nehmen. Hinter der Häuserreihe dem Grasstreifen entlang der Stützmauer folgen. Beim Lichtbogen am Holzlager liegt der Backofen. Nach dem nächsten Nutzgarten Richtung Haus abbiegen. Die Düsen lassen sich rechts der Leiter einschalten. Zurück auf dem Hangweg geht es am letzten Zaun entlang zur Giesskanne und zu den zwei Hasen. Durch die offene Gartenseite erreicht man wieder die Quartierstrasse. Am Festbaum stehen die Schaukeln neben den Tischen. Auf die eingeblendete Aktion tippen oder E drücken.

## Vergleich im laufenden Spiel

Jeweils oben 495a7c6, unten die Gartenrunde. Identische Kameratransformationen aus dem Godot-Protokoll, M15 um 19 Uhr, Wettermodus 1. Die Vergleichskameras sind fest eingestellt. Der Film verwendet die normale Spielfigur und ihre eigene Verfolgerkamera.

| Ort | Profil 2 | Profil 0 |
| --- | --- | --- |
| Ofen und Holzlager | [Vergleich](ofen2.webp) | |
| Badefass und Holzterrasse | [Vergleich](bad2.webp) | [Vergleich](bad0.webp) |
| Gehege und Garten | [Vergleich](hasen2.webp) | [Vergleich](hasen0.webp) |
| Schaukeln beim Festbaum | [Vergleich](schaukel2.webp) | |
| Überblick am Hang | [Vergleich](garten2.webp) | |

Nahaufnahmen aus Godot für [Beet](giessen2.jpg), [Auslauf](stall2.jpg) und [Spielplatz](holzplatz2.jpg).

Die erste Beetanordnung verengte den Durchgang zur Stützmauer. Das Beet und sein Zaun rückten 1,25 m nach innen. Der Stall steht näher am Haus, damit der Zugang zur Obsternte frei bleibt. Der Dampf nutzt nach einem dunklen Fleck auf der Wasserfläche eine weiche additive Darstellung. Die ursprüngliche Blickachse am Fass führte direkt durch den Apfelbaum. Der neue Bedienpunkt liegt seitlich. [Beide Situationen aus dem Spiel](bedienpunkt.webp) zeigen oben den ersten Versuch und unten die neue Position. Bei diesem Zusatzvergleich ändern sich Standpunkt und Blickrichtung.

## Schnittstellen für #5, #8 und #9

[Gardens](../../../game/world/homes/gardens.gd) stellt über `w.detail.gardens.TOUCH` die Standorte in Weltmetern (X/Z) bereit. `nearby` liefert den Kontext `garden` mit Index, Beschriftung und Weltposition. Die Aktionen laufen über `life_game.gd` draussen und mit freien Händen. Sie sind für die aktuelle Spielsitzung gedacht. Es gibt keine neuen Save-Felder, Missionsfortschritte oder Warenbuchungen.

| Index | Aktion | Reaktion |
| --- | --- | --- |
| 0 | Backen, nachsehen, abholen | Pizza erscheint, nach vier Sekunden abholbar |
| 1 | Sprudelbad | Düsen ein und aus, Wasser und Dampf reagieren |
| 2 | Füttern | Beide Tiere hoppeln zur Futterstelle und fressen |
| 3 | Anstossen | Zwei gedämpft pendelnde Sitze |
| 4 | Giessen | Kanne hebt sich, Wasser sprüht, Blüte wächst kurzzeitig |

Neun eigene GLBs aus [Blender 4.3.2](../../../tools/model_gardens.py), gemeinsame Geometriehelfer in [craft_mesh.py](../../../tools/craft_mesh.py), Godot-Import mit LOD-Erzeugung. Die Modelle nutzen die Materialbibliothek des Spiels. Keine neuen Fremdlizenzen. Die Gartenobjekte sind gestalterische Ergänzungen. Die Gebäudegrundrisse bleiben erhalten. Die privaten Fototafeln sind keine Texturen oder Downloads.

## Prüfung

- Godot 4.8, Import und Start, 29 Python-Tests. Beide Blender-Skripte in einem leeren Ausgabeordner ausgeführt und ihre GLBs byteweise verglichen.
- `garden_places` prüft alle fünf Aktionen, Zeitablauf, Kollisionsflächen und freie Bedienpunkte. `garden_access` prüft vier Anläufe, `obstacles` weitere 23. Ausserdem bestanden `market_access`, `world_corridor`, `world_graphics`, `obstacle_save` und `save_integrity`.
- Film ab inszeniertem Start am Parkplatz im bestehenden M15 mit isoliertem Testprofil. Automatische Touch-Richtungen und normale Aktion, kein Versetzen zwischen den Stationen. Die Filmspur enthält Spielgeräusche mit angehobenem Pegel, Musik stumm. Die Schaukelaktion wird separat getestet.
- Der zusätzliche Lauf mit 0,98 m breitem Kollisionskörper prüft die Durchfahrt. Wendeflächen, Steigungen und Bedienung mit dem Rollstuhl müssen noch praktisch bewertet werden.

Reproduktion aus dem Projektverzeichnis mit Godot 4.8 und je einem frischen Testprofil unter Linux:

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --import
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 20 -s tests/garden_places.gd
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 10 -s ../tools/garden_walk.gd -- wide
MODEL_VIEWS=$(mktemp -d) XDG_DATA_HOME=$(mktemp -d) godot --path game --rendering-method gl_compatibility -s ../tools/material_views.gd -- places
export WALK_SHOTS=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --rendering-method gl_compatibility --resolution 768x432 --fixed-fps 10 --write-movie "$WALK_SHOTS/tour.avi" -s ../tools/garden_walk.gd
```

## Offene Abnahme

Mesa llvmpipe, GL Compatibility, niedrige und hohe Qualitätsstufe. Der Film verwendet die niedrige Stufe und feste 10 Bilder/s. Das ist die Aufnahmefrequenz. Für 60 FPS auf PC und 30 FPS auf Android fehlen Messungen auf Zielhardware. In der niedrigen Stufe steigen die Zeichenaufrufe beim Fass um 20 und am Gehege um 24. Nächster Schritt ist das Zusammenfassen statischer Terrassen- und Leuchtenteile und eine Messung der Framezeiten auf beiden Geräten.

Das warme Badefass bietet keine Schwimmfunktion. Schaukeln lassen sich anstossen, noch nicht besteigen. Hände und Körper der Spielfigur haben noch keine eigenen Greifanimationen für diese Tätigkeiten. Die bisherige Aussicht und die Häuser wurden in dieser Runde nicht neu modelliert. Beim Füttern verdeckt die Figur einen Teil des Auslaufs. Als Nächstes den Anlauf schräg zum Gatter führen und den Zugang zur Obsternte erneut prüfen. Die visuelle Gesamtabnahme bleibt offen.
