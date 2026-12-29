# NEIGHBORS – Der Sommer, der alles verändert

## M05 · [Garage-Cup](docs/review/garage-cup-050/README.md)

Nach dem Training steht der Parcours auf der Wiese offen. Zu Fuss die drei Fahnen bestätigen oder mit dem Trottinett durch vier Tore fahren. Das nächste Tor ist goldgelb. Die Zeitentafel im Vereinslog zeigt nach der Fahrt alle vier Zwischenzeiten. Wer die Richtzeit von acht Sekunden verpasst, kommt trotzdem zum Derby. Beim ersten Abschluss gibt es 10 QF für die aktive Figur, 5 QF für den FC und 10 Ruf.

## Der verschwundene Festumsatz

In C09 steht die Kasse hinter der Bühne, in C10 fehlt sie. Erst die Menschen in Sicherheit bringen, dann die Aussagen prüfen. Eine Zeugin, Band Nummer 17 und der Fuchs auf dem Lieferschein entlasten die Kapitänin. Wer die Spiel-Polizei übernehmen lässt, kann das Fest mit einer Ersatzkasse fortsetzen. [Wege und Konsequenzen in M17–M21](docs/FESTIVAL_050.md)

## Bandprobe, Fest und Turnier in #21

**M27 · Eine Bühne für alle.** Am Festplatz kann die Figur einen freigeschalteten lokalen Song und die zweite Stimme wählen. Im [29-sekündigen Schlussfilm](docs/review/finale-050/README.md) führen Preis, Grill, Kasse und Duett zum letzten Wortwechsel. «Jetz wär no Platz für e zweiti Bühne…» – «Nei.» Danach kann man direkt weiterspielen. Dot kann die Zeilen in [M27/1](docs/dot.example.json) ändern. Geänderte Texte haben Vorrang vor alten Sprachaufnahmen.

Die Probe in M14 eröffnet die Setlist. Das erste erfolgreiche Karaoke-Duell in M15 speichert den Fortschritt vor dem 14-sekündigen Duett C08. Nach dem Film übernimmt man wieder dieselbe Figur für das Buffet in M16. Am [Glacewagen auf dem Markt](docs/GLACEMARKT_050.md) fragt ein Festgast nach seiner Lieblingssorte. Die Einladung ist auch nach einem ausverkauften Markttag möglich. Steht der Wagen am Haus, portioniert die Figur dort weiter mit der Aktionstaste. Danach führt M17 zur Tanzfläche. Wiederholungen an der Bühne können das Programm vor dem Fest in M27 erweitern. Das Überspringen des Films erzeugt keine Belohnung.

In M24 spielt der Quartier-FC gegen drei Teams. Zwei Gruppensiege öffnen das Finale in M25. Sonst geht es um die Platzierung. Eine Niederlage lässt den Rückweg zu M26 und M27 offen. Gruppenstand, Kontakte, Ergebnis, Medaille oder Pokal und die Auszahlung bleiben gespeichert. [Aktueller Spielablauf und Grenzen](docs/review/season-050/README.md)

## Derby und Pokalspur im Kandidaten #21

Nach M06 speichert das Spiel das Ergebnis vor dem zwölfsekündigen C04. Ein Sieg bringt die einmalige Derbyprämie. Auch Remis und Niederlage eröffnen den Kontakt. C05 zeigt nach dem Fund des blauen Pfeils den leeren Sockel. M08 ersetzt die bisherige Zeitmessung durch eine Auswahl an der Wäscheleine. Die falsche Antwort kann wiederholt werden. Beide Aussagen erscheinen als Hinweise im Auftragsbuch. M09 verwendet weiterhin den Schuppen und den Blumentopf. C06 zeigt den Fund bei der zweiten Baumgruppe nach der Wahl in M10. Die Kapitänin reagiert auf die Antwort und die gewählte Spielfigur. Versöhnen bringt am Grill Hilfe beim Wenden, Rätselduell eine Frage zur Spur im Schuppen und Gegenstreich eine längere Frist vor dem Anbrennen. Nach der Einladung beider Mannschaften geht es zum Bühnenbau. Die Texte der Kapitänin lassen sich in Dot über `M10/1` und `M11/1` mit `replies` pro Antwort anpassen. Die Antwortschlüssel sind fest. Die [Vorlage](docs/dot.example.json) enthält ein Beispiel. Die Filme selbst vergeben keine Punkte.


