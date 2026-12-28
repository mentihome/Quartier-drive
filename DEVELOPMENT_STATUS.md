# NEIGHBORS 0.5.0 · Stand der Integration

## Aktueller Kandidat [#21](https://github.com/mentihome/Quartier-drive/pull/21)

Auf #17 (15ec046) mit #18 (9e7b463), #19 (e18acb2) und #20 (2a4171e). Der Branch enthält alle vier Entwicklungsstände. Kein erneuter Einzelmerge. Release #6 und echte Zielgeräte bleiben offen. Die Versionskennung bleibt innerhalb des Meilensteins 0.5.0 gleich.

- **8d2c530** – [Auswahl, Filme und Prüflauf](docs/review/cast-050/README.md) mit neu kompilierten Figuren, Gärten und Garagen. Die [isolierte PC-Strecke](docs/PC_TEST.md) läuft ab M06. Die CI erstellt SHA-bezeichnete Windows- und Android-Artefakte samt Manifest. Für Gerätefreigaben fehlen GPU- und Android-Hardwaretests.
- **Welt** – Das gemeinsame Feld liegt jetzt bei (−45, −10) gegenüber Haus 3. Anstelle von zwei Quartierfeldern verwenden Training, Einzelspiel und Derby dieselbe Wiese. Alle 1 305 Bodenproben des halben Meterrasters ergaben im lokalen Test eine Höhendifferenz unter 2 mm. Abseits der Spielfläche sind Abhang, Wege und Vegetation weiter zu prüfen.
- **Spielstände** – Alte V2-Daten ohne `ground_revision` werden im Geländeabschnitt beim Laden auf den neuen Boden gesetzt. Die horizontalen Positionen bleiben erhalten. Die Figuren- und Missions-IDs bleiben gleich. Ein Match speichert die ursprüngliche Figur und den Einstieg. Ein laufendes Match und eine Filmposition werden beim Laden nicht fortgesetzt.
- **Figuren** – Das Spiel enthält 12 fiktive Körper und drei Gegner aus dem [generischen Build](game/cast/README.md). Erwachsene und Rollstuhlrolle verwenden mittlere Detailstufe, die übrigen Kinder reduzierte Geometrie. Eigene Atelierprofile bleiben lokal. Gesichtsausdruck, Haar, Hand- und Fusskontakte sowie Ladezeit brauchen weitere Arbeit.
- **Testwege** – `bash tools/check_game.sh` startet 19 Godot-Tests. Der durchgängige Test `campaign_walk.gd` startet ein neues Spiel, lädt in der Garage neu und erreicht über M01–M10 einen gespeicherten Stand bei M11. Er setzt keinen Missionsschritt und kein Spielergebnis vorab. Der Derbytest `derby_reel.gd` startet mit einem synthetischen M06-Stand. Er führt die Figur vom Festbaum an der Bühne vorbei zum Feld, wählt den Anpfiff, passt mit automatischem Spielerwechsel, erzielt über Richtung und Aktion drei Tore und kehrt nach C04 bei M07 zum Baum zurück. `field_story.gd` setzt für das Remis die Restzeit und ruft einzelne Ereignisse direkt auf. Die dortige M07–M10-Prüfung deckt Logik und Speicherzustand ab. M05 ist ein Lauf. M11–M27 enthalten weiterhin vereinfachte Schritte. Die Freigabe erfordert einen manuellen Durchlauf.
- **Nachweise** – Der [Bildvergleich und das Video](docs/review/field-050/README.md) zeigen die gemeinsame Spielwelt und den Derbyweg. Der [PR-Bericht](https://github.com/mentihome/Quartier-drive/pull/21) ordnet Tests, Bildschirmaufnahmen, APK und offene Punkte den Commits zu. Der Renderer läuft lokal mit Mesa llvmpipe. Die Videozeit basiert auf 15 festen Bildern pro Sekunde. Für eine Aufnahme mit den öffentlichen Figuren auf Linux nach dem Godot-Import `xvfb-run -a bash tools/record_derby.sh /tmp/neighbors-derby` mit einem freien Zielordner verwenden. Die elf Filmstandbilder stammen aus separat aufgerufenen Szenen.
- **Export** – Android bleibt ein ARM64-Debugbuild. Die Presets Linux und Windows erzeugen x86-64-Dateien mit eingebetteten Spieldaten. Laufzeitprüfungen, Unterschrift und Updatefähigkeit müssen jeweils für den konkreten Build nachgewiesen werden.

## Archiv zu #17


[PR #17](https://github.com/mentihome/Quartier-drive/pull/17) führt die Arbeiten aus #7, #14, #15 und #16 im Projekt `game/` zusammen. Die Prüfbasis ist [084b641](https://github.com/mentihome/Quartier-drive/commit/084b641bcfe91c87e52d806b0929c0bdbef3e341). Übernahme nach `integration/0.5.0` steht aus. #6 bleibt Release-Entwurf.

## Spielbarer Umfang

- Kapitel 1 führt über Intro, Brief, Gespräche, Ball, Garage und Trikotkiste zur Vereinsgründung, zum Platzbau und zur Übergabe ins Training. Das Menü startet C00 beim ersten Spiel. C03 beginnt nach dem Speichern der gebauten Tore. Bei Neustart geht es am gespeicherten Spielziel weiter. Ein unterbrochener Film startet nicht mitten in der Szene.
- M04 nutzt die bestehende Fussballarena für Pass zum Mitspieler, Ballführung durch drei Tore und Torschuss. E oder Aktion führt den Pass bzw. Schuss aus. Bewegungsrichtung und Ballkontakt bestimmen das Ergebnis. Nach einem Fehlversuch beginnt die Übung erneut. Menü bricht ab. Bereits abgeschlossene Übungen bleiben gespeichert.
- Auf dem Platz gibt es weiterhin Einzelspiel und Turnier sowie ein einfaches 3 gegen 3. Q spielt zum ballnächsten Mitspieler, bei Annahme folgt die Steuerung dem Empfänger. Tab wechselt zum ballnächsten Mitspieler. E schiesst, Umschalt sprintet. Touch nutzt die entsprechenden Knöpfe. Für Speichern und Rückkehr gilt die ursprüngliche Figur. Ein begonnenes Match wird beim Laden nicht fortgesetzt.
- M05 misst die Zeit zwischen den drei bestätigten Kontrollpunkten. M06 speichert den Kontakt zu den Tal-Kickern bei Sieg oder Niederlage. Zeit und Kontakt erscheinen im Auftragsbuch. Die einmaligen Prämien von 10 QF für den Parcours und 25 QF für den ersten gewonnenen Story-Derbylauf sind vorläufige Spielwerte. Eine spätere Revanche zahlt kein zweites Mal.
- [Prüfbericht, Video und Bilder](docs/review/integration-050/README.md) unterscheiden direkte Steuerung, simulierte Ereignisse und offene Geräteprüfungen.

## Speichervertrag

Die Kampagne liest ausschliesslich `summer.step`. Die frühere Nummer `mission` gehört zur separaten Sommerfest-Hilfsreihe. Beispielsweise bedeutet 5 dort Turnier, keinesfalls M05. Ein V1-Spiel übernimmt diese Reihe, Ruf, Fähigkeiten, Nebenaufträge und Ergebnisse. Mangels äquivalenter Kampagnenziele beginnt seine Sommergeschichte bei M01. Ein Legacy-Turnier schaltet weder M04 noch die Tore der Kampagne frei.

Die Reihenfolge beim Laden ist `user://summer_v2.json`, gültige `.bak`, V1 im aktuellen Verzeichnis und auf Desktop zusätzlich `Quartier Drive/neighbors_story_v1.json` im benachbarten alten Profil. Beim nächsten bestätigten Speichern entsteht V2. Das alte Verzeichnis bleibt unverändert. Eine defekte Hauptdatei wird vor dem Ersetzen unter `.corrupt-…` gesichert. Bei fehlgeschlagenem Schreiben erscheint keine Erfolgsmeldung. Übernommene Profile und Modelle bleiben lokal. Für bestehende Ateliers gelten die [Zuordnungsschritte](docs/CHARACTERS.md). Es gibt keinen automatischen Import persönlicher Modelle.

## Offen

M05 ist ein Lauf mit Kontrollpunkten. Trottinett, Fairplay-Wertung und eine wiederholbare Bestzeitenjagd stehen aus. Beim Derby fehlen C04, Remis und ausgefeilte Gegnerstrategien. Die Anschlussmissionen M07–M27 und N03 haben weiterhin vereinfachte Abschnitte. Mehrere Aktivitäten verwenden den Timing-Balken. Private Rollen und Musik sind nicht enthalten. Sicht durch Baumkronen, Handkontakte, Übergänge der Figurenanimation, HUD auf kleinen Displays, Hardware-FPS und der echte Android-Updatepfad benötigen weitere Prüfung.
