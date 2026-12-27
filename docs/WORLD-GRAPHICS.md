# Quartiergrafik für die gemeinsame Spielwelt

Die [aktuelle Prüfung mit StoryFilm und zwölf Testfiguren](summer-review/README.md) enthält die Aufnahmen und die beiden nötigen Anpassungen für die Integration.
Grundlage ist c507e74 in integration/0.5.0 (Issue #5). F5 startet die bestehende Hauptszene. Das Quartier ergänzt sie im vorhandenen Aufruf von neighborhood.gd. Es gibt keine eigenen Missions-, Profil- oder Speicherdateien.

## Bedienung

- F7 wechselt zwischen Sparmodus, Standard und Hoch. Mobil ist der Sparmodus voreingestellt, am Desktop Standard. Die Stufen ändern Schattendistanz, Vegetations- und Objektreichweite sowie die Zahl der Regentropfen. Auf Mobilgeräten kann die gemeinsame Oberfläche später detail.weather.set_quality(0 bis 2) aufrufen.
- F8 wechselt von automatischem Wetter zu trocken, zu Regen und zurück. Im Automatikmodus bestimmen Spieltag und Uhrzeit den Wetterabschnitt. Beide Einstellungen gelten bis zum Neustart.
- Die Spielzeit stammt aus Summer. Nachtwache und Schlafen lösen eine fünfsekündige Lichtüberblendung aus. Die Missionsuhr läuft unverändert. Der Baufortschritt steuert Tore, gemähte Reihen und Bühne.
- Die Anzeigen der aktiven Match-Arena lesen den bestehenden Spielstand. Nur diese Arena nutzt den beweglichen Matchball. Der Quartierplatz ist weiterhin eine Station für Missionen und Training.

## Ressourcen und Schnittstellen

Die Karte verwendet die bestehende OSM- und swissALTI3D-Grundlage. Siehe [Geodaten](GEODATEN.md) und [Quellen](../game/world/DATA-LICENSE.md). Gebäudehöhen und Dachformen sind Schätzungen. Der Horizont jenseits des 500-m-Ausschnitts ist prozedural gestaltet. Er bildet keine vermessene Fernsicht ab.

Alle fünf Oberflächenkarten sind eigene prozedurale Arbeiten. Für eine Neuberechnung im Repository-Stamm genügt `python tools/world_surfaces.py` mit NumPy und Pillow. Die PNGs speichern zwei Reliefkomponenten, Helligkeit und Rauheit in RGBA. Der Godot-Import erzeugt komprimierte Varianten mit Mipmaps. Das Spiel selbst braucht weder Python noch Netzwerkzugriff.

Die Kartengenerierung läuft vor dem Grafikmodul. houses.gd erkennt deren bisherige Materialien an den Farbwerten und liest die Fensterflächen in Sechsergruppen. Bei Änderungen am Generator diese Zuordnung und die Reihenfolge der Eckpunkte prüfen. Das Modul verändert keine Gebäude- oder Grenzkollision. Kleine Ausstattungsobjekte sind nur sichtbar und blockieren keine Wege.

## Prüfung

Nach einem Godot-4.8-Import im Repository-Stamm mit isolierten Profilen ausführen.

```sh
python -m unittest discover -s tests -v
godot --headless --path game --quit-after 120
for t in smoke recovery route summer world_graphics world_corridor; do
  XDG_DATA_HOME=$(mktemp -d) timeout 60 godot --headless --path game --fixed-fps 60 -s tests/$t.gd || exit 1
done
```

world_graphics prüft den wiederholten Szenenaufbau, Wetter, Qualitätsstufen, Zeitsprünge und das Entfernen der Match-Anzeige. Die Route verwendet die Spielfigur. Der Sommertest simuliert Teile des Spielablaufs. Für die Sichtprüfung GL Compatibility mit fiktiven Profilen nutzen. Android-Build, Bildrate auf Hardware und Bedienung auf einem Touchgerät getrennt ausweisen.

## Abnahme zu #10 auf Basis von #5 und #16

Die [Godot-Aufnahmen und Testprotokolle](world-graphics/README.md) verwenden ausschliesslich generische Profile.

Die Pfade `Quartier/C00` und `Quartier/C03` liegen als Path3D in der Hauptwelt. Über `world.detail.corridor.shot("C00", progress)` erhält die gemeinsame Regie die Kameratransformation für die erste Totale. Der Wert progress läuft von 0 bis 1 über sechs Sekunden. C03 rahmt den Platz nach dem Aufbau ein. Erst nach `world.life.summer.built` einsetzen. Der Aufrufer übernimmt Szenenwahl, Zeittakt, Blickwechsel, Eingabesperre, Überspringen und Rückgabe. Die Pfade verändern weder Spielerposition noch Fortschritt.

Die Wege sind 1,8 m breite, dem vorhandenen Höhenmodell folgende Kiesflächen. Die Physik bleibt auf dem Gelände. Der Baumstamm erhält einen Zylinder als Hindernis. Am Picknickplatz bleibt um child0 ein Wendebereich mit 2 m Radius frei. Die vorhandene NPC-Bewegung bleibt beim Figurenmodul. Das Hangprofil ist kein Nachweis einer normgerechten Rollstuhlrampe.
