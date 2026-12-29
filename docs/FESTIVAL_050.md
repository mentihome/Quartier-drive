# NEIGHBORS 0.5.0 · Sommer, Musik und Festkasse

## Einstieg und Spielstände

Im Hauptmenü wechseln die Pfeile die Spielfigur. Die Figur lässt sich drehen und in der Ganzkörperansicht betrachten. Eingabe oder der goldene Knopf startet das Spiel. Im Spiel öffnet Esc die Pause. Eine weitere Betätigung führt zurück. In einem Dialog schliesst Esc zuerst den Dialog, in einem Film überspringt es die Szene. Die Anleitung zeigt Ziel, Karte, Figurenguthaben, Club und Turnier. J oder Aufträge im Spiel öffnet das ausführliche Journal mit Inventar und Buchungen.

Neues Spiel belegt nach Bestätigung den ersten freien von sechs Plätzen. Gespeichert wird beim Betreten. Sind alle Plätze belegt, bleibt die Auswahl der bisherigen Spielstände möglich. Ein Löschen über das Menü ist nicht vorgesehen. Platz 01 verwendet weiterhin `user://summer_v2.json`, seine Sicherung und den ursprünglichen 0.4-Import. Plätze 02 bis 06 verwenden die Endungen `_1.json` bis `_5.json` mit eigener Sicherung. Eine vorhandene, auch unlesbare Datei belegt den Platz. Ein unlesbarer Platzwähler `summer_active` sperrt Schreibzugriffe bis zur Auswahl. Die Proberunden verwenden keinen dieser Plätze. Die Einstellungen stehen separat in `summer_options.cfg`.

Die Detailstufe ändert das bestehende Wetter- und Grafikprofil. Der aktive Renderer steht im Menü. Die Windows-Startoption für Forward+ bleibt separat. Laufzeit und Aufnahmerate sind getrennt zu messen.

## Musik nur auf dem eigenen Gerät

Es fehlen der autorisierte Titelsong **Neighbors** vom Album **Seasons of the Valley** und die zehn freigegebenen Aufnahmen oder Instrumentalversionen mit Titel, Album und optionalen Zeitmarken. Keine Songtitel für diese zehn Plätze erfinden. Titeldatei wie bisher als `user://neighbors.ogg` oder `user://neighbors.mp3` lokal bereitstellen. Der Benutzerordner gehört zur jeweiligen Godot-Installation. Nichts davon in den Projektordner, nach GitHub oder in Testaufnahmen kopieren.

Die Bibliothek liest `user://frescoflow/index.json` offline. Das Strukturbeispiel enthält ausschliesslich Platzhalter. Die Rechtefreigabe darf nur für tatsächlich autorisierte Dateien auf `true` stehen.

```json
{
  "artist": "Frescoflow",
  "authorized": false,
  "slots": {
    "1": {"file": "01.ogg", "title": "Beispiel A", "album": "Lokal", "cues": []},
    "2": "02.mp3"
  }
}
```

Die Schlüssel 1 bis 10 bleiben stabil. Einfache Dateinamen im gleichen Verzeichnis, MP3 oder Ogg Vorbis bis 32 MiB pro Datei, Index bis 32 KiB. Keine URLs, Unterverzeichnisse oder doppelten Dateinamen. Die Erklärung des Rechteinhabers kann das Programm nicht verifizieren. Eine erkannte Datei kann beim Dekodieren noch scheitern. Die Vorschau und das Fest spielen nur freigeschaltete Einträge ab. Im Kampagnenspeicher stehen Platz und Punkte ohne Metadaten und Dateinamen.

Für eine synchronisierte Wiederholung liefert der Rechteinhaber acht Objekte in `cues`. Jedes hat einen ganzzahligen `at_ms` ab Dateianfang und `side` mit A oder D. Erster Einsatz frühestens nach 550 ms, Abstand mindestens 550 ms, letzter Einsatz bis 600000 ms und mindestens 450 ms vor dem Ende. Der Taktgeber ist die Audiowiedergabe mit Misch- und Ausgabelatenzkorrektur. Ohne passende Freigabe, Datei und Zeitmarken bleibt der visuelle Übungsmodus verfügbar. Die Erstfreischaltung ist stumm. Die Eingaben bewerten das Timing. Das Spiel zeichnet keine Stimme auf. Dateiauswahl auf dem Gerät, gesungene Tonhöhe, echte Musiksynchronisation mit den Originalen und Abspann bleiben offen.

## Drei Stufen und zwei Wege

Bei sechs von acht Treffern erhält die Figur für einen neuen Platz drei Rufpunkte. Bestwertverbesserungen wiederholen die Prämie nicht. An der Bühne erscheinen nach drei, sechs und zehn Plätzen zusätzliche Wimpel, Lichter und Leuchtbalken. Zu den Proben und zum Eröffnungskonzert kommen dann zwei, fünf und acht vorhandene Gäste. Die Clubkasse erhält einmalig 15, 30 beziehungsweise 50 QF beim Erreichen der Stufe. Bestehende Spielstände rekonstruieren die Dekoration ohne rückwirkende Gutschriften.

M17 führt zu C09. Nach der Lichtwahl in M18 zeigt C10 den leeren Kassentisch. Nach dem Einsatz der Spiel-Feuerwehr lässt sich die Geschichte am Baum auf zwei Arten fortsetzen. Die Spiel-Polizei kann direkt übernehmen. Wer selbst der Zeugin, dem Band an der Bühne und dem Lieferschein nachgeht, entlastet die Kapitänin mit Belegen und erhält vier Rufpunkte sowie zwei Punkte Zusammenhalt. Im Rat werden dann einmalig 30 QF zurückgebucht. Die Alternative verwendet eine Ersatzkasse.

Der Arbeitseinsatz bringt Handwerk und zwei Punkte Zusammenhalt. Ein Benefizfest zahlt 10 QF plus 2 QF pro freigespieltem Platz. Die Entschuldigung bringt fünf Rufpunkte und einen Punkt Zusammenhalt. Die 47 Speicherpositionen der Kampagne ändern sich nicht. Feuerwehr und Beweisübergabe sind noch als Dialoge umgesetzt. Die Ratssitzung ersetzt noch keine vollständige Inszenierung von C11 und C12.

## Nachprüfen

- `bash tools/check_game.sh` mit Godot 4.8 im Suchpfad prüft unter anderem beide Kampagnenwege, Menü, getrennte Profile und die drei Stufen.
- `GODOT=godot bash tools/check_local_music.sh` benötigt FFmpeg. Der Test erzeugt nur Stille im temporären Profil und prüft die Wiedergabeuhr, Unterbrechung und Dateifilter.
- `game/tests/menu_flow.gd` und `game/tests/festival_story.gd` können mit festem Takt von 15 Bildern pro Sekunde in ein leeres absolutes `DIALOGUE_FOLDER` aufnehmen. Nur mit fiktiven Modellen, eigenem leerem `XDG_DATA_HOME` und grafischem Godot ausführen. Der zweite Test startet isoliert vor M17. In beiden Kampagnendurchläufen wird M17 vom ersten Brief aus erreicht.
