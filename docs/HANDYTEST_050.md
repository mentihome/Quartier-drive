# NEIGHBORS 0.5.0 · Nach dem ersten Handytest

## Im Spiel prüfen

1. Mit einem leeren Testplatz einsteigen. Nach dem Brief den ersten Nachbarn ansprechen. Das aktuelle Ziel erscheint nach einer Änderung sechs Sekunden lang. Das Auftragsbuch zeigt es jederzeit zusammen mit Guthaben, Clubkasse, Ruf und Pokalen.
2. Von einem Nachbarn weggehen und zurückkommen. Die Aktion erscheint in Reichweite. Menü bleibt rechts. Der Hinweis zur Bewegungssteuerung wird ausgeblendet. Die Kartenquellen bleiben sichtbar. Unter Einstellungen lässt sich die ausführliche Anzeige dauerhaft einschalten.
3. Eine Antwort geben. Unter Aufträge → Kasse und Buchungen → Jetzt speichern kann der Fortschritt direkt gespeichert werden. In einer Probe bleibt das Speichern gesperrt.
4. Android-Zurück schliesst zuerst das Gespräch. Beim nächsten Mal öffnet sich die Pause. Dort führt Zurück zur Bestätigung. Abbrechen muss in die Pause zurückführen. Mit «Speichern & Beenden» das Spiel verlassen und neu starten.
5. Denselben Platz fortsetzen. Erhalten bleiben der Kontakt, die Figur und das aktuelle Ziel. Den zweiten Kontakt treffen und den nächsten Auftrag starten. Die anderen Plätze dürfen sich nicht ändern.

## Isolierte Prüfungen

- `tools/check_game.sh` startet `exit_flow.gd` zweimal im selben temporären Profil. Der erste Prozess prüft Abbruch und eine absichtlich blockierte temporäre Datei. Der zweite liest den Stand vor dem Weiterspielen und vergleicht die Sicherung. Nur eigens markierte Wegwerfprofile verwenden.
- `compact_hud.gd` prüft drei simulierte sichere Anzeigebereiche, den Wechsel der Aktion, eine M01-Antwort, das Auftragsbuch und den Neustart mit gespeicherter Anzeige. Mit `lighting.gd` bleibt die Beschriftung im ausführlichen Modus abgedeckt.
- Der Windows-Test benutzt den Godot-Editor ohne Bildausgabe. Der Test der exportierten EXE ist separat. Der Android-Upgradeablauf nutzt einen isolierten Emulator mit synthetischem 0.4.0-Profil. Die Prüfung am Telefon erfordert dieselbe Paketkennung und Signatur wie die installierte Fassung. Bei einer Signaturabweichung die bestehende Installation erhalten.
- Weder synthetische Aussparungen noch Emulatorbilder belegen die Darstellung auf einem konkreten Handy. Für die Geräteabnahme Modell, Android-Version, Build, Anzeigeformat, Bildrate bei Bewegung und Ergebnis des Kaltstarts dokumentieren.

## Hindernisse am Festplatz

Der Ausgangsstand `0bac8e6` liess die Figur bei 18 von 34 Anläufen durch ein sichtbares Objekt laufen. Der Test stellt die Figur für jeden Versuch an den Anfang der Strecke. Dann bewegen echte Godot-Eingabeereignisse den Spieler mit Umschalt + W oder einer Touch-Bewegung. Das sind automatisierte Eingaben, keine Messungen an einer Handytastatur. Prüfkriterien sind Anlaufgeschwindigkeit, Weg, Abstand und die Kontaktnormale des Spielerkörpers.

| Gegenstand | Testumfang |
| --- | --- |
| Festmöbel und Trampolin | Drei Tischgruppen, Hängesessel, Feuerschale und Sprungnetz |
| Garten und Festplatz | Ein Holzgeländer am Feld, eine dichte Heckenreihe, eine kleinere Eiche und der bisherige Festbaum |
| Wege und Gebäude | Glacewagen, Bühnenseiten, Garage und vier Hausfronten, bei Haus 3 an der sichtbaren Tür |
| Zufahrt und Vorplätze | Hecke an der Garage, Gartenhecke, seitliche Hecke und drei Vordachstützen |

