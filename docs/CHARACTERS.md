# Figuren im gemeinsamen Quartier

Grundlage ist Issue #5 und der Import von 0.4.0 in `c507e74`. Das einzige Projekt liegt in `game/`. Die Werkstatt ist eine interne Szene dieses Projekts. Das Menü, die Spielerwahl, das Inventar, die Tageszeit, die Geldkonten, Erfahrung und Spielstände bleiben bei den vorhandenen Spielsystemen. Die Ausgabe enthält keine persönlichen Assets.

## Einstieg

Mit Godot 4.8 Stable `game/project.godot` öffnen. F5 zeigt die gemeinsame Auswahl. Im Editor öffnet der Knopf **Charakterwerkstatt** die lokale Werkstatt. Ohne passende Modelle bleiben die generischen Figuren aus 0.4.0 verfügbar. Das gilt auch für die zusätzlichen Rollen von Polizei und Fussballgegner.

Die Werkstatt speichert unter `user://atelier/`. Der Godot-Menüpunkt zum Öffnen des Benutzerdatenordners zeigt das übergeordnete Verzeichnis. Vor der Übernahme bestehender privater Dateien eine Sicherung ausserhalb des Repositorys anlegen. Nur die Ordner `profiles`, `runtime`, `source`, `data` und optional `references` gehören ins Atelier. Alte Startdateien, Spielskripte und Exportvorgaben bleiben draussen.

### Bereits vorhandene Figuren zuordnen

In der Werkstatt ein Profil wählen und die passende Spielrolle im Auswahlfeld unter dem Namen einstellen. **Speichern** aktualisiert die lokale Zuordnung in `bindings.json`. Eine Neubelegung ersetzt die bisherige Zuweisung dieser Rolle. Zum Aufheben **Ohne Spielrolle** wählen. Die Zuordnung folgt dem Muster `{"adult0":"42"}` für ein fiktives Profil mit der Dateikennung 42. Namen und die Reihenfolge im Dateisystem bestimmen keine Spielrolle.

| ID | Funktion in der gemeinsamen Welt |
|---|---|
| adult0 bis adult5 | Erwachsene in der Reihenfolge des bestehenden Menüs und der sechs Geldkonten |
| child0 | Rollstuhl mit Rad- und Armbewegung |
| child1 | Kind zu Fuss |
| child2 | Krabbelprofil |
| child3 bis child5 | Kinder zu Fuss |

Die Profilnummer bleibt lokal. Ein Modellwechsel ändert weder die numerische Auswahl im Spielstand noch den Eigentümer einer Belohnung. Die Werkstatt bietet zusätzliche Entwurfsfelder für Alltag und Dialog. Die laufenden Missionen und NPC-Wege kommen weiterhin aus der gemeinsamen Spielwelt. Die Vorschau zeigt die Spezialität des Profils und die im Spiel erworbenen Erfahrungswerte der ausgewählten Rolle.

### Neue Modelle

1. Blender 4.3.2 mit NumPy und glTF-Exporter installieren. Die CC0-Assets aus [MakeHuman](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482) über `python tools/characters/prepare.py /pfad/makehuman /privat/atelier` lokal bereitstellen. Das Skript kopiert die benötigten Basismeshes, Morphs, Rig-Daten und den Lizenztext.
2. In der Werkstatt **+ Neu** wählen. Alter, Grösse, Körperform, Mobilität, Kleidung, Fähigkeiten und Persönlichkeit eintragen. Die Felder für Gesicht, Seitenprofil und Ganzkörper nehmen lokale Bilder entgegen. Die automatische Schätzung arbeitet mit Silhouetten, Kontrasten und Farbstichproben. Sie ist keine photogrammetrische Rekonstruktion. Annahmen eintragen und das Ergebnis von mehreren Seiten prüfen.
3. **Blender → Godot** erzeugt die editierbare Blender-Datei, GLB, reduziertes GLB und Laufzeitprofil. Der nächste Export ersetzt die Dateien dieses Slots. Manuelle Änderungen in Blender separat sichern. Bei geänderter Geometrie oder Mobilität erneut exportieren. Die Ansicht lässt sich drehen. **Hauptmenü** führt zurück in die gemeinsame Spielwelt.
4. In der Auswahl lassen sich die Modelle ziehen und drehen. Die Spielfigur verwendet das vollständige Rig. NPCs und Vorschau bevorzugen das reduzierte Modell. Die Animationen folgen Bewegung, Rollstuhlweg, Gespräch, Hauswechsel, Tragen, Minispielen und Schuss. Die Hand-IK verschiebt nur das sichtbare Objekt. Das Spiel behält die Kontrolle über den Inventarzustand. Die Strassenkorrektur berücksichtigt die beiden Dreiecke eines Segments aus 0.4.0. Bei einem anderen Strassenmesh muss die Höhenabfrage mit dem Weltbereich abgeglichen werden.

