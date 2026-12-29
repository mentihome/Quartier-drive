# Vom Quartiereingang zum Festbaum · #10

[30 Sekunden auf der Quartierstrasse](quartierweg.mp4) · [Renderzähler](kosten.csv)

Die Spielfigur läuft in der bestehenden M15-Szene am violetten Haus und dem Balkon vorbei und biegt zum Festbaum ab. Der Test steuert Bewegung und Blickrichtung über die reguläre Spiellogik. Aufnahme mit Spielkamera und HUD im kleinen Grafikprofil nach der Korrektur des Findlings, vor der letzten Material- und Sockelrunde. 832 × 468, 12 Bilder pro Sekunde mit festem Zeitschritt, ohne Ton. Die Wiedergaberate ist keine Leistungsmessung.

## Acht Bildpaare aus Godot

Jeweils oben steht da48856 mit den neuen Kameraeinstellungen, unten die überarbeitete Szene. Gleiche Kamera, 19 Uhr und gleicher Missionsstand. GL Compatibility unter Mesa llvmpipe. Das kleine Profil läuft auf demselben Rechner.

| Standort | Hoch | Klein |
|---|---|---|
| Hanggaragen und Vorplatz | [Vergleich](garage2.webp) | |
| Violettes Haus | [Vergleich](violett2.webp) | |
| Drittes Haus mit Balkon | [Vergleich](balkon2.webp) | [Vergleich](balkon0.webp) |
| Gelbes Haus am Holzaufbau | [Vergleich](gelb2.webp) | |
| Quartierstrasse | [Vergleich](weg2.webp) | |
| Festbaum | [Vergleich](baum2.webp) | [Vergleich](baum0.webp) |

Zusätzliche Einzelaufnahmen zeigen [Stützen und Geländer](staender2.jpg), [Rankbogen und Terrasse](bogen2.jpg) und [Rinde und Findling](wurzel2.jpg).

## Modelle und Spielwege

Balkon, Rankbogen und Ablaufrost sind eigene Blender-Geometrie in Emme.glb. Reproduktion mit Blender 4.3 über tools/model_home.py. Die Stützen stehen im bestehenden Pflanzbeet. Der Bogen hat keine eigene Kollision. Der Findling hat einen eigenen Kollisionskörper. Die erste Position blockierte den Rundweg einer Figur. Die korrigierte Position liegt auf der anderen Stammseite. Das Material des Festbaums kombiniert [vorhandene Eichenkarten](../../../game/world/oak/SOURCES.md) mit einer Moosmaske aus dem Wiesenmaterial. Keine neuen externen Assets oder privaten Bilddateien.

Die Anordnung ist aus Blickfolgen abgeleitet. Geometrie und Farben sind Annäherungen. Die Sommerbelaubung und der laufende Festbetrieb bleiben erhalten. Die seitliche Fensterreihe am gelben Haus, die Kinderschaukel und die gegenüberliegenden Gebäude bleiben offen. Für eine Freigabe fehlen ausserdem die Prüfung in Forward+ und Messungen auf den Zielgeräten.

## Wiederholen

Aus dem Projektstamm mit den öffentlichen Testfiguren und einem eigenen leeren Profil ausführen.

```sh
export MODEL_VIEWS="$(mktemp -d)"
XDG_DATA_HOME="$(mktemp -d)" godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 1152x648 --fixed-fps 30 -s ../tools/material_views.gd --quit-after 210 -- lane
export WALK_SHOTS="$(mktemp -d)"
XDG_DATA_HOME="$(mktemp -d)" godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 832x468 --fixed-fps 12 -s ../tools/flower_walk.gd --quit-after 420 -- lane
```

## Prüfstand

Zum Stand ce08f64 liefen 29 Python-Tests, Godot-Import, Start und world_graphics. In den vorherigen Runden wurden festival_zone, market_access, obstacles (46 Anläufe, Tastatur und Touch), world_corridor und save_integrity geprüft. Der letzte Schritt verlängert die Garagentore optisch bis zum Gefälle. Am Bestand der Kollisionskörper der Garagen hat sich nichts geändert.
