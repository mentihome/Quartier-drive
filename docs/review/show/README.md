# Festplatz · Duett, Eiche und Heimtor

[Godot-Spielaufnahme](Festprobe.mp4) · [Auftrag #10](https://github.com/mentihome/Quartier-drive/issues/10) · [gemeinsame Basis #21](https://github.com/mentihome/Quartier-drive/pull/21)

Die Kamera zeigt den Abschnitt beim dritten Doppelhaus. Standort und Höhen von Eiche, Festplatz und Fussballfeld sind unverändert. In den Vergleichen steht oben der Ausgangsstand bbd5b79 mit #21 bis 5e9929b und unten die neue Fassung a44fa52. Die beiden Bilder der grossen Bühne vergleichen die erste Modellrunde mit der anschliessenden Verkleidung im selben Blickwinkel.

| Blick | Vergleich |
|---|---|
| Kleine Bühne und Rampe | [Vorher und nachher](Buehne.webp) |
| Mikrofone, Lautsprecher und Schlagzeug | [Nahansicht](Nahansicht.webp) |
| Festplatz unter dem Baum | [Gesamtansicht](Festplatz.webp) |
| Eiche | [Untere Äste](Eiche.webp) |
| Heimspiel | [Tor und Netz](Tor.webp) |
| Grosse Bühne | [Seitenbühne](Seitenbuehne.webp) · [Blick vom Aufgang](Fluegel.webp) |
| Profile | [Compatibility Stufe 0](Mobil.webp) · [Forward+ Stufe 2](Forward.webp) |

![Bühne vor und nach dem Umbau](Buehne.webp)

## Spielablauf und Schnittstellen

Die Aufnahme enthält nur leise Spielgeräusche (Ton um 40 dB angehoben). Der Film verbindet zwei mit Godot Movie Maker aufgenommene Testläufe. Der Rampenaufstieg verwendet den virtuellen Stick und die normale Spielkamera auf Stufe 0. Die Probe verwendet die vorhandenen Tasten, die acht Einsätze der Mission M15 und den Kameraschnitt C08. Der Probenlauf entstand vor der letzten Verkleidung der Seitenbühnen und der Ergänzung der unteren Eichenäste. Der Aufstieg zeigt den aktuellen Stand. Keine privaten Spielstände, Fotos oder lokalen Musiktitel.

- #8 kann den Modell- und Codeabschnitt a44fa52 separat übernehmen. Der Wechsel M12 bleibt in summer.refresh(). Die vorhandenen Seitenblöcke haben jetzt Kollisionen. Der Körper Backline im Bühnenaufbau enthält drei weitere Formen für die beiden Lautsprecher und das Schlagzeug. Die vorhandenen Plattform-, Stufen- und Rampenkollisionen bleiben bestehen.
- #9 behält die Handziele aus mic_base und die beiden Positionen aus stage_duet. Die Mikrofonkapseln liegen je 23 cm hinter dem Ständer und 1,56 m über seinem Fuss. Das Schlagzeug ist Bühnendekoration ohne eigenen Spielmodus.
- Die beiden Heimtore verwenden dasselbe Mesh mit 4,50 m zwischen den Pfostenachsen. Die Netzform liegt hinter der Torlinie. Torwertung und Ballphysik bleiben in football.gd. Es gibt keine neue Netzsimulation und keine zusätzliche Ballsperre. Das Auswärtsstadion bleibt unverändert.

## Modellbau

Eigene Blender-Geometrie unter den bisherigen Projektbedingungen. Show.glb umfasst 977 668 Byte und Lower.glb 1 585 232 Byte. Godot erzeugt Mesh-LODs beim Import. Materialgruppen werden über die bestehenden MultiMeshes instanziert. Die neuen Shader nutzen die vorhandenen Holz- und Reliefkarten aus world/homes. Für Äste und Krone gilt der [bestehende Materialnachweis](../../../game/world/oak/SOURCES.md). Keine Kaufassets.

```sh
blender -b -t 2 -P tools/model_show.py
blender -b -t 2 -P tools/trees/understory.py
godot --headless --path game --import
python3 -m unittest discover -s tests -v
```

Für jede Ausführung einen eigenen leeren Benutzerordner verwenden. Die Bilder entstehen direkt im Spiel mit fest gesetztem M15-Teststand, Wetter, Tageszeit und Kamera. Mit SHOW_WINGS=1 wird die grosse Bühne geprüft. Für Forward+ die Option --rendering-method forward_plus ergänzen.

```sh
mkdir -p /tmp/festbilder
XDG_DATA_HOME=$(mktemp -d) SHOW_VIEWS=/tmp/festbilder godot --path game --fixed-fps 15 -s ../tools/show_views.gd
XDG_DATA_HOME=$(mktemp -d) godot --path game --fixed-fps 15 --write-movie /tmp/aufstieg.avi -s ../tools/show_walk.gd
XDG_DATA_HOME=$(mktemp -d) godot --path game --fixed-fps 15 --write-movie /tmp/probe.avi -s tests/stage_reel.gd
```

## Messungen

Godot 4.8 stable, Linux, Mesa llvmpipe, 1280 × 720. Die Zahlen beziehen sich auf die gesamte sichtbare Szene in Compatibility. Die 15 Bilder pro Sekunde sind die vorgegebene Aufnahmefrequenz. Es fehlt ein Bildratentest auf Zielhardware.

| Blick und Profil | Zeichenaufrufe vorher → jetzt | Primitive vorher → jetzt |
|---|---:|---:|
| Kleine Bühne 2 | 416 → 431 | 692 126 → 719 390 |
| Kleine Bühne 0 | 263 → 268 | 238 676 → 245 016 |
| Eiche 2 | 709 → 725 | 1 643 777 → 1 712 353 |
| Eiche 0 | 358 → 359 | 583 176 → 586 344 |
| Tor 2 | 314 → 321 | 265 057 → 262 441 |
| Tor 0 | 215 → 218 | 94 757 → 97 309 |

In der ersten Fassung mit zusätzlichen Zweigen wurden in der mobilen Eichenansicht 629 352 Primitive gezählt. Die 1 344 einzeln geformten Blätter mit 43 008 Dreiecken entfallen jetzt auf Stufe 0. Die Äste und die vorhandene bewegte Krone bleiben. Auf den höheren Stufen wirft die Hauptkrone den Schatten. Die dünnen Netzfäden und Zusatzblätter erhalten keinen eigenen Schattenpass.

## Prüfläufe und Grenzen

29 Python-Tests, Import und Spielstart, world_graphics mit UV-, Abstands-, Profil- und Kollisionsprüfung, world_corridor, lighting, save_integrity, stage_reel, stage_steps für alle Rollen und chair_landing für beide Bühnengrössen bestanden. Beide Kampagnen erreichten M27 und N03 mit jeweils 27 einmaligen Missionsauszahlungen. Das Duett prüfte 260 Posen und den Abstand zwischen Gesicht und Mikrofon.

Offen bleiben die Messung der 60 FPS auf dem Ziel-PC und 30 FPS auf Android, eine natürlichere Begrenzung der nahen Blattflächen sowie die sichtbaren Vegetationsübergänge zum Tal. Erst nach Sichtprüfung der Referenzzone die übrigen Quartiermodelle auf denselben Stand bringen.
