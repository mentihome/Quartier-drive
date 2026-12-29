# Sechs fiktive Bewohner für das gemeinsame Quartier

Der Versuch gehört zu #5, #9 und #21. Die Hauptszene unter `game/world/main.tscn`, die Rollen-IDs und die Spielstände bleiben gleich. Die sechs Entwürfe ersetzen für diese Prüfung die **öffentlichen** Erwachsenen in Auswahl, Missionen und NPC-Rollen. Vorhandene lokale Atelier-Zuordnungen haben Vorrang. Die Rollen behalten ihre alten Storytitel und Aufgaben. Alter und Beruf des Entwurfs ändern die Geschichte nicht. Kinder und Besucher bleiben auf dem bisherigen Stand.

## Modelle lokal einsetzen

Godot 4.8 Stable und Python 3 verwenden. Alle folgenden Befehle starten im Repository-Stamm. Den Figurenordner aus dem separat gelieferten Modellpaket ausserhalb von `game/` ablegen. Er enthält die GLBs direkt im Stamm. Die Prüfsummen in `reviewed.sha256` binden den Import an die fiktiven Testdaten. Das Skript schreibt 18 komprimierte Szenen nach `game/cast/population`. Dieser lokale Ausgabeordner ist von Git ausgeschlossen.

```sh
export GODOT=/pfad/zu/godot
P="$PWD/tools/characters/population"
"$GODOT" --headless --path game --import
python3 "$P/install.py" /pfad/zu/entpackten/modellen
"$GODOT" --path game -- --residents
```

Ohne den Schalter startet der Desktop mit seinem bisherigen Kader. Im Web haben die vorhandenen Testressourcen automatisch Vorrang vor den alten fiktiven Modellen. Die bisherige Besetzung bleibt bei fehlenden Ressourcen verfügbar. Der Versuchsordner sollte vor einem regulären Android- oder Desktop-Release ausserhalb von `game/` liegen, da die bestehenden Presets alle Ressourcen einpacken.

## Neue Varianten bauen

1. Die öffentliche Testfigur A über `python3 tools/characters/fixture_cast.py /pfad/zu/makehuman /pfad/zu/neuer/basis` erstellen. Die Basis enthält `source/41.blend` und `runtime/41.json`. Das Rig besitzt die zum Spiel passenden Finger, Handwerkzeuge und Aktionsnamen.
2. Im lokalen Ordner `donors` je einen Unterordner nach Asset-ID anlegen. Die FBX-Datei und die in `sources.sha256` genannten TGA-Karten aus dem unten verlinkten Rocketbox-Stand darin ablegen. Keine Fotos nötig. `cd /pfad/zu/donors && sha256sum -c "$P/sources.sha256"` prüft die 47 Eingaben.
3. Blender 4.3.2, Python mit Pillow und NumPy sowie Node.js mit den Paketen in `package.json` bereitstellen. Die installierten Abhängigkeiten werden nur beim Bauen verwendet. Nach der Einrichtung arbeitet die Pipeline ohne Netz.
4. `people.json` beschreibt sechs Rollen und ihre freigegebenen Quellen. Für eine Reproduktion keinen Seed angeben. Ein Seed variiert Alter innerhalb der Altersgruppe, Körperbau, Grösse, Kiefer, Pigment, Haarfarbe, Stofffarbe, passende Accessoires und Gang. Haarschnitt und Kleidungsschnitt hängen am gewählten Spendermodell. Neue Schnitte brauchen ein geeignetes lizenziertes Basismodell. Die Schablonen für Bart und graues Haar sind an dessen UV-Layout gebunden.

```sh
npm install --ignore-scripts --prefix "$P"
python3 "$P/build.py" /pfad/zu/basis /pfad/zu/donors /pfad/zu/neuem/export
# Weitere Kombination mit eigenem Ausgabeordner
python3 "$P/build.py" /pfad/zu/basis /pfad/zu/donors /pfad/zu/variante --seed 91
```

Blender überträgt die Bindepose segmentweise auf das gemeinsame MakeHuman-Rig. Blickachsen werden pro Auge aus der Geometrie bestimmt. Die zusätzlichen Lid- und Blickspuren erweitern die vorhandenen Animationen. Die Proportionen bestimmen die Schrittlänge. Die Spielsteuerung nutzt den bestehenden Zweigelenk-IK-Löser für den Spieler und die vorhandenen Dialog- und Blickmodifikatoren. Für Grillzangen enthalten die Profile gemessene Handversätze in Millimetern entlang X und Z des Griffkoordinatensystems. Nach einer Änderung von Händen oder Basis die Kontaktmessung wiederholen.

Die hohe Stufe verwendet geglättete Geometrie und 1024er Texturen. In der mittleren Stufe bleiben die ursprünglichen Körperflächen mit 512er Texturen erhalten. Die Fernstufe verwendet 256er Karten und die mit Meshoptimizer vereinfachten Flächen. Die ursprüngliche Blender-Dezimierung liefert die Texturvorlage. `distance.mjs` baut die endgültige Ferngeometrie aus der mittleren Stufe auf, um Finger, Fussgelenke und Augen zu schützen. Der Godot-Import erzeugt zusätzliche bildschirmabhängige Indexstufen und komprimiert Texturen samt Mipmaps. Entfernte Statisten wechseln ab 17 m zu selteneren Posen und ab 14 m wieder zurück. Dialoge, inszenierte Szenen und Navigation bleiben von dieser Drosselung ausgenommen.

