# NEIGHBORS – Der Sommer, der alles verändert

Stand auf Basis von c507e74 für #5. Die Geschichte läuft in der Hauptszene von game/. Das [Missionsregister](game/world/MISSION_REGISTRY.json) enthält alle 47 bestehenden Schritte der 27 Hauptmissionen in der Reihenfolge von 0.4.0. M04–M27 sind vereinfachte Abläufe. Unter den sechs Nacht-IDs ist N03 als Meldevariante spielbar. N01, N02 und N04–N06 sind reserviert. Das Register übernimmt den vorhandenen Spielinhalt. Die vollständige Zuordnung zu acht Kapiteln steht aus.

## Kapitel 1 spielen

1. M01 am grossen Baum starten, zwei verschiedene Erwachsene ansprechen und den Trainingsball zum Baum bringen. Mit F ablegen. Die Trikotkiste steht in der Garage am Eingang, hinter dem niedrigen Tisch. Seitlich vorbeigehen, die Kiste aufnehmen und beim Baum ablegen.
2. M02 mit der Idee von child0 beginnen, drei Erwachsene einladen und Trikotfarbe sowie Wappen festlegen.
3. M03 auf der Wiese beginnen. Die gemeinsame Variante bringt zwei Punkte Zusammenhalt. Wer alleine arbeitet, übt Handwerk. Rasen und Laub erledigen, dann die Tore am Platz aufstellen.

Am PC bewegt WASD die Figur. E löst die Aktion aus, J öffnet das Auftragsbuch. Figurenwechsel über das Menü erfordert freie Hände. Die vorhandene Speicherung in summer_v2.json umfasst die Auswahl, Gegenstände, Kontakte, Entscheidungen und Konten. Es gibt keine zweite Kasse.

## Texte von Dot importieren

Die [Vorlage](docs/dot.example.json) als UTF-8 unter `user://dot.json` speichern und das Spiel neu starten. Im Godot-Editor lässt sich der Benutzerdatenordner über das Projektmenü öffnen. Lokale Inhalte bleiben ausserhalb des Repositories. Nach Entfernen der Datei gelten beim nächsten Start wieder die Originaltexte.

- Unter `texts` verweist M01/2 auf den zweiten Schritt von M01. Die Zählung beginnt pro Mission bei 1. N03 hat einen eigenen Eintrag.
- Nur vorhandene Textfelder überschreiben. `prompt` ist der Zieltext, `dialog` der Gesprächseinstieg. `question`, `reply` und `speakers` gehören zu den Gesprächen mit adult0 bis adult5. {npc} und {line} werden in den dafür vorgesehenen Feldern ersetzt.
- Bei `choices` bleibt links der gespeicherte Originalwert erhalten. Rechts steht der neue sichtbare Text. Antworten innerhalb eines Dialogs müssen unterscheidbar sein.
- Fehlende Ziele, unbekannte Schlüssel, leere Texte und unzulässige Werte verwerfen das gesamte lokale Paket. Die Konsole meldet den Fehler. Die eingebettete Fassung bleibt spielbar.

Neue Ereignistypen und zusätzliche Missionsschritte erfordern eine abgestimmte Erweiterung. `story_registry.gd` prüft die Reihenfolge gegen den Vertrag von summer_v2, da die Spielstände absolute Schrittpositionen und die Weltlogik feste Schwellen verwenden. Die Spielmechanik bleibt in summer.gd und den gemeinsamen Systemen. Die bestehende Exportregel für world/*.json nimmt das Register mit.

## Tests im Repository-Stamm

Nach Import mit Godot 4.8 unter Linux jeweils ein leeres Datenverzeichnis verwenden.

```sh
python -m unittest discover -s tests -v
godot --headless --path game --editor --import --quit
for t in story_registry chapter_one summer recovery route smoke; do
  XDG_DATA_HOME=$(mktemp -d) timeout 150 godot --headless --fixed-fps 60 --path game -s tests/$t.gd || exit 1
done
```

chapter_one simuliert Ziehen und Tasten über die Eingabehandler, löst Dialogbuttons aus und wartet auf die tatsächlichen Aktionsfenster. Es lädt die Szene über den gespeicherten Zustand neu. summer setzt Positionen, Timing und Tore gezielt für die vollständige Ablaufprüfung. Beide Tests ersetzen keinen Gerätetest.

Der Kapiteltest spielt beide Varianten ab demselben Speicherpunkt vor der Trikotwahl. Er vergleicht Gold/Stern/Zusammen und Blau/Raute/Alleine, lädt das Ergebnis jeweils zweimal und prüft Buchungen sowie die Prämie am Folgetag. Alte Tagesprämien mit der Endung „Tag 1.0“ zählen wie „Tag 1“. Vorhandene Buchungstexte bleiben erhalten.
