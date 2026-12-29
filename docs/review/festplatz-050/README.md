# Festplatz um 19 Uhr

[Über die Rampe zum Schlagzeug · 6 Sekunden](rampe.mp4) · [Profil 0](profil-0.jpg) · [Profil 2](profil-2.jpg)

![Vier Ansichten aus der laufenden M15 mit identischen Spieler- und Kamerapositionen je Bildpaar](profil-2.jpg)

## Herkunft und Vergleich

Links steht 250a779. Rechts läuft die auf diesem Stand geprüfte Änderung aus #10. Die Spieldateien des Versuchs stimmen nach der Übernahme mit 24fcfba überein. Von #28 wurden die Teile aus a44fa52 und 4695215 übernommen. Die Seitenwände waren schon vorhanden. Die neuen Anlaufpunkte, der Kinderweg, die Kamera am Hängesessel und das Speicherformat bleiben erhalten. Die übrigen Arbeiten im Quellbranch bleiben unangetastet.

Die sechs GLBs stammen aus den Blender-Skripten `tools/model_show.py`, `tools/model_dusk.py` und `tools/trees/understory.py`. Geprüft wurden 21 Meshes ohne eingebettete Fotos, Animationen, Kameras oder externe Ressourcen. Das Tor steht auf der zusammenhängenden Spielwiese. Am Abend sind Leuchten, Wimpel, Bepflanzung und die Stufen sichtbar. Die Zweige der Eiche sind im höheren Profil detaillierter. Die Baumkronen und die Wirkung der Beleuchtung auf Zielhardware bleiben weiter zu prüfen.

## Tatsächliche Spielkamera

M15 mit grosser Bühne, Godot 4.8, GL Compatibility über Mesa unter Linux, automatisierte Bewegung in der Spielszene mit öffentlichen Figuren. In allen acht Paaren stimmen Positionen von Spieler und Kamera überein. Die Bilder stammen aus 1280 × 720 pro Seite, die Videos aus 960 × 540 pro Seite. Die Rampenfahrt zeigt pro Seite 144 aufeinanderfolgende Bilder bei 24 Bildern/s ohne Ton. Die Figur erreicht in beiden Läufen den Bühnenboden mit einer Abweichung unter 5 cm. Der Vergleich verwendet eine feste Zeitleiste.

| Motiv | Zeichenaufrufe Profil 0 | Zeichenaufrufe Profil 2 |
|---|---:|---:|
| Bühne | 370 → 391 | 652 → 711 |
| Heimtor | 295 → 299 | 458 → 470 |
| Platz | 425 → 440 | 760 → 818 |
| Eiche | 472 → 475 | 922 → 955 |

Jeweils eine Stichprobe aus dem sichtbaren Bild. Zeichenaufrufe zeigen einen Teil des Aufwands. Die Hardwareziele von 60 FPS auf PC und 30 FPS auf Android erfordern separate Messungen.

## Alte Positionen und Wege

Vor dem Einbau des Schlagzeugs konnte man mitten auf der leeren Bühne speichern. Zwei aufeinanderfolgende Positionen aus dem Linux-Paket 250a779 liegen auf verschiedenen Seiten der Mitte des neuen Kolliders. Beim Laden verschiebt die Physik die Figur um 82 bis 90 cm. Die erste Messung erwartete bei beiden dieselbe freie Richtung. Der erneute Test drückt erst gegen das Instrument und geht dann weg. Sechs Rollen auf beide Bühnengrössen verteilt gingen je rund 1,96 m und konnten wieder speichern. Bis zur Spielfortsetzung blieben Hauptdatei und Sicherung bytegleich. Die unabhängige Regression in `tests/stage_saves.gd` prüft zusätzlich zwei alte Flügelpositionen und verwendet je einen Spielstand für die kleine und grosse Bühne.

Der lokale Versuch bestand 46 Hindernisanläufe, zwei weitere an der kleinen Bühne, Treppen, Rollstuhlweg, zwölf Ansichten der Gartenkamera, M01–M27 mit beiden Turnierausgängen und N03. Die Sichtprüfung mit neuen Figuren bleibt offen.

## Wiederholen

Aus dem Projektstamm unter Linux mit Godot 4.8 und importiertem Spiel ausführen. Nur leere Testprofile verwenden. Für 250a779 dieselben Aufnahmeskripte vorher ausserhalb des Repositories ablegen.

```sh
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 30 -s tests/stage_saves.gd --quit-after 610
DUSK_VIEWS="$(mktemp -d)" XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --path game \
  --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility --disable-vsync \
  --resolution 1280x720 --fixed-fps 30 -s "$PWD/tools/festival_shoulder.gd" --quit-after 410
WALK_SHOTS="$(mktemp -d)" XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --path game \
  --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility --disable-vsync \
  --resolution 960x540 --fixed-fps 24 -s "$PWD/tools/festival_ramp.gd" --quit-after 246
```

Für den Prozesswechsel `OLD_PACK` auf den absoluten Pfad des mit 250a779 gestempelten Linux-Exports setzen. Nur die Daten des Pakets werden im Linux-Editor geladen.

```sh
export STAMP="$(git rev-parse 250a779)"
for ROLE in 0 1 2 3 4 5
do
  export ROLE XDG_DATA_HOME="$(mktemp -d)"
  PHASE=start "$GODOT" --headless --main-pack "$OLD_PACK" --fixed-fps 30 -s "$PWD/tools/old_drum_save.gd" --quit-after 175
  PHASE=restored "$GODOT" --headless --path game --fixed-fps 30 -s "$PWD/tools/old_drum_save.gd" --quit-after 175
done
```