## Lokale Prüfung

Für jeden Test einen eigenen leeren Benutzerdatenordner verwenden. Unter Linux kann `XDG_DATA_HOME` je Test auf ein frisches temporäres Verzeichnis zeigen. Der Pfad zum Atelier ist dann `$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS/atelier`. Für Figurenprüfungen nur die Atelierdaten in dieses Verzeichnis kopieren. Keine echten Spielstände in automatisierten Tests verwenden.

```sh
python -m unittest discover -s tests -v
godot --headless --path game --editor --import --quit
godot --headless --path game --quit-after 120
godot --headless --path game --fixed-fps 60 -s res://tests/characters.gd --quit-after 280
godot --headless --path game --fixed-fps 60 -s res://tests/characters.gd --quit-after 280 -- --cast
godot --headless --path game --max-fps 30 -s res://tests/character_studio.gd --quit-after 4800 -- --test-studio
```

Der erste Figurentest erwartet generische Profile. Der zweite benötigt zwölf Bindungen. Der [Figurentest mit fiktiven Modellen](characters/README.md) beschreibt den automatischen Aufbau ohne private Daten. Der Werkstatttest benötigt Blender und ein frisches Atelier mit nur dem Ordner `data`. Er erzeugt eine fiktive Figur und wechselt über das Menü ins Spiel. Zusätzlich die bestehenden Tests `smoke`, `recovery`, `route` und `summer` einzeln ausführen. Das Log muss die erwarteten Ergebnisse ohne Skriptfehler zeigen. Ein Timeout allein belegt keinen bestandenen Test.

## Privater Export

Die öffentliche CI bleibt frei von persönlichen Figuren. Für eine lokale Prüfung des unveränderten Android-Presets auf einem isolierten Rechner bei geschlossenem Editor kann die Integration folgenden Aufruf verwenden.

```sh
python tools/characters/private_cast.py /privat/atelier godot --headless --path game --export-debug Android /privat/integration-debug.apk
```

Das Werkzeug prüft alle zwölf Rollen und die Git-Ausschlüsse. Es legt für die Dauer des Aufrufs ignorierte `game/world/private_actor_*.json` mit den GLBs und einer kleinen Auswahl an Laufzeitfeldern an. Die Dateien werden nach dem Prozess auch bei gemeldeten Fehlern entfernt. Nach einem Prozessabbruch durch das Betriebssystem vor jedem weiteren Build auf übrig gebliebene Dateien prüfen. Kein paralleler öffentlicher Export. Die APK enthält extrahierbare private Daten. Keine Übertragung in Issues, öffentliche Releases oder CI-Artefakte.

Release-Version, Paketkennung und Schlüssel werden von der Integration verwaltet. Eine lokal gültige Debugsignatur bestätigt keine Updatefähigkeit. Vor dem Update beide APKs mit `apksigner verify --print-certs` prüfen und mit `aapt dump badging` Paketkennung und steigenden Versionscode abgleichen. Spielstand separat sichern. Ein echter Gerätetest bleibt erforderlich.
