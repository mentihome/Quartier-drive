# Auf dem Weg zum leeren Pokalsockel

[Godot-Vergleich als MP4](vergleich.mp4) · [Einzelbild bei 1,8 Sekunden](sicht.jpg)

![Links schneidet der Bügel durch die Beine, rechts sind beide Beine sichtbar.](sicht.jpg)

Die Halterung des Hängesessels ragte im Garten über die begehbare Kollisionsform hinaus. Bei flacher Sicht sprang die Kamera bis an die Figur. Die Kamera hebt sich jetzt vor dem Hindernis und senkt sich dahinter wieder. Die vorhandene Kollisionsprüfung bleibt aktiv. Die Höhe folgt dem platzierten Modell. Das Gelände, der Laufweg und die Eingabe bleiben gleich.

## Vergleich aus dem gemeinsamen Spiel

Links läuft 438a161, rechts die Änderung in diesem Verzeichnis. Zwei Blickwinkel ab demselben M07-Testzustand mit je 96 aufeinanderfolgenden Bildern pro Seite. Bei 1,8 s verdeckt das Gestell links den Schritt. Ab 3,2 s zeigt der zweite Anlauf das alte Heranspringen. Die Spielfigur erreicht bei beiden Versionen nach 307 bzw. 306 Physikschritten dieselbe Endposition. Aufnahmen aus Godot 4.8 unter Linux mit GL Compatibility, 1280 × 720 pro Aufnahme, auf 960 × 540 pro Seite skaliert. Die Zeitleiste verwendet 30 Bilder/s ohne Ton. Das ist keine Gerätemessung.

| Messung am Gestell | 438a161 | Mit Kamerakorrektur |
|---|---:|---:|
| Treffer bei 18’380 Sichtlinien | 43 | 0 |
| Grösster Weg der Kamera innerhalb von 1/60 s | 1,883 m | 0,0995 m |

Für jede Kombination aus drei Richtungen und vier Neigungen prüft der Test die Strecke vom Auge der Kamera bis zu Kopf, beiden Unterschenkeln und beiden Füssen gegen die Dreiecke von `SeatIron`. Im alten Stand wurde die identische Platzierung aus dem Gartenaufbau nachgerechnet. Die neue Version übernimmt sie vor dem Zusammenfassen der Instanzen. Simulierte 15, 30 und 60 Bilder/s lieferten nach der Korrektur dieselben Werte. Zwischen den Messpunkten, bei weiteren Richtungen, anderen Hindernissen und neuen Figuren ist die Sicht separat zu prüfen.

Nach dem Godot-Import aus dem Projektstamm mit je einem leeren Testprofil unter Linux ausführen.

```sh
for rate in 15 30 60
do
  XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --path game --headless --fixed-fps "$rate" \
    -s tests/garden_view.gd --quit-after 6500 -- --matrix
done
```

Für die Aufnahmen das aktuelle Testskript vor dem Versionsvergleich ausserhalb des Spiels sichern. Jeweils die gleiche Skriptdatei mit einem leeren Bildordner verwenden. Der Aufnahmemodus braucht die neue Messschnittstelle nicht.

```sh
driver="$(mktemp --suffix=.gd)"
cp game/tests/garden_view.gd "$driver"
frames="$(mktemp -d)"
NEIGHBORS_FRAMES="$frames" XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --path game \
  --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 1280x720 --disable-vsync --fixed-fps 30 --quit-after 590 -s "$driver"
```

## Figurenwahl aus #9 und #31

[Porträts](portraet.jpg) · [Ganze Figuren](ganz.jpg)

Die Bildpaare zeigen links 53cca06 und rechts die isolierte Anpassung aus 2f86e5b auf derselben Basis. Bei sechs Rollen und zwei Ansichten unterschritten zuvor zwölf Fälle den vorgesehenen Abstand zum Schliessen-Knopf, danach keiner. Der Test prüft auch gedrehte Figuren. In #21 sind die beiden Änderungen aus #31 als db769b4 und 438a161 übernommen.

Der Wechsel von der Porträtpose zu Gehen, Rennen und Tragen wird zusätzlich mit einer künstlichen Taschenform geprüft. Die öffentlichen Modelle enthalten diese Form bislang nicht. Eine Abnahme der endgültigen Kleidung oder Gesichter steht aus. Keine privaten Modelle, Aufnahmen oder Spielstände verwendet.