Stand auf Basis von c507e74 für #5. Die Geschichte läuft in der Hauptszene von game/. Das [Missionsregister](game/world/MISSION_REGISTRY.json) enthält alle 47 bestehenden Schritte der 27 Hauptmissionen in der Reihenfolge von 0.4.0. M04–M27 sind vereinfachte Abläufe. Von den sechs Nachtmissionen sind N02 am Festbaum und N03 an der Garage spielbar. N01 und N04–N06 sind reserviert. Das Register übernimmt den vorhandenen Spielinhalt. Die acht Kapitel folgen dem [Drehbuch in #16](https://github.com/mentihome/Quartier-drive/blob/095fa56/docs/story/CAMPAIGN.md). Nur die ersten drei Missionen sind Gegenstand der Filmabnahme.

## Film und Steuerung

[Aufnahmen, Testprotokoll und Grenzen](docs/review/story-050/README.md)

Bei einem neuen Profil startet **Quartier betreten** den 30-sekündigen Morgen im Quartier (C00). Die Kamera zeigt die Quartierstrasse, die Arbeiten auf der Wiese, die Spielidee von child0 und den Turnierbrief. Nach dem Aufstellen der Tore folgt der 10-sekündige Übergang C03. Der erste Untertitel reagiert auf die Wahl in M03. Danach ist der erste Pass das aktive Ziel.

Die Schaltflächen **Pause** und **Überspringen** sind während des Films verfügbar. Am PC pausieren Leertaste oder P. Escape überspringt die Szene. Die Spielkamera und die Bewegungssteuerung kehren zur gewählten Figur zurück. Ein vorhandener Spielstand überspringt C00. C03 beginnt beim Übergang von M03 nach M04. Das Spiel speichert den Fortschritt vor der Kamerafahrt. Auch ein Abbruch der Wiedergabe führt beim nächsten Laden direkt zum Missionsziel. Der Film selbst schreibt keine Prämie.

## Kapitel 1 spielen

1. M01 am grossen Baum starten, zwei verschiedene Erwachsene ansprechen und den Trainingsball zum Baum bringen. Mit F ablegen. Die Trikotkiste steht in der Garage am Eingang, hinter dem niedrigen Tisch. Seitlich vorbeigehen, die Kiste aufnehmen und beim Baum ablegen.
2. M02 mit der Idee von child0 beginnen, drei Erwachsene einladen und Trikotfarbe sowie Wappen festlegen.
3. M03 auf der Wiese beginnen. Die gemeinsame Variante bringt zwei Punkte Zusammenhalt. Wer alleine arbeitet, übt Handwerk. Rasen und Laub erledigen, dann die Tore am Platz aufstellen.

Am PC bewegt WASD die Figur. E löst die Aktion aus, J öffnet das Auftragsbuch. Figurenwechsel über das Menü erfordert freie Hände. Die vorhandene Speicherung in summer_v2.json umfasst die Auswahl, Gegenstände, Kontakte, Entscheidungen und Konten. Es gibt keine zweite Kasse.

## N02 · Wache am Baum

Nach M03 draussen unter **Aufträge → Nachtwache starten** in den Abend wechseln.
Während des Notfalls M19 bleibt die Zeitwahl gesperrt. Am Festbaum übernimmt eine
andere erwachsene Figur die Aussicht. Wähle die Startfahne oder die Wäscheleine.
Nähere dich der Laterne, richte die Kamera darauf und wähle **Prüfen**. Zähle
die breiten dunklen Streifen auf dem Lampenschirm. Der Deckel und der untere
Rand zählen nicht. Mit 1 oder 2 oder über die eingeblendeten Antworten melden.

Eine falsche Angabe lässt die Aufgabe offen. Die richtige färbt das Licht grün.
Erst die Rückmeldung am Baum bringt einmalig einen Punkt Zusammenhalt.
Die Figur darf wechseln. Nach einer Unterbrechung kann die Wache in einer
weiteren Nacht fortgesetzt werden. Beim nächsten Morgen nach dem Abschluss
verschwindet das Warnlicht. N03 bleibt unabhängig erreichbar, auch direkt
nach dem Zeitsprung. Während der Polizeireaktion ruht die Wache am Baum.

## N03 · Die offene Garage

Nach M03 draussen **Aufträge → Nachtwache starten** wählen und die offene Garage
beim Eingang melden. Du kannst zuerst am Festbaum nachsehen oder die Garage
direkt aufsuchen. Die Anfahrt der Spiel-Polizei dauert rund dreieinhalb
Spielsekunden. Unter **Aufträge → Kasse und Buchungen** steht nach der Rückgabe,
wer die 45 QF erhalten hat. Der Ruf steigt einmal um fünf Punkte.

