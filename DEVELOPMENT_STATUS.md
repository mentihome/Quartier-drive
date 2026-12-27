# NEIGHBORS 0.5.0 · Stand der Integration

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
