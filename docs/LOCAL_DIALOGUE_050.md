# Dialoge am Baum und bei der Festkasse

In M01 fragt eines der sechs erwachsenen Gegenüber nach dem Turnierbrief. Beim Auswählen der Frage über den Brief antwortet die gesteuerte Figur, danach das Gegenüber. Die Begegnung zählt beim Auswählen. Wer den Dialog sofort schliesst, verliert den bereits gespeicherten Fortschritt nicht. C10 hat vier Einsätze von zwei Figuren. Beide Szenen verwenden die vorhandenen Figuren, die Spielkamera und den unveränderten Missionsablauf.

## Im Vorbeigehen grüssen

Tagsüber draussen mit freien Händen bis auf rund 2,65 m an einen sichtbaren Bewohner herantreten. «Grüssen» antippen oder G drücken. Die Figur schaut auf, gestikuliert und lässt sich weiterhin steuern. Das Gegenüber unterbricht seinen Weg für eine kurze Antwort. E öffnet weiterhin das Gespräch, in M01 führt die zweite Antwort zu den weiteren Fragen. Der Gruss ersetzt weder die Briefübergabe noch einen erforderlichen Kontakt.

Pro aktivem Erwachsenen und Gegenüber steigt die persönliche Sympathie am ersten Gruss eines Spieltags um einen Punkt, bis höchstens 100. Ein späterer Gruss am selben Tag ist möglich. Es gibt keine QF. Der freiwillige Eintrag `summer.bonds` enthält je Paar (z. B. `adult2/adult1`) den Wert `trust` und den letzten Spieltag `greeted`. Bei älteren Spielständen fehlt dieser Eintrag. Scheitert die Speicherung, bleibt der Punkt für den nächsten Versuch verfügbar.

Die zwei Godot-Prozesse in `tools/check_game.sh` prüfen die Taste und simulierte Touch-Ereignisse, freie Sicht, Tageswechsel, die Rückkehr aus dem Menü und den Neustart mit einer zweiten Rolle. Für einen manuellen Vergleich in M01 am Werkstattweg vor dem ersten Briefkontakt G, danach E und 2 drücken. Nur die Beziehung darf sich ändern. Der Gesprächspartner soll sich nach der Geste wieder bewegen.

## Konkrete Hilfe beim ersten Kontakt

In M01 nach dem Gruss E drücken, «Witeri Frage» wählen und «Wie geht es dir?» fragen. Der Ablauf ist auch während der Suche nach einem Teammitglied verfügbar. Wenn noch eine andere geeignete erwachsene Figur unterwegs ist, bietet der Nachbar einen Tipp an.

- **Annehmen** – Ein grüner Ring auf der kleinen Karte folgt der nächsten geeigneten Person höchstens 45 Sekunden lang. Die gelbe Zielmarkierung bleibt erhalten. Erst nach dem tatsächlichen Weg und der Frage zum Brief zählt der Kontakt. Personen, die den Brief bereits kennen oder schon im Team sind, werden bei der jeweiligen Suche ausgelassen.
- **Freundlich ablehnen** – Das Gespräch endet ohne Änderung.
- **Schroff antworten** – Die angesprochene Person zieht ihr Angebot zurück und verliert einen Sympathiepunkt. Eine Entschuldigung ändert die nächste Antwort. Der Punkt bleibt abgezogen. Ein späterer freundlicher Gruss zählt frühestens am Folgetag wieder. Der Hauptauftrag bleibt spielbar.

Im Auftragsbuch unter «Kasse und Buchungen» → «Sympathie und Kontakte» stehen nur die Kontakte der aktuellen Rolle. Der grüne Ring erlischt beim Figurenwechsel, beim Wechsel des Missionsschritts und sobald die Person als Kontakt zählt. Die Markierung ist eine vorübergehende Orientierungshilfe. Im Speicherstand bleiben die Werte des Paares, bei einer Kränkung zusätzlich `hurt`, `hurt_day` und nach einer Entschuldigung `apology`.

