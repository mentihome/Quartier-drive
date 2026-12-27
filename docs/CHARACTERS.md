# Lokale Figuren in Godot 4.8

Das Projekt sucht beim Start nach eigenständigen GLB-Dateien in
`user://characters/01.glb` bis `12.glb`. Die Nummer bezeichnet den lokalen
Platz. Namen, Referenzfotos, Zuordnungen, Renderings und Blender-Dateien
bleiben ausserhalb des Checkouts. Nur vertrauenswürdige lokale Exporte nutzen.
Die öffentliche APK enthält keine persönlichen Modelle.

## Modell vorbereiten

- Blender-Master in einem getrennten privaten Ordner aufbewahren. In Metern
  arbeiten, Füsse am Ursprung, Blickrichtung in Blender −Y (in Godot +Z).
- Armature mit gewichteten Meshes als GLB mit eingebetteten Daten exportieren.
  Pro Vertex höchstens vier Einflüsse verwenden. Aktionen separat exportieren,
  Ortsbewegung im Spiel steuern und Clips ohne horizontale Verschiebung anlegen.
- Der erste AnimationPlayer braucht Idle, Walk und Run. Weitere Aktionen
  erscheinen in der Vorschau. Für andere Bewegungsarten können die drei
  Zustände passende Ruhe-, Langsam- und Schnellfahrbewegungen enthalten.
- Den Export bei geschlossenem Spiel in den lokalen Benutzerdatenordner
  kopieren. In Godot über Projekt → Benutzerdatenordner öffnen erreichbar.
  Auf Android liegt dieser Ordner im privaten Speicher der App. Bei einer
  eigenen debuggable Testinstallation lässt sich der erste Platz mit ADB
  befüllen, sofern der Gerätezustand und die App dies erlauben.

```sh
adb shell run-as ch.mentihome.quartierdrive mkdir -p files/characters
adb exec-in run-as ch.mentihome.quartierdrive sh -c "'cat > files/characters/01.glb'" < 01.glb
```

## Prüfen

```sh
python -m unittest discover -s tests -v
godot --headless --path game --editor --import --quit
godot --headless --path game --quit-after 120
godot --headless --path game --script ../tests/characters.gd --quit-after 60
```

Ohne lokale Dateien muss der letzte Test `PASS: fallback` ausgeben. Für den
Referenztest auf Platz 01 zusätzlich Sit, Gesture, Carry und Grill exportieren.
Der Test prüft Posenänderungen, Rotation, bei mehreren Plätzen den Wechsel und
die Übernahme ins Spiel. Erwartet wird `PASS: selection and spawn`.

Beim Spielstart die Vorschau ziehen, Animation im Menü prüfen und Spielen
wählen. Ohne Modell oder beim Überspringen bleibt die Kapsel. Im Spiel
steuern WASD oder der linke Touchbereich die Bewegung. Umschalt oder ein
kurzer Ausschlag aktiviert Gehen. Die übrigen Aktionen sind vorerst nur in
der Vorschau verfügbar. Auf einem Zielgerät zusätzlich Startzeit, Speicher,
Bildrate, Touch-Gesten und Bodenkontakt prüfen.
