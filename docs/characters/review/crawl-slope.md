# Krabbeln auf der Wiese

![Zwei Zeitpunkte mit je zwei Godot-Aufnahmen. Links steht das Modell senkrecht, rechts folgt der Rumpf dem Gefälle.](crawl-slope.jpg)

Die Arme der gebündelten fiktiven Figur child2 schwebten hangabwärts, während die Füsse im Hang verschwanden. Beide Durchläufe nutzen die reguläre NPC-Route der Hauptszene. Für die linke Spalte liefert die Abfrage der Stützebene als Kontrolle immer den senkrechten Einheitsvektor. Rechts verwendet die Figur das gemessene Gefälle. Das Rig, die Clips und der Bewegungspfad bleiben gleich.

Godot 4.8 Compatibility unter Linux mit llvmpipe, frisches Profil ohne Atelier, 800 × 450, 30 simulierte Bilder je Sekunde, Wetterstufe 1. Die seitliche Prüfkamera folgt dem aufrechten NPC-Knoten in 1,22 m Entfernung mit 31° Sichtfeld. Die Oberfläche ist bis auf die Quellenangabe ausgeblendet. Oben läuft Walk bei 0,925 s und unten bei 0,358 s. Kameraposition und Clipzeit stimmen je Bildpaar überein. Das sind Prüfbilder und keine Messung der Bildrate.

Die Ausrichtung verwendet die Höhen des Geländes und der sichtbaren Wegbeläge an vier Stellen mit je 24 cm Abstand zur Mitte. Weicht der Mittelwert der gegenüberliegenden Höhen um mehr als 25 mm von der Auflagehöhe im Zentrum ab, bleibt die betreffende Achse waagrecht. Die Neigung wird nur am sichtbaren Modell geglättet. Beim Sitzen richtet es sich wieder auf. Physikkörper, Interaktionspunkte und Speicherposition bleiben unverändert.

Der bestehende Test in `game/tests/characters.gd` überprüft die sichtbare Neigung auf der Wiese mit einer zweiten, kürzeren Messstrecke, eine Stufenkante, den unveränderten Standort in einer Dialogpause und das Weiterkrabbeln danach. Er lief mit dem gebündelten Kader bei 15, 30 und 60 simulierten Bildern pro Sekunde.

```sh
for rate in 15 30 60; do
    XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --fixed-fps "$rate" -s tests/characters.gd --quit-after 950
done
```

Die Korrektur richtet den gesamten Körper aus. Die Finger des generischen Modells stehen noch steil und es gibt weiterhin Abstände zum Boden. Einzelkontakte an Stufen, schnelle Richtungswechsel und die Leistung auf einem Android-Gerät sind offen.
