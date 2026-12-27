# Figurenprüfung im Quartier · #9

[16 Sekunden direkt aus Godot](route.mp4) · [Griff](grip.png) · [Seitenansicht](profile.png) · [Rollstuhl](ride.png)

Godot 4.8 Stable, GL Compatibility, `res://world/main.tscn`, Basis `c507e74`. Die Kamera folgt den echten Laufzeitmodellen. Die zwei fiktiven Erwachsenen und der fiktive Rollstuhl-NPC stammen aus den drei JSON-Profilen unter `tools/characters/fixtures/`. Die übrigen Rollen verwenden im Video den Fallback. Für die separate Lastprobe wurden alle zwölf Modelle erzeugt.

| Ausgangsmodell mit Blender-Skript aus b5273d0 | Gleicher Blickwinkel mit 9e978dd |
| --- | --- |
| ![A vorher](front-before.png) | ![A nachher](front.png) |
| ![B vorher](second-before.png) | ![B nachher](second.png) |

Beide Seiten verwenden dasselbe Profil, dieselbe Spielbeleuchtung und Kameraposition. Bei A scheint die Haut durch die Bartstoppeln, bei B liegt das Haar im Dutt an. Lippenfarbe und Kragenkante sind bei beiden überarbeitet. Im Hintergrund können sich NPCs zeitabhängig bewegen.

## Was die Aufnahme zeigt

- 0–5,25 s · Stand, Gehen, Kiste aufnehmen, tragen und absetzen. Die Hände greifen höher an die Seiten. Beim Absetzen wechselt der Inventarstatus sofort, während das sichtbare Mesh noch bis zur Ablageposition gleitet.
- 5,25–9,7 s · Drehung, Sprint, leichter Anstieg, Stopp und Hauswechsel. Die Höhe des Spielerzentrums steigt auf der kurzen Strecke um etwa 32 cm. OpenDoor läuft nach dem Zonenwechsel. Es gibt noch keinen Kontakt zur Klinke.
- 9,7–16 s · Wechsel zu B, Front und Profil, Rollstuhlfahrt, Annäherung und Dialog mit Kopfbewegung und Gestik.

Die Eingaben und Kameras sind geskriptet. Der Test blendet das HUD weitgehend aus und setzt die Spielerposition für den Start, den Modellwechsel und das Treffen. Er nutzt die bestehende Bewegungssteuerung und Aktionstaste. Der Film enthält 320 echte Frames bei festem Simulationsschritt von 1/20 s, ohne Ton. Die Wiedergaberate ist kein FPS-Benchmark.

## Nachstellen unter Linux

Voraussetzungen aus der [Werkstatt-Anleitung](../CHARACTERS.md) einschliesslich des dort verlinkten CC0-Datenstands. `MH` auf dessen Checkout setzen. Das folgende Beispiel startet im Repository. Die Testordner sind leer und voneinander getrennt. Persönliche Dateien dürfen in keinem davon liegen.

```bash
work=$(mktemp -d)
python tools/characters/fixture_cast.py "$MH" "$work/trio"
python tools/characters/fixture_cast.py "$MH" "$work/twelve" --full
function run_cast_check() {
    local data
    data=$(mktemp -d)
    mkdir -p "$data/godot/app_userdata/NEIGHBORS"
    ln -s "$work/$1" "$data/godot/app_userdata/NEIGHBORS/atelier"
    shift
    XDG_DATA_HOME="$data" godot --path game --audio-driver Dummy "$@"
}
run_cast_check trio --headless --fixed-fps 60 -s res://tests/cast_quality.gd --quit-after 600 -- --fixtures
run_cast_check twelve --headless --fixed-fps 60 -s res://tests/characters.gd --quit-after 400 -- --cast
mkdir "$work/frames"
run_cast_check trio --resolution 960x540 --fixed-fps 20 --disable-vsync -s res://tests/cast_reel.gd -- "$work/frames"
ffmpeg -framerate 20 -i "$work/frames/%04d.png" -c:v libx264 -crf 18 -pix_fmt yuv420p -an "$work/route.mp4"
run_cast_check twelve --resolution 960x540 --fixed-fps 20 --disable-vsync -s res://tests/cast_reel.gd -- metrics
```

