# Schriften in der Webfassung

**Befund vom 29. Dezember 2026.** In der ersten Spielszene erzeugte Godot 4.8 beim Aufbau der dreidimensionalen Beschriftungen 28 Fehlerzeilen. Mit eingebetteter DejaVu Sans lief derselbe Steuerungsweg durch Startmenü, Intro, M01 und Bewegung ohne Konsolenfehler. Die Prüfung betrifft den öffentlichen Ersatzkader.

| Erstes Menü | Mission nach dem Intro |
| --- | --- |
| ![Figur 1 im Webmenü](web-menue.jpg) | ![Figur unterwegs in M01](web-weg.jpg) |

| Auswahl der zweiten Figur | M01 nach der Bewegung |
| --- | --- |
| ![Wechsel auf die zweite spielbare Figur im Webtest](web-auswahl.jpg) | ![Die ausgewählte Figur läuft am Schuppen vorbei](web-wechsel.jpg) |

Der zusätzliche Durchlauf erreichte mit der zweiten Figur M01 und den Schuppen. Playwright protokollierte in allen vier Abschnitten null Fehler. Die vier Bilder wurden auf die sichtbare Auswahl und den Ortswechsel geprüft.

## Ursache

Godots integrierte Open Sans SemiBold hat ohne Betriebssystem-Ersatzschrift für drei hier benötigte Zeichen keine Glyphe. Mit deaktiviertem Systemersatz lieferte die Textformung dafür ungültige Schrift-IDs. Das passiert beim Aufbau der Welt auch dann, wenn das Menü die 3D-Texte noch verdeckt.

| Beschriftung | Zeichen | Anzahl | Mit Umriss |
| --- | --- | --- | --- |
| Vier Häuser in `life_game.gd` | ⌂ U+2302 | 4 | ja |
| Zwei Seiten der Turniereinladung in `invitation.gd` | ★ U+2605 | 4 | nein |
| Zielmarker in `life_game.gd` | ◆ U+25C6 | 1 | ja |

Die vier Häuser und das Ziel brauchen je zwei Darstellungen für Fläche und Kontur. Mit den vier Sternen ergibt das 14 Aufrufe. [Godots Label3D](https://github.com/godotengine/godot/blob/4.8-stable/scene/3d/label_3d.cpp#L334-L364) prüft die Schrift-ID beim Texturzugriff, reicht sie aber anschliessend auch bei fehlender Glyphe an die MSDF-Abfrage weiter. [TextServerAdvanced](https://github.com/godotengine/godot/blob/4.8-stable/modules/text_server_adv/text_server_adv.cpp#L2697-L2700) meldet dort einen leeren Schriftzeiger. Jeder Fehler und sein Aufrufort erscheinen als zwei Konsoleneinträge. Der Pfeil im Startknopf ist ein anderer, zweidimensionaler Text.

[3bb31a4](https://github.com/mentihome/Quartier-drive/commit/3bb31a4c4341a059583234199f7bea3bff5dca2e) enthält die Zuweisungen aus 89d0e6a. [Schrift und Lizenz](../../../game/fonts) liegen im Spiel. Das Spiel lädt keine Schrift aus dem Netz. Die drei 3D-Symbole bleiben erhalten. Für Schaltflächen mit diesen Zeichen und den Eintritt im Web steht die Schrift ebenfalls zur Verfügung. Der [Regressionstest](../../../game/tests/world_fonts.gd) prüft die vier Haussymbole, vier Sterne, eine Zielraute und die Abzeichenknöpfe ohne Systemschriften. Er lief in einem eigenen Prozess.

## Genaue Testbasis

- [PR #33 bei 477b727](https://github.com/mentihome/Quartier-drive/tree/477b7270319a0ea7a5f8709829c87d69ee71e323/tools/characters/population), Godot 4.8 Stable, offizielle Webvorlage ohne Threads, Chromium 154.0.8037.57, WebGL 2 mit SwiftShader und frischem Kontext bei 704 × 396. Für diese Messung lag kein fertiges Webpaket mit den zwölf externen Detailstufen vor. Nur die Vorbedingung zur Anzahl dieser Dateien im temporären Packwerkzeug wurde für beide Exporte ausgelassen. Das Spiel selbst nutzte seinen bestehenden öffentlichen Ersatzkader. Die Variante mit dem vollständigen Figurenpaket bleibt zur Prüfung bei #9.
- Das unveränderte `check.cjs` von #33 wartete auf die geladene Welt, startete mit Enter, übersprang das Intro mit Esc und hielt W für 20 Browserintervalle. [Vorher](browser-vorher.json) gab es 28 Einträge. Der äussere Zeitrahmen von 340 Sekunden endete nach der Messung beim letzten Screenshot. [Nachher](browser-nachher.json) gab es 0 Einträge und alle drei Aufnahmen. Am Aufrufpfad und an der Fehlerzählung änderte sich nichts. Die äussere Zeitgrenze wurde für den zweiten Lauf auf 700 Sekunden erhöht.
- Die Web-Gegenprobe kombinierte die Schriftänderungen mit der Textvariante von #33. Die Zuweisung am Startknopf wurde danach im gemeinsamen Branch unter die Schleife der vier Menütasten verschoben, damit beide Zweige ohne Konflikt zusammenpassen. `git merge-tree --write-tree` prüfte das Zusammenführen ohne Änderung eines Branches. PR #33 wurde nicht übernommen.
- 0,24 bzw. 0,22 Browserbilder pro Sekunde unter gleichzeitiger Softwareaufnahme sind zu langsam für eine Spielabnahme. Die Werte stammen aus `requestAnimationFrame`. Sie messen weder GPU-Zeit noch die Leistung eines Android-Geräts oder eines Spiele-PCs.

## Wiederholung

Den Webexport nach der Anleitung aus #33 erstellen und mit dessen `start.py` auf der Loopback-Adresse starten. Playwright und Chromium müssen lokal vorhanden sein. Den Zeichenbestand testet Godot separat. Der zusätzliche [Browsertest](../../../tools/check_web_labels.cjs) drückt vor dem Einstieg einmal die rechte Pfeiltaste. Er sichert die vier Bildschirmfotos und alle Fehler im leeren Ausgabeordner. Die Bilder müssen die geänderte Figur, M01 und die Bewegung zeigen.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/world_fonts.gd --quit-after 240
CAST_OUTPUT=$(mktemp -d) CHROMIUM=$(command -v chromium) node tools/check_web_labels.cjs http://127.0.0.1:8093/
```
