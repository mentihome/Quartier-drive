# Rollstuhl im Quartier

[Godot-Video der Fahrt, 40 Bilder bei 24 Bildern pro Sekunde](wheel-arc.mp4)

![Oben der bisherige Radlauf, unten der korrigierte. Jeweils drei Zeitpunkte auf dem Quartierweg.](wheel-arc.jpg)

Die obere Reihe zeigt den Clip ohne Wegkorrektur, die untere dieselbe Fahrt mit Korrektur. Die Aufnahmen stammen aus der Hauptszene auf cb60096 mit dem gebündelten fiktiven Modell. Godot 4.8 lief unter Linux mit dem Compatibility-Renderer und llvmpipe. Die Prüfkamera folgt der Radnabe auf der autonomen Route um 15.15 Uhr Spielzeit. Die Simulationsrate dient dem Vergleich. Eine Bank verdeckt später die Nabe, deshalb endet das Video bei Bild 39. Das Bild oben zeigt die Zeitpunkte 0, 5 und 9 aus einem kürzeren Durchlauf.

| 30 Messpunkte im kürzeren Durchlauf | Ortsänderung in der Ebene | Abgerollter Umfang links |
|---|---:|---:|
| Nur Clip | 0,99161 m | 0,01795 m |
| Mit Wegkorrektur | 0,99161 m | 0,99161 m |

Der bisherige Generator übergab einen Winkel in Radiant an eine Funktion für Grad. Bei einer nachträglichen Korrektur über Achse und Winkel kann der Quaternionenverlauf bei einer halben Umdrehung umkehren. Der Export schreibt deshalb durchgängige Quaternionen mit linearen Zwischenwerten. Der Spielcode liest zusätzlich den tatsächlichen Weg je Nabe. Damit rollen bereits gebündelte Räder unabhängig von der Geschwindigkeit des Clips. Beim Drehen auf der Stelle laufen sie gegensinnig.

## Prüfungen

Mit leerem Benutzerverzeichnis nach dem Projektimport aus dem Stammverzeichnis ausführen.

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 24 -s tests/chair_wheels.gd --quit-after 160
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 -s tests/chair_landing.gd --quit-after 4200
```

Die erste Prüfung fährt zunächst ein synthetisches Skelett mit Lenkrollen. Danach misst sie in der wirklichen Hauptszene mit einem nachgeschalteten Skelettmodifikator. Im lokalen Headless-Lauf mit 29 Messpunkten waren es 0,96328 m für Weg und Umfang. Toleranz 5 mm. Die zweite Prüfung umfasst die Auffahrt und das Wenden bei beiden Bühnenvarianten einschliesslich der Gesprächspause.

Nach einem Neuaufbau der fiktiven Werkstatt mit Blender lassen sich auch die ursprünglichen Animationsspuren aller drei Stufen vor der Korrektur testen. Den absoluten Pfad zur Werkstatt in WORK setzen.

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game -s "$PWD/tools/characters/check_wheels.gd" -- "$WORK"/runtime/43*.glb
```

Der Test summiert 128 vorzeichenbehaftete Winkelschritte pro Rad in Walk und Run. Eine fehlerhafte Zwischenfassung mit umkehrender Bewegung wurde verworfen. Der neu erzeugte Satz bestand auf drei Stufen. Gebündelte Modelle und Prüfsummen bleiben in diesem PR unverändert.

## Grenzen

Die gebündelte Figur hat zwei einzeln animierte Hinterräder. Lenkrollen mit Nachlauf benötigen zusätzlich die Paare ForkL und CasterL sowie ForkR und CasterR. Das Skelett erwartet +Z als Fahrtrichtung und die Radmitten jeweils einen Radius über dem Ursprung. Auf der Rampe zählt der horizontale Weg. Die Lenkung ist eine kinematische Näherung. Fingerkontakt, Schlupf unter Last, vollständige visuelle Abnahme und Messungen auf echten Endgeräten bleiben offen.