Wenn die Meldung nicht gespeichert werden kann, bleibt die Garage offen. Melde
sie erneut, sobald Speichern möglich ist. Scheitert die Rückgabe, wähle
**Erneut speichern** oder später **Aufträge → Übergabe erneut speichern**.
Du kannst zwischendurch die Figur wechseln. Die Prämie gehört der meldenden
Figur. Bei einer laufenden Meldung in einem älteren V2-Spielstand ohne diese
Angabe zählt die dort zuletzt gespeicherte Figur. Frühere Buchungen bleiben
unverändert.

## Texte von Dot importieren

Die Schweizerdeutsch-Texte für M01–M03 stammen aus dem [Dot-Paket aus #16](https://github.com/mentihome/Quartier-drive/blob/095fa56/docs/story/dot.de-CH.json). Das vollständige Paket übersetzt auch die späteren Schritte und N03. Die [Vorlage](docs/dot.example.json) als UTF-8 unter `user://dot.json` speichern und das Spiel neu starten. Im Godot-Editor lässt sich der Benutzerdatenordner über das Projektmenü öffnen. Lokale Inhalte bleiben ausserhalb des Repositories. Nach Entfernen der Datei gelten beim nächsten Start wieder die Originaltexte.

Für M01/2 und M02/2 gibt es zusätzlich zum Dot-Paket je eine kurze Begrüssung in `dialog`. Erst die Wahl von `question` zählt als Kontakt und zeigt `reply` mit der Aussage aus `speakers`. Rückfragen und Schliessen vergeben keinen Kontakt. Die Begrüssungen lassen sich ebenfalls lokal austauschen.

- Unter `texts` verweist M01/2 auf den zweiten Schritt von M01. Die Zählung beginnt pro Mission bei 1. N02 und N03 haben je einen eigenen Eintrag.
- In N02 stehen unter `choices` und `replies` je zwei Texte für `gate` und `line`. Die Schlüssel unter `answers` heissen `one` und `two`. `retry` erklärt die zweite Chance, `return` den Rückweg, `debrief` die Rückfrage. Die Namen der Ziele, die Anzahl Streifen und die Vergütung kommen aus dem Spiel.
- Nur vorhandene Textfelder überschreiben. `prompt` ist der Zieltext, `dialog` der Gesprächseinstieg. `question`, `reply` und `speakers` gehören zu den Gesprächen mit adult0 bis adult5. {npc} und {line} werden in den dafür vorgesehenen Feldern ersetzt.
- Bei `choices` bleibt links der gespeicherte Originalwert erhalten. Rechts steht der neue sichtbare Text. Antworten innerhalb eines Dialogs müssen unterscheidbar sein.
- Fehlende Ziele, unbekannte Schlüssel, leere Texte und unzulässige Werte verwerfen das gesamte lokale Paket. Die Konsole meldet den Fehler. Die eingebettete Fassung bleibt spielbar.

Neue Ereignistypen und zusätzliche Missionsschritte erfordern eine abgestimmte Erweiterung. `story_registry.gd` prüft die Reihenfolge gegen den Vertrag von summer_v2, da die Spielstände absolute Schrittpositionen und die Weltlogik feste Schwellen verwenden. Die Spielmechanik bleibt in summer.gd und den gemeinsamen Systemen. Die bestehende Exportregel für world/*.json nimmt das Register mit.

## Tests im Repository-Stamm

Nach Import mit Godot 4.8 unter Linux jeweils ein leeres Datenverzeichnis verwenden.

```sh
python -m unittest discover -s tests -v
godot --headless --path game --editor --import --quit
for t in story_registry story_film chapter_one summer recovery route smoke; do
  XDG_DATA_HOME=$(mktemp -d) timeout 150 godot --headless --fixed-fps 60 --path game -s tests/$t.gd || exit 1
done
```

chapter_one simuliert Ziehen und Tasten über die Eingabehandler, löst Dialogbuttons aus und wartet auf die tatsächlichen Aktionsfenster. Es lädt die Szene über den gespeicherten Zustand neu. summer setzt Positionen, Timing und Tore gezielt für die vollständige Ablaufprüfung. Beide Tests ersetzen keinen Gerätetest.

Der Kapiteltest spielt beide Varianten ab demselben Speicherpunkt vor der Trikotwahl. Er vergleicht Gold/Stern/Zusammen und Blau/Raute/Alleine, lädt das Ergebnis jeweils zweimal und prüft Buchungen sowie die Prämie am Folgetag. Alte Tagesprämien mit der Endung „Tag 1.0“ zählen wie „Tag 1“. Vorhandene Buchungstexte bleiben erhalten.