## Webexport und lokale Prüfung

Das Spiel verwendet Godot mit WebGL 2. Die Web-Vorlage muss zur Engine passen. Aus den offiziellen 4.8-Exportvorlagen `web_nothreads_release.zip` in einen lokalen Ordner ausserhalb des Projekts entpacken. Benötigt werden `godot.js`, `godot.wasm` und die zugehörigen Audio-Worklets. `pack_web.py` fügt für den Export vorübergehend ein Web-Preset mit den bestehenden Datenschutzfiltern hinzu. Es entfernt die hohe Stufe aus dem Webpaket und stellt danach die Konfiguration wieder her. Währenddessen die Export-Presets im Editor geschlossen halten.

```sh
WEB=/pfad/zum/webordner
cp "$P/index.html" "$P/start.py" "$P/../pilot/LICENSE-Rocketbox.md" "$WEB/"
python3 "$P/pack_web.py" "$WEB/godot.pck"
python3 "$WEB/start.py"
```

Im Browser `http://127.0.0.1:8093/` öffnen. Mit Enter starten, Esc beendet den Einstieg, WASD bewegt die Figur. Ein vorhandenes altes Testpaket kann als `before.pck` mit `?before` geladen werden. Es verwendet dieselbe Browser-Origin. Zum Vergleich ein getrenntes Testprofil verwenden. Der Server bindet nur an Loopback.

## Prüfungen

```sh
python3 -m unittest discover -s tests
"$GODOT" --headless --path game -s "$P/validate.gd" --quit-after 100
"$GODOT" --headless --path game -s "$P/soles.gd" --quit-after 100 -- --residents
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 15 -s "$P/selection.gd" --quit-after 850 -- --residents
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 60 -s res://tests/grill_contact.gd --quit-after 600 -- --residents
```

In den Protokollen auf Assertions und das jeweilige PASS-Ergebnis achten. Die abschliessende Ausgabe allein reicht bei Godot nicht. `capture.gd` und `motion.gd` benötigen eine grafische Sitzung. Für jede Aufnahme einen eigenen leeren Speicherpfad verwenden. Für den Vergleich dieselbe Aufnahme einmal ohne und einmal mit `-- --residents` ausführen.

```sh
mkdir -p /tmp/quartier-bilder
CAST_OUTPUT=/tmp/quartier-bilder XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --path game --audio-driver Dummy --disable-vsync --disable-render-loop --resolution 832x520 --fixed-fps 15 -s "$P/capture.gd" --quit-after 600 -- --residents
```

Für die Bewegung `motion.gd` mit 768 × 432 und eigenem Ausgabeordner verwenden. Die Einzelbilder entsprechen 15 simulierten Schritten pro Sekunde. Playwright benötigt ein lokal verfügbares Chromium und das Node-Paket `playwright`. Bei laufendem Webserver mit `CHROMIUM=/pfad/zu/chromium CAST_OUTPUT=/tmp/quartier-web node "$P/check.cjs" http://127.0.0.1:8093/` starten. Der Lauf erzwingt reproduzierbare Softwaregrafik und misst 20 Browser-Frameintervalle beim Gehen. Eine Konsolenfehlermeldung macht diesen Lauf rot.

## Quellen und Rechte

- [Microsoft Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox/tree/0943055db6ec570bcef9f2c8b41c9e5467c808f9/Assets/Avatars/Adults) liefert sechs fiktive Körper, Gesichter, Kleidung, Haare und Karten. [MIT-Lizenz](../pilot/LICENSE-Rocketbox.md) in den Blender-Dateien, den GLBs, den Godot-Szenen und beim Modellpaket mitführen.
- [MakeHuman](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md) liefert CC0-Ausgangsdaten für das Projekt-Rig. Die Bewegungen stammen aus der Projektbibliothek. Die Freigabe für eine Veröffentlichung des gesamten Spiels folgt daraus nicht.
- [Blender](https://www.blender.org/about/license/) mit Python als Erstellungswerkzeug. Rigify wurde mit einem 159-Knochen-Metarig geprüft. Ein Rigwechsel würde die vorhandenen Hand-, Blick- und Animationsbindungen betreffen. MPFB wurde in diesem Lauf nicht separat eingesetzt.
- [glTF Transform](https://github.com/donmccurdy/glTF-Transform) und [Meshoptimizer](https://github.com/zeux/meshoptimizer) unter MIT. [Basis Universal](https://github.com/BinomialLLC/basis_universal) unter Apache 2.0 wurde nur im Transporttest verwendet. `transport.mjs` und `test_transport.gd` prüfen Standard-GLB, Meshopt und KTX2 getrennt. Kein Meshopt-Decoder im ausgelieferten Spiel erforderlich.
- [Godot](https://godotengine.org/license/) unter MIT, [Playwright](https://github.com/microsoft/playwright) unter Apache 2.0. Three.js ist im bestehenden Spiel nicht im Einsatz. Es gibt keine zweite Laufzeit.
- Keine Mixamo-Clips bezogen. Es lag kein autorisierter Animationsbestand vor. Poly Haven lieferte HTTP 403. Es wurden die zu den Figuren gehörenden Stoff- und Reliefkarten verarbeitet. Es erfolgten weder kostenpflichtige Käufe noch Uploads privater Fotos.
