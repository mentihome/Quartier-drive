# Die Pokalsuche und der Grillabend

Im gemeinsamen Projekt `game/` führen die drei Antworten beim Pokalfund zu unterschiedlichen Angeboten bei M11. Die öffentliche Fassung nutzt den gemeinsamen Kader von #9 und den Festplatz von #10. Referenzstand vor der Änderung ist [02c91c6](https://github.com/mentihome/Quartier-drive/commit/02c91c6). [PR #21](https://github.com/mentihome/Quartier-drive/pull/21) ordnet Builds und Aufnahmeprotokolle dem jeweils geprüften Commit zu.

## Spielen

An der zweiten Baumgruppe den Pokal finden. Die Kapitänin greift erst nach den Henkeln und hebt ihn anschliessend an. C06 zeigt die gewählte Figur und die Antwort der Kapitänin. Der Fortschritt ist bereits vor dem Film gespeichert. Nach Abbruch, Neustart oder Figurenwechsel geht es beim gemeinsamen Grill am Festbaum weiter.

| Entscheidung in M10 | Wirkung in M11 |
| --- | --- |
| Versöhnen | Die Kapitänin wendet das Poulet, sobald die erste Seite fertig ist. |
| Rätselduell | Wer den Gegenstand aus dem Schuppen erkennt, erhält 6 QF zusätzlich für den Club. Auch eine falsche Antwort führt zum Essen. |
| Gegenstreich | Eine Kühlplatte lässt nach der Bräunung 4,25 statt 2,5 Sekunden Zeit. |

A, S und D oder die drei Schaltflächen bedienen jeweils einen Spiess. Eigene Startzeiten helfen beim Koordinieren. Bei Gold die erste Seite wenden und nach der zweiten servieren. Bei zu frühem Druck bleibt das Essen auf dem Rost. Brennt ein Spiess an, braucht nur diese Portion einen neuen Versuch. Über Esc oder Abbrechen verlässt man den Grill ohne Buchung. Die drei Spiesse gehören zur laufenden Runde. Ein Neustart vor der Abrechnung beginnt den Grillabend von vorn.

## Clubkasse

Die folgenden Beträge sind vorläufige Spielwerte. Das Festmenü erfordert 12 QF verfügbares Clubguthaben und bringt 3 × 12 QF ein. Der Quartiervorrat ist kostenlos und bringt 3 × 6 QF. Dazu kommen 1 QF pro Portion ohne Fehlversuch und der mögliche Rätselbonus. Die übliche Missionsprämie von 5 QF wird separat verbucht. Im Auftragsbuch zeigt «Verein und Spuren» den Nettoerlös und «Kasse und Buchungen» die Einzelposten.

Die neue Logik verwendet die vorhandenen V2-Felder für `choices`, `rewarded`, `ledger`, `unity` und die Fähigkeiten. Es gibt weiterhin 47 Schritte. Bereits abgeschlossene Grillabende erhalten keine rückwirkende Buchung. Der freie Grill ausserhalb der Mission und die mobile Grillschale behalten die frühere Übung. In M11 führt die Schale zum Grill am Festbaum.

## Prüfwege

- `field_story.gd` prüft beide Handziele bis zum Anheben. Beim öffentlichen Rig muss die Handfläche ab Sekunde 1,55 innerhalb von 5,5 cm vom äusseren Henkelpunkt bleiben. Das ist eine räumliche Toleranz, keine Abnahme der Fingeranimation.
- `grill_choices.gd` lädt vier Mal den Weg vom Fund bis zur erneuten Kontrolle der Clubkasse. Er prüft Abbrechen, frühe Eingabe, einen verbrannten Spiess, kleine Kasse, alternative Antworten und einmalige Buchungen. Die erwarteten Nettoerlöse vor der Missionsprämie sind 27, 20, 21 und 33 QF.
- `campaign_walk.gd` kommt über die Spielsteuerung von M01 zum Grill und bedient die Spiesse per Tasteneingabe. Der Durchlauf geht nach der Abrechnung bis M27 und N03 weiter.
- `grill_reel.gd` startet mit vorbereitetem M11 und der Wahl Rätselduell. Der Treiber bedient die Schaltflächen, prüft den gespeicherten Nettoerlös von 33 QF und endet mit der Rückgabe der Steuerung in M12. Nach einem Import von Godot 4.8 in einem öffentlichen Checkout lässt sich die Aufnahme über `xvfb-run -a bash tools/record_derby.sh /tmp/neighbors-festival Festival` mit einem freien Zielverzeichnis wiederholen. Die 15 Bilder pro Spielsekunde sind das Aufnahmetempo.

Offen bleiben manuelle Tests auf Touch-Hardware, der genaue Fingerkontakt bei weiteren Rigs, sichtbare Gäste beim Essen und das eigenständige Sammeln der Zutaten. Die Auswahl beeinflusst Dialog, Hilfe und Clubkonto. Der spätere Bühnenbau besteht weiterhin aus einer Grössenwahl.
