# NPC-Bewegung nach einem Gespräch

![Vier Godot-Aufnahmen mit einer generischen Figur in Türkis. Oben springt sie nach links, unten geht sie einen kleinen Schritt weiter.](resident-pause.jpg)

Die obere Reihe zeigt den gemeinsamen Stand 02c91c6, die untere die Korrektur aus #9. Links steht die Figur vor dem Dialog, rechts sieht man den nächsten Physikschritt nach dem Schliessen. Aufnahmen aus der Hauptszene in Godot 4.8 mit dem Kompatibilitätsrenderer unter Mesa llvmpipe. Beide Durchläufe verwenden die gebündelten generischen Modelle, eine feste Kamera und dieselbe Beleuchtung. Für die Sichtprüfung liegt der Mittelpunkt der Kreisbahn von adult1 auf der freien Fläche bei x = −22 und z = −2,3. Die Ausgangsphase wurde für beide Aufnahmen auf ungefähr null gestellt.

| Messung | Bisher | Mit Korrektur |
|---|---:|---:|
| Ortsänderung zwischen den beiden Bildern | 2,597 m | 0,01192 m |

Zwischen den Bildern lag je ein Physikschritt von 1/60 s. Der Aufnahmetest wartet bei offenem Gespräch 720 ms. Zusätzlich kostet das Rendern und Speichern des ersten Bildes auf der CPU Zeit. Bisher beeinflusste die gesamte verstrichene Echtzeit die Kreisbahn. Der alte Messwert hängt daher von der Maschine ab. Bei einem Radius von 1,3 m und 0,55 rad/s soll die Figur in diesem Schritt etwa 11,92 mm zurücklegen.

## Wiederholbarer Test

Mit einem leeren Benutzerdatenverzeichnis aus dem Repository starten.

```sh
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --fixed-fps 60 -s res://tests/characters.gd
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --fixed-fps 60 -s res://tests/characters.gd -- --fallback
```

Der Test prüft die Position nach sechs Schritten bei 60 Hz, einer simulierten Gesprächspause von vier Sekunden und drei Schritten bei 30 Hz. Die Rollstuhlroute folgt weiterhin ihrer eigenen Wegberechnung. Die Korrektur betrifft die Zeitbasis der normalen Kreiswege. Überschneidungen von Wegen, Hindernisse und Fusskontakt auf unebenem Terrain bleiben gesonderte Aufgaben.
