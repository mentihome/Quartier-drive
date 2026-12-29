# Abend am Festbaum · #10

[Spielaufnahme mit Ton, 36,75 s](Abendweg.mp4) · Godot 4.8, M15, reguläre Schulterkamera. Ein Test steuert die Spielfigur über den virtuellen Stick vom Weg am Baum über neun Wegpunkte auf die Bühne. Die Kamera folgt der Figur. Die Aufnahme zeigt den Zwischenstand vor dem Austausch der einzelnen Stufenlampen gegen Lichtleisten. Compatibility, Profil 0, feste 12 Bilder/s im Movie Maker, Spielton um 40 dB angehoben. Für GitHub von 1280 × 720 auf 832 × 468 verkleinert.

## Gleiche Kamera um 19 Uhr

Jeweils oben 8e604a8, unten 4695215. Testprofil ohne private Daten. Godot Compatibility mit hoher Detailstufe, ausser beim Mobilprofil.

![Festbaum vor und nach der Änderung](Festbaum.webp)
![Bühne vor und nach der Änderung](Buehne.webp)

[Festplatz](Festplatz.webp) · [Weg und Rampe](Weg.webp) · [Baumkrone](Krone.webp) · [Mobilprofil am PC](Mobil.webp)

## Weitere Durchgänge

- Die ersten Änderungen liessen harte Querlinien im Pflaster und helle Tischflächen zurück. Die Wege berücksichtigen jetzt die angrenzenden Wegstücke. Die Einfassung endet an Abzweigungen. Grasbüschel und Blüten variieren in Grösse und Richtung. Die Tischplatten spiegeln weniger stark.
- [Flutlicht im Zwischenvergleich](Flutlicht.webp) und [Platz bei Dämmerung in Forward+](Feld.webp). Vier geneigte Strahler mit je 40 Linsen richten ihr Licht aufs Feld.
- [Laterne und Blumenkasten in Forward+](Blumen.webp) vor dem letzten Umbau der Treppe. Die endgültigen Lichtleisten sind im Bühnenvergleich und in der [Zeitreihe um 19, 20 und 21 Uhr](Abendlicht.webp) sichtbar. Die Sonne blendet am Horizont aus, damit die Schatten beim Richtungswechsel nicht springen.

Die vier GLBs stammen aus dem eigenen Blender-Skript. Der Import erzeugt LODs. Im hohen Profil stehen 318 Grasbüschel und 70 Blütengruppen entlang der Wege. 94 Wimpel bewegen sich im Wind. Die Pflanzung an der Bühne folgt der Bauentscheidung. Keine neuen Speicherfelder oder Änderungen an Missionszielen. Für #8 und #9 bleiben Rampenzugang und Spielfigursteuerung erhalten.

## Messungen und Grenzen

Godot 4.8 unter Linux mit llvmpipe. In der festen Bühnenkamera sank die Zahl der Zeichenaufrufe nach Abschalten der nächtlichen Sonnenschatten um 20.20 Uhr von 1031 auf 340 und um 21 Uhr von 965 auf 340. Vergleich der letzten beiden Beleuchtungsvarianten, Compatibility Profil 2. Die Messung gilt nur für diese Ansicht. 60 FPS auf PC und 30 FPS auf Android sind offen. Das Mobilprofil lief auf Linux. Blattdichte und Astverteilung im Gegenlicht sowie die gleichmässigen Rasenflächen neben dem Pflaster bleiben sichtbar hinter dem Zielbild zurück. Nächster Vergleich mit derselben Festbaumkamera und variierten Blattgruppen.

29 Python-Tests, Headless-Import und Start, world_graphics, world_corridor inklusive Rollstuhlweg und Kamerafahrt, lighting, save_integrity und stage_reel bestanden. Im Verlauf der Runde liefen beide Turnierausgänge von M01 bis M27 und N03 mit Neuladen durch.

## Wiederholen

Im Projektstamm mit Godot 4.8 und eigenem Testverzeichnis ausführen. Die GLBs liegen bei. Für einen Neubau genügt `blender -b -t 2 -P tools/model_dusk.py`.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
export DUSK_VIEWS="$(mktemp -d)"
godot --headless --path game --import
godot --path game --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 15 -s ../tools/dusk_views.gd
DUSK_CLOCK=1 godot --path game --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 15 -s ../tools/dusk_views.gd
DUSK_DETAIL=1 godot --path game --rendering-method forward_plus --resolution 1280x720 --fixed-fps 15 -s ../tools/dusk_views.gd
godot --path game --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 12 --write-movie "$DUSK_VIEWS/weg.avi" -s ../tools/dusk_walk.gd
```
