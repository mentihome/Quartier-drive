# Festbaum, M15 um 19 Uhr

Oben steht der gemeinsame Stand aba053b aus #21, unten die Änderung 50479a2. Die feste Route in `tools/festival_shoulder.gd` nutzt die laufende Spielszene, die öffentliche Spielfigur und ihre Schulterkamera. In acht Paaren stimmen die protokollierten Spieler- und Kamerapositionen überein. Godot 4.8, GL Compatibility, Mesa llvmpipe, 1280 × 720 pro Bild, ohne private Profile.

![Ausschnitt der Eiche mit unteren Ästen und Lampen](zweige.webp)

| Ansicht | Profil 0 | Profil 2 | Zeichenaufrufe Profil 0 | Zeichenaufrufe Profil 2 |
|---|---|---|---|---|
| Festbaum | [Vergleich](eiche0.webp) | [Vergleich](eiche2.webp) | 475 → 476 | 955 → 955 |
| Bühne | [Vergleich](buehne0.webp) | [Vergleich](buehne2.webp) | 391 → 392 | 711 → 711 |
| Platz | [Vergleich](platz0.webp) | [Vergleich](platz2.webp) | 440 → 439 | 818 → 818 |

## Was sich verändert hat

Vier ausladende und vier aufsteigende Äste tragen ungleich lange, verzweigte Blattgruppen. Das Blender-Skript erzeugt die beiden Meshes Limbs und Flush im selben GLB. Die zusätzlichen Blätter bleiben im niedrigen Profil ausgeblendet. Die Wiese variiert in Höhe, Breite und Färbung. Am Stamm wachsen einzelne Büschel zwischen den Wurzeln. Die erste Fassung dünnte in Wegreihenfolge aus. Die zweite mischt die Reihenfolge vor dem MultiMesh-Aufbau mit einem lokalen Zufallsgenerator. Im Umkreis von 1,4 m bleiben 21 von 51 Grasgruppen im niedrigen Profil aktiv. Die Positionsprüfung benötigt einen Grafiktreiber. Der Headless-Dummy gibt für alle Instanzen den Nullpunkt zurück.

Das Pflaster hat abgerundete Ecken und variiert je Stein. Die Bühne hat dunklere Brettkanten. Die Krone ist im Gegenlicht noch zu dunkel, der obere Abschluss ist aus der Schulterperspektive nur teilweise sichtbar und der Kontrast der Pflastersteine wirkt noch unruhig. Nächster Vergleich mit zusätzlichem Blick vom Rand der Wiese und gedämpfter Variation der hellen Steine.

## Prüfung und Grenzen

- 29 Python-Tests, Import, Start, world_graphics mit und ohne Grafiktreiber, world_corridor und stage_steps mit allen Rollen bestanden.
- Im ersten Durchgang bestanden 46 Hindernisanläufe und zwei Bühnenanläufe, stage_saves, chair_landing sowie M01–M27 und N03 mit beiden Turnierausgängen. Danach wurden die Reihenfolge der Grasinstanzen, Shader und Tests angepasst. Layout, Kollisionen, Spielstände und die Anfahrtsanker sind unverändert.
- Die Messwerte sind Einzelbilder auf Linux. Android-Gerät und Ziel-PC stehen aus. Keine Leistungsfreigabe.

## Wiederholung

Für beide Commits im jeweiligen Projektstamm mit leerem Testprofil ausführen. Der Blender-Neubau ist optional und erfolgt mit `blender -b -t 2 -P tools/trees/understory.py`.

```sh
export XDG_DATA_HOME="$(mktemp -d)" DUSK_VIEWS="$(mktemp -d)"
godot --headless --path game --import
godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30 -s ../tools/festival_shoulder.gd
XDG_DATA_HOME="$(mktemp -d)" godot --path game --audio-driver Dummy --rendering-method gl_compatibility --disable-render-loop --fixed-fps 60 -s tests/world_graphics.gd --quit-after 700
```
