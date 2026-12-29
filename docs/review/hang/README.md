# Hangweg und Tal · #5 / #10

[30 Sekunden mit der Spielfigur](hangweg.mp4) · [Renderzähler](messungen.csv)

Spielstand M15 in der gemeinsamen Hauptszene, Godot 4.8 stable, 19 Uhr. Die Spielfigur geht 54,79 m vom letzten Garten hinter die Hausreihe. Eine Testeingabe steuert Bewegung und Blickwinkel. Die normale Kamera und die Kollisionen bleiben aktiv. Die Weglänge ist der direkte Abstand zwischen Start und Ende. Aufzeichnung nach der zweiten Gartenrunde vor der Dachbearbeitung im Tal, ohne Ton, kleines Profil, 832 × 468, 360 Einzelbilder mit festem Zeitschritt von 1/12 s.

## Bildvergleich

Oben ist jeweils der frühere Stand zu sehen, unten der neue. Die Kameras im laufenden Spiel haben dieselbe Position, Ausrichtung und Brennweite pro Paar. Ausgangspunkt ist 0c07683 mit dem Aufnahmeskript aus 5bd7336. Beim Bild Wiese ist der Ausgangspunkt die zweite Gartenrunde unmittelbar vor der Arbeit am Tal. Das Profil 2 verwendet die höhere Detailstufe, 0 die reduzierte. Beide liefen unter GL Compatibility auf Mesa llvmpipe.

| Ansicht | Hoch | Reduziert |
|---|---|---|
| Holzaufbau und weisser Sockel | [Vergleich](holz2.webp) | [Vergleich](holz0.webp) |
| Fussweg und Stützmauer | [Vergleich](weg2.webp) | [Vergleich](weg0.webp) |
| Nutzgärten und Frühbeet | [Vergleich](gartenweg2.webp) | |
| Giebel und Studio | [Vergleich](giebel2.webp) | |
| Häuser vom Hang | [Vergleich](hang2.webp) | |
| Tal und Zufahrt | [Vergleich](tal2.webp) | |
| Flachdächer unter der Wiese | [Vergleich](wiese2.webp) | |

## Umfang und offene Punkte

Die bestehenden Kartengrundrisse bleiben bestehen. Eigenmodelle in tools/model_home.py mit Blender 4.3, Export in Emme.glb. Die Frühbeete teilen sich Rahmen und Glas über MultiMesh. Die Einfassungen, das Drahtgeflecht, die Beete und die Dachmodule sind grafische Details ohne neue Kollisionskörper. Sie können bei seitlichem Verlassen des Pfades durchquert werden. Fenster und Fassaden sind nach Sicht geschätzt. Es gibt keine neue Vermessung. Verwendet werden die bestehenden Holz-, Stein- und Wiesentexturen mit den bisherigen Quellenangaben im Projekt. Keine neuen externen Assets oder privaten Bilddateien.

Die Grasauflage bildet noch eine zu regelmässige Linie. Die Übergänge der Seitentüren zum Hang, die Bepflanzung am Zaun und die Siedlungstiefe im Tal benötigen weitere Arbeit. Die Fernwaldkante und die Sportfläche sind offen. Keine visuelle Freigabe. Renderzähler beschreiben den Bildinhalt. Gerätemessungen auf PC und Android sowie eine Forward+-Prüfung stehen aus.

## Lokale Prüfung

29 Python-Tests, Import, Spielstart und world_graphics. Zusätzlich liefen world_corridor und save_integrity sowie in der Gartenrunde market_access und obstacles mit 46 Anläufen. Der Test world_graphics prüft die beiden Dachformen über die Fensterhöhe, das Sockelmaterial, zwei verglaste Frühbeete und sechs Drahtfelder.

Aus dem Projektstamm mit leerem Testprofil und öffentlichen Testfiguren ausführen.

```sh
export MODEL_VIEWS="$(mktemp -d)"
XDG_DATA_HOME="$(mktemp -d)" godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 1152x648 --fixed-fps 30 -s ../tools/material_views.gd --quit-after 210 -- hill
export WALK_SHOTS="$(mktemp -d)"
XDG_DATA_HOME="$(mktemp -d)" godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 832x468 --fixed-fps 12 -s ../tools/flower_walk.gd --quit-after 420 -- hill
```