## Validierung

- 10 Python-Tests, Headless-Import und 120 Startframes, smoke, recovery, summer und route bestanden. Die Route erreichte alle fünf Wegpunkte. characters bestand sowohl mit Fallbacks als auch mit zwölf fiktiven GLBs und den zugehörigen LODs.
- cast_quality bestand mit und ohne das Trio. Geprüft wurden auch fehlende oder falsche Rollenangaben, drei Stichproben beider Handflächen beim Aufnehmen und Tragen mit weniger als 4 cm Abstand zum Ziel, die versetzte Box während des Absetzens, Rollstuhlziel und Gespräch, Raumwechsel, Figurenwechsel nach M01, M02 und M03 sowie erneutes Laden mit Schritt 14 und 265 QF Clubkasse. Die Missionsereignisse in diesem Test werden direkt ausgelöst. Es gelten die Mechaniken von c507e74. Ein erneuter Test mit den Änderungen der Story- und Integrations-PRs steht aus.
- Die Rollstuhlroute sucht am Heimatpunkt einen 2,4 m langen Abschnitt mit maximal 8 Prozent Steigung entlang dreier Messlinien und prüft auf statische Hindernisse. Die Figur fährt hin und zurück und wartet in der Nähe des Spielers. Das ist eine kurze lokale Route. Querneigung, dynamische Hindernisse und weitere Quartierziele sind offen.

## Geometrie und Laufzeit

| Fiktives Profil | Dreiecke GLB | Dreiecke LOD | Clips GLB / LOD |
| --- | ---: | ---: | ---: |
| A | 116 751 | 8 730 | 21 / 12 |
| B | 112 005 | 8 222 | 21 / 12 |
| Rollstuhl | 112 451 | 11 994 | 19 / 11 |

Aus den Indizes aller Mesh-Primitiven der GLBs berechnet, einschliesslich ausgeblendeter Ausrüstung. Die Hauptfigur nutzt die hohe Stufe, NPCs und Menü die reduzierte. Im Test mit zwölf Rollen sind ein Spieler und elf NPCs in der Welt verteilt. Je nach Blickrichtung ist nur ein Teil im Bild.

Separater Lauf mit zwölf Profilen auf `a8cf705`, 960 × 540, Godot 4.8 GL Compatibility, Mesa llvmpipe 25.0.7, Xvfb, vier virtuelle CPU-Kerne, 320 Frames nach neun Aufwärmframes. Festes Simulationstiming, Messung zwischen den Frame-Enden ohne PNG-Ausgabe. Figurenwechsel einschliesslich GLB-Laden enthalten. Godot meldete, dass der Treiber die VSync-Einstellung nicht unterstützt.

| Gesamtbild | Median | P95 | Maximum |
| --- | ---: | ---: | ---: |
| Framezeit in ms | 146,37 | 255,30 | 555,83 |
| Draw Calls | 621 | 901 | 977 |
| Gerenderte Primitive | 259 725 | 476 765 | 719 521 |

Das Software-Rendering verfehlt beide Zeitbudgets. Der Zähler für Primitive umfasst die gesamte Szene und mehrere Renderdurchgänge. Er misst die Figuren nicht isoliert. 30 FPS auf Android und 60 FPS auf PC sind ungeprüft. Nächste Schritte sind ein Geräteprofil mit #8/#13, eine mittlere Spielerstufe mit allen Interaktionsclips und die Prüfung von Ladespitzen beim Figurenwechsel.

Weitere offene Punkte sind Fussgleiten bei abrupten Drehungen, Griffreichweite bei grossen Abständen oder während der Bewegung, Fingerkontakte, Gesichtsausdruck und Haarübergänge in Nahaufnahme sowie die visuelle Einzelabnahme der restlichen Rollen. Weder C00 noch C03 sind hier als fertige Filmsequenzen enthalten. Keine Änderung an Paketkennung oder Save-Schema.
