# Figurenpilot für #9 auf dem Spielstand von #21

Dieser Adapter ist auf **Microsoft Rocketbox Male Adult 20** zugeschnitten. Die Daten stammen aus der [Avatar Library](https://github.com/microsoft/Microsoft-Rocketbox/tree/0943055db6ec570bcef9f2c8b41c9e5467c808f9/Assets/Avatars/Adults/Male_Adult_20). Microsoft stellt die Avatare laut [Lizenzänderung](https://github.com/microsoft/Microsoft-Rocketbox/blob/0943055db6ec570bcef9f2c8b41c9e5467c808f9/README.md#november-2020-license-update) unter die [MIT-Lizenz](LICENSE-Rocketbox.md). Der Lizenztext liegt der Ausgabe bei und ist in der Blender-Datei enthalten. Bei einer Weitergabe der GLBs muss er mitgeliefert werden.

## Spielbarer Kopf in der gemeinsamen Version

Die gebündelte Rolle `adult0` kombiniert den Kopf mit dem bisherigen Testprofil 41 und dem Bewegungsrig des Spiels. Das Spiel lädt sie ohne lokale Werkstatt. Für einen Neuaufbau die sieben Dateien aus [SHA256SUMS](SHA256SUMS) im selben Ordner ablegen. Die FBX liegt in der oben verlinkten Bibliothek unter `Export`, die sechs TGA-Dateien unter `Textures`. Der Aufbau prüft vor dem Import alle sieben Hashes und lädt nichts herunter. Die MakeHuman-Revision und die benötigten Werkzeuge stehen im nächsten Abschnitt.

```bash
work=$(mktemp -d)
python3 tools/characters/fixture_cast.py /pfad/zu/makehuman "$work/build" --paired-assets /pfad/zu/rocketbox --bundle
sha256sum --check tools/characters/cast.sha256
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 60 -s tests/eye_contact.gd
```

Die bearbeitbare Quelle, das eingebettete GLB und die Lizenz liegen unter `$work/build/paired/` als `41.blend`, `41_mid.glb` und `LICENSE-Rocketbox.md`. Das GLB enthält sämtliche Texturen. Das Skript konvertiert genau diese mittlere Stufe in die kompakte Spielressource. Die generische Ausgangsfigur im Ordner `source` sowie die beiden anderen Detailstufen dienen dem Aufbau. Den Ausgabeordner deshalb nicht als privates Spielerprofil installieren. Ohne `--bundle` bleibt das Git-Projekt unberührt. [Aufnahme und Grenzen des Piloten](../../../docs/characters/review/dialogue.md)

## Früherer lokaler Ganzkörperversuch auf Linux

Verwende einen frischen Ausgabeordner ausserhalb des Repositories, Blender 4.3.2, Python 3 mit Pillow, Godot 4.8 und für die Videos FFmpeg mit libx264 und drawtext. Der Spielcode bleibt unter `game/`. Der bestehende Aufruf von `fixture_cast.py` benötigt die [MakeHuman-Basisdaten](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482) aus einem lokalen Checkout. Für eine vorhandene synthetische Werkstatt mit Slot 41 und dem aktuellen Gangtest kann der erste Python-Aufruf entfallen.

```bash
work=$(mktemp -d)
python3 tools/characters/fixture_cast.py /pfad/zu/makehuman "$work/base"
python3 tools/characters/pilot/build_pilot.py "$work/base" "$work/assets" "$work/play" --fetch
export XDG_DATA_HOME="$work/play"
godot --headless --path game --editor --import --quit
godot --headless --path game --quit-after 250 -s "$PWD/tools/characters/pilot/check_pilot.gd"
godot --path game
```

Der Schalter `--fetch` lädt genau eine FBX und sechs Texturkarten aus dem festgelegten öffentlichen Commit und prüft SHA-256. Alternativ die sieben Dateien aus `SHA256SUMS` direkt im Assetordner ablegen und den Schalter weglassen. Nur vertrauenswürdige, frisch generierte Blender-Dateien verwenden. Der Pilot liest keine Fotos ein. Das Spiel braucht keinen Internetzugang.

Nur die erste spielbare Rolle wird über die vorhandene lokale Werkstatt geladen. Die übrigen Rollen kommen aus dem bisherigen Spiel. Zum Vergleich das Spiel in einem weiteren leeren Datenverzeichnis starten. Das vorhandene Spielerprofil und die gebündelten Ressourcen werden nicht ersetzt.

```bash
XDG_DATA_HOME=$(mktemp -d) godot --path game
```

## Vergleich

```bash
python3 tools/characters/pilot/compare.py "$work/base" "$work/play" "$work/recordings"
python3 tools/characters/pilot/film.py "$work/recordings" "$work/vergleich.mp4"
```

Die Aufnahmen benötigen einen Grafikbildschirm. Der Test verwendet dieselbe Hauptszene, zwei festgelegte fiktive Nebenrollen und getrennte temporäre Spielstände. Der C00-Fangtest besetzt gezielt die empfangende Rolle mit Slot 41. Die Zuordnung im Spiel bleibt bestehen. Der Film kombiniert ganze Frames beider Durchläufe. Die Kameraprüfung schaltet die blaue Stofffarbe direkt im Material ein. Das ist eine Materialprobe. Den eigentlichen Turnierablauf decken die separaten Spieltests ab.

## Technische Grenzen

Der Adapter bringt die FBX-Bindepose in das metrische Koordinatensystem des bisherigen Biped-Skeletts. Er bildet Gliedmassen, Finger und Gesichtseinflüsse auf die alten Knochen ab. Die bereits animierten Geräte und Handziele bleiben am Rig. Das Spiel liest die eingebetteten Clips. Der Godot-Test überträgt zusätzlich einen Gehclip der gebündelten Figur mit `SkeletonProfileHumanoid` und `BoneMap` auf die kompatible Ruhepose. Es gibt keinen universellen Import beliebiger FBX-Rigs. Andere Assets benötigen geprüfte Achsen, Gelenkzuordnungen, Hand- und Fussanker sowie eigene Materialmasken. Andere Augen und Haare benötigen gegebenenfalls zusätzliche Geometrie und eigene Materialien.

Die Texturen enthalten Albedo, Normalen und Glanz. Die Rauheit ist aus dem Glanz geschätzt. Die Haar- und Augenanteile befinden sich im Kopfatlas. Die niedrigen Stufen nutzen verringerte Texturgrössen und eine Vereinfachung mit geschütztem Kopfbereich. Der Export begrenzt die Einflüsse nach der Vereinfachung auf vier Gewichte. Die drei GLBs verwenden die bestehende Auswahl für Spielende und NPCs. Eine distanzabhängige Umschaltung während eines Clips wird hier nicht eingeführt.

## Lokale Prüfung der zwölf Rollen

Im Projektstamm mit einem separaten Testprofil und vollständiger Werkstatt ausführen.

```sh
godot --headless --path game -s "$PWD/tools/characters/check_portraits.gd" -- --roster
```

Der Test liest die lokale Zuordnung, erwartet zwölf verschiedene Slots und prüft alle drei GLBs je Rolle. Er prüft Rollstuhlachsen, Kieferbewegung und Blinzeln. Bei gehenden Figuren misst er die Abweichung beider Knöchel vom erwarteten Weg während der Standphase auf einer geraden, ebenen Strecke. Ab 1 cm endet der Test mit einem Fehler. Kurven, unebenes Gelände, Übergänge und sichtbare Verformungen erfordern weiterhin eine Sichtprüfung. Alte Exporte mit abweichender FBX-Bildrate oder früheren Schrittweiten müssen neu aufgebaut werden. Ohne `--roster` bleibt der Test bei den drei synthetischen Profilen. Lokale Daten und Aufnahmen bleiben ausserhalb von Git und CI.