`tools/check_game.sh` startet ein frisches Profil für den Weg zur markierten Person. Drei weitere Prozesse prüfen die beiden Absagen, das Zurücknehmen einer Änderung bei einem Schreibfehler, den Neustart mit der zweiten Rolle, die Entschuldigung und den nächsten Tag. Der Weg zum Briefkontakt ist mit Touch-Ereignissen getestet. Der Hinweis hilft beim Finden einer Person. Die Navigation um Hindernisse bleibt beim Spieler.

## Sprachdateien

Das Spiel liefert keine Aufnahmen mit. Für jeden Einsatz kann eine autorisierte Datei im Godot-Benutzerordner unter `user://speech/` liegen. Den Ordner im eigenen Profil anlegen. Keine Aufnahmen im Repository, in öffentlichen Beispielen oder in CI ablegen. Der Offline-Spielbetrieb erfordert weder Netzwerk noch Mikrofon. Der Musikordner für Frescoflow ist davon unabhängig.

| Einsatz | Kennung und Dateiname im lokalen Ordner | Rolle |
| --- | --- | --- |
| Gruss im Freien, höchstens 2,1 Sekunden | `hello.adult1.wav` | adult1 |
| M01, Begrüssung | `M01.hello.adult1.wav` | adult1 |
| M01, gewählte Frage | `M01.ask.adult4.wav` | adult4, gesteuerte Figur im Beispiel |
| M01, Antwort | `M01.reply.adult1.wav` | adult1 |
| C10, fehlende Kasse | `C10.till.wav` | adult1 |
| C10, erste Aussage | `C10.witness.wav` | adult1 |
| C10, Einwand | `C10.caution.wav` | adult4 |
| C10, Rauch | `C10.smoke.wav` | adult4 |

Für die anderen Erwachsenen in M01 die jeweilige Kennung aus `game/world/dialogue.json` verwenden. Ausschliesslich freigegebene Stimmen, keine Imitation realer Personen. Nur unkomprimierte Mono-WAV mit 16-Bit-PCM, 16 bis 48 kHz, maximal 12 Sekunden und 1 200 000 Bytes je Zeile. In der Filmszene muss die Aufnahme in den jeweiligen Kameraschnitt passen. C10 wechselt bei 4,6, 9 und 14 Sekunden. Der letzte Einsatz endet spätestens bei 18,58 Sekunden. Die Wiedergabe stoppt mit dem nächsten Einsatz, beim Überspringen und beim Schliessen. Ein pausierter Film pausiert die Stimme.

## Daten für neue Dialoge

Jede Zeile besitzt eine eindeutige `id`, die Sprecherkennung `role`, den Dialekttext `gsw` und den Hochdeutsch-Untertitel `de`. Die ID besteht aus durch Punkte getrennten Bezeichnern. Der Dateiname ist immer die ID mit der Endung `.wav`. Es werden keine Pfade aus der JSON-Datei geladen. Neue Szenen benötigen eine Zuordnung zwischen ihrem Auslöser und der Zeilen-ID. Stimmt eine über Dot geänderte M01-Zeile nicht mit dem Eintrag überein, hat die lokale Fassung Vorrang. Dann entfallen die unpassende Stimme und die Übersetzung.

Die Optionen unter Einstellungen gelten für alle sechs Speicherplätze und stehen in `summer_options.cfg`. Die Sprachdateien und die Untertitelwahl verändern den Spielstand nicht. Die Auswahl «Aus» für Untertitel blendet nur tatsächlich vertonte Zeilen aus. Bei fehlender oder ungeeigneter Datei bleibt der Text im Bild. Die Rollen im Katalog sind generisch.

## Prüfung und Grenzen

Der isolierte Test in `game/tests/local_speech.gd` verwendet eine Sekunde digitale Stille für die Wiedergabe. Die Messung der Kieferbewegung verwendet den Bone `Jaw` unter `head`. Die Öffnung folgt der Lautstärke in 20-ms-Fenstern. Eine Zuordnung einzelner Laute zu Lippenformen und eine sprachliche Abnahme stehen aus. Das gemessene Verhalten der Steuerung belegt weder den Emmentaler Dialekt noch die Verständlichkeit oder die Qualität einer tatsächlichen Aufnahme.

```bash
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --max-fps 60 -s tests/local_speech.gd --quit-after 10000
```