In `game/tests/obstacles.gd` wechseln die Anläufe bei freistehenden Objekten die Seite. Bei den Gebäuden kommen beide Versuche von aussen. Die Bühnentreppe und die Rampe bleiben begehbar. Die Torte wird an der Bank von der Wegseite bedient. Die zwei neuen Heckenreihen halten den Durchgang am Weg zum Festbaum frei. Der Test prüft zusätzlich die zwölf Rundwege an je 96 Punkten. Das erfasst weder jede Pflanze noch alle Sonderwege bei Festen und Aufträgen.

### Haus 3 und Zufahrt

Der Test für die 23 Anläufe läuft jeweils mit Tastatur und Touch. Zusätzlich prüft `game/tests/garden_access.gd` die Vorderkante des Beets und die Hecke an der Zufahrt mit beiden Eingabearten. Die folgende Messung verwendet die Hauptszene, identische Startpunkte und 30 Physikschritte pro Sekunde. Ein negatives Vorzeichen bedeutet, dass die Figur über die Kante hinauslief.

| Kleinster Abstand vom Figurenmittelpunkt | 7c360ca Sprint | 7c360ca Touch | Mit 035f91a Sprint | Mit 035f91a Touch |
| --- | ---: | ---: | ---: | ---: |
| Beet | −0,93 m | −0,93 m | 0,39 m | 0,39 m |
| Hecke | −4,92 m | −2,57 m | 0,41 m | 0,41 m |

Auf dem Handy mit einer Testfigur vom Wäscheplatz zur alten Werkstattmarkierung gehen und durch die Zufahrt Richtung Baum laufen. Die Heckenachsen enden vier Meter voneinander entfernt. Der für die Spielfigur freie Raum ist wegen der Radien von Hecke und Figur schmaler. In M08 beide Hinweisgeber ansprechen und zur Strasse zurückkehren. Ausserdem die Werkstatt sowohl an der Holzfront als auch über den bisherigen Zugang betreten und wieder verlassen.

`game/tests/obstacle_save.gd` lädt sieben Teststände am Tisch, im Netz, am Zaun, an drei Hecken und im Beet. Beim Beet schliesst die Suche zusätzlich Kandidaten innerhalb des Gebäudegrundrisses aus. Die hohle Wand allein würde eine Platzierung hinter der Fassade erlauben. Die Suche nach einer freien Stelle betrifft nur Aussenpositionen, die mit der neuen Geometrie kollidieren. Die Prüfung vergleicht Original und Sicherung vor dem Fortsetzen byteweise sowie Schritt und alle sechs Konten. Die Tests laufen über `tools/check_game.sh`. Für eine lokale Aufnahme nur mit fiktiven Figuren und leerem Profil `NEIGHBORS_OBSTACLES` auf ein neues, leeres Verzeichnis setzen und Godot mit `--path game --fixed-fps 15 -s tests/obstacles.gd -- --tour-play --festival-zone` starten.

## Offene Spielarbeit aus #8

Weitere Kollisionen mit echten Eingaben, längere verzweigte Gespräche, freigegebene Stimmen, räumliche Geräusche und Ballkontrolle im 3 gegen 3. Glaceverkauf, Rasenpflege, Laubblasen, Autowäsche, Wäsche und der steuerbare Scooter-Parcours sind eigene Arbeiten. Der neue Picknickkorb gehört zur bisherigen Picknickaktion. Er enthält keine Wäsche.


### Getrennte Fortschritte

Bei künftigen Hilfsdiensten wie Wäsche, Strassenreinigung, gegenseitiger Gartenpflege und Abfalltransport zählt Sympathie pro Rolle und Haushalt. Bei Gemeinschaftsaufgaben steigt zusätzlich die Quartier-Sympathie. Verkäufe, vereinbarte bezahlte Aufträge und Turnierpreise werden separat in QF verbucht. Die bisherigen Storyzahlungen bleiben bestehen. Das Scooter-Training hat einen eigenen Fortschritt. Die Abnahme der neuen Dienste verlangt zwei abgeschlossene Hilfsdienste ohne QF, einen tatsächlichen Verkauf und einen Kaltstart mit unveränderten Salden. Die Umsetzung ist offen.
