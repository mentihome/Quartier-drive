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
kurzer Ausschlag aktiviert Gehen.

## Testhof

In Bärau oben rechts **Testhof** wählen oder direkt
`godot --path game res://world/court.tscn` starten. Der Szenenwechsel startet
die Zielszene neu. Die Testinteraktionen sind im Hof verfügbar. Die Karte
in Bärau und deren Datenquellen bleiben unverändert.

| Ort | Steuerung |
| --- | --- |
| Podest links | E nimmt die Kiste auf. Bewegen und mit E abstellen. |
| Haus geradeaus | E öffnet die Tür. Durch den Eingang gehen und mit E schliessen. |
| Andere Figur | E beginnt einen kurzen Dialog. E beendet ihn. |
| Sitz rechts | E setzt die Figur hin. F und G wählen Essen und Trinken. E steht auf. |
| Grill links am Haus | Mit Platz 01 E zum Wenden drücken. E beendet die Aktion. |

Die Aktionsschaltflächen unterstützen Touch. Die Interaktionen richten die
Figur an den Stationen aus. Ein SkeletonModifier3D berechnet Ellenbogen und
Handposition aus den Weltkoordinaten von Kiste, Türklinke, Becher und Essen.
Die Zange, das Grillgut und der Grill sind im Clip des ersten Platzes enthalten.
Platz 03 verwendet Greifringe und rollt. Platz 05 bewegt sich krabbelnd.
Beide benötigen keine zusätzliche Sitzbank.

### Laufzeit und lokale Testdaten

Pro Platz wird eine Datei wie `01.glb` für die Auswahl und die Spielfigur
geladen. Für alle anderen nutzt der Hof bevorzugt `01_lod.glb` usw. Das
ist eine feste Auswahl nach Rolle. Fehlt diese Variante, wird das Hauptmodell
verwendet. Die LODs benötigen Idle, Walk, Run, Talk und Gesture. Die
Referenzmodelle teilen sich ihre Knochenkonventionen. Pro Modell wird ein
Material mit Vertexfarben und einer gekachelten Textur von 128 × 128 Pixeln
verwendet. Im ersten Testaufbau entfallen auf die zwölf Figuren zusammen
117 940 Dreiecke, gegenüber 394 441 mit allen Hauptmodellen.

Beim privaten Editor-Testpaket aktiviert `review/local_bundle` das
Geschwisterverzeichnis `../runtime/` neben dem Godot-Projekt. Das öffentliche
Projekt verwendet standardmässig `user://characters/`. Exportierte Apps
ignorieren die Editor-Option.

```sh
godot --headless --path game --fixed-fps 60 --quit-after 1500 --script ../tests/court.gd
```

Der Test erwartet entweder keine lokalen Dateien oder alle zwölf Plätze.
Er prüft Auswahl, Radbewegung, Greifen, Tragen, Abstellen und erneutes Greifen,
Gespräch, Eintritt, Essen, Trinken und Grillen. Bei einem vollständigen Lauf
muss die Ausgabe mit `PASS court cast` beginnen und darf keine Skriptfehler
enthalten. Handkontakte werden bei der ersten Figur stichprobenweise geprüft.
Für die Android-Abnahme fehlen Messungen auf Hardware. Die Desktopaufnahme
mit fester Bildrate eignet sich nur zur visuellen Kontrolle.
