# Äpfel verkaufen im normalen Spiel

## Vom Garten zur Kasse

1. Im Hauptmenü eine erwachsene Figur wählen und normal fortsetzen. Bereits während M01 ist der Markt freiwillig zugänglich. Die rote Frucht auf der Karte zeigt den eigenen Garten. Das gelbe Missionsziel bleibt erhalten. Unter **Aufträge → Inventar und Ausrüstung** stehen Garten, Korbplatz und Menge.
2. Tagsüber mit freien Händen zu einem reifen Apfel gehen. Am ersten Haus auf die Platten neben dem Korb treten. Mit **H** oder der eingeblendeten Taste pflücken. Zum Abbrechen vor dem Ende der Bewegung weggehen. Für weiter aussen hängende Äpfel an den entsprechenden Ast herantreten.
3. Nach sechs Äpfeln den Korb am Baum aufnehmen. Die Karte führt zum gestreiften Stand «Gartenäpfel» beim Parkplatz. An der rechten Ecke abstellen. Wer umkehrt, kann den vollen Korb wieder am Baum abstellen. Mit dem Korb in den Händen bleiben Rollenwechsel und andere Gegenstandsaktionen gesperrt.
4. Seitlich neben dem Verkaufstisch stehen und die Kundenspur frei lassen. Die Person kommt vom Parkplatz, bleibt zum Bestellen stehen und erhält nach Tastendruck die tatsächlich bestellte Menge. Der Verkauf erscheint in **Aufträge → Kasse und Buchungen**. Die Kundschaft läuft mit dem Einkauf weiter. Am Abend pausiert der Verkauf.
5. Den leeren Korb zum eigenen Baum zurücktragen und abstellen. Jetzt kann die nächste Ernte beginnen. Während ein Korb am Stand steht, kann nur dessen Besitzer die Runde abschliessen. Bei einem Wechsel zum Besitzer zurückkehren.

## Regeln und Speicherstand

- Es gibt acht Gärten und je 18 Früchte. Die sechs fiktiven Erwachsenen nutzen in Listenreihenfolge 01a, 02a, 03a, 04a, 01b und 02b. 03b und 04b sind reserviert. Die Zuordnung ist eine vorläufige Spielregel. Erlaubnisse für fremde Ernten fehlen.
- Eine am ersten Tag gepflückte Frucht wächst am zweiten Tag sichtbar nach und ist ab dem dritten Tag wieder reif. Massgeblich ist der Spieltag. Die bereits vorhandene Nachtwache und ihr frühester Freischaltzeitpunkt bleiben unverändert.
- Als erste Preisregel gelten zwei QF pro Apfel und Bestellungen über einen, zwei und drei Äpfel. Das ergibt 12 persönliche QF für sechs Äpfel. Es gibt keine automatische Verkaufsprämie. Die drei Gäste laufen im Regen langsamer.
- In vorhandenen V2-Spielständen darf `summer.orchard` fehlen. Pro Garten werden Pflücktage, Menge, Korbplatz, Korbnummer und Anzahl bedienter Gäste gespeichert. Die Bestellkennung `apple/{Garten}/{Korbnummer}/{Kunde}` läuft über die vorhandene Buchhaltung. Bei einem fehlgeschlagenen Schreibvorgang werden Vorrat, Guthaben, Kennung und Buchung zurückgesetzt. Nach dem Laden kommt der nächste unbezahlte Gast neu zum Stand.
- Die Probe `--tour-play --market-zone` kann beliebige Bäume demonstrieren. Sie versetzt den Glacewagen und schreibt keine Spielstände. Im normalen Spiel steht der Wagen zunächst am Haus. Mit der [Glacefahrt](GLACEMARKT_050.md) kann die Figur ihn zum Markt schieben. Es gibt keine Musikdatei in dieser Änderung. Der Kontaktton stammt aus dem gemeinsamen Gartenmodell.

## Prüfung in Godot 4.8

`tools/check_game.sh` enthält die zwei bestehenden Proben und fünf getrennte Spielstarts für den Verkauf. `game/tests/orchard_sales.gd` verweigert den Start ausserhalb eines ausdrücklich markierten, separaten Datenverzeichnisses. Die fünf Phasen in dieser Reihenfolge mit demselben leeren Testprofil ausführen.

| Argument | Was kontrolliert wird |
| --- | --- |
| `--harvest` | Abbruch während des ersten Griffs, sechs Einzelgriffe, sichtbarer Korb, blockierter Wechsel |
| `--market` | Geladener Korb in den Händen, Weg zum Stand, kein Verkauf vor Ankunft, Pause bei der Übergabe, fehlgeschlagener Schreibzugriff, Neuversuch mit 102 QF |
| `--finish` | Wiederaufnahme bei fünf Äpfeln, zwei weitere Kunden, 106 und 112 QF, keine Doppelbuchung |
| `--second` | Leerer Standkorb nach Kaltstart, Rücktransport, Rollenwechsel, fremder Garten gesperrt, erste Frucht in 02a |
| `--restore` | Zweite Figur und beide Konten, unzulässige Daten, zwei gezielt vorgespulte Testtage und Nachwachsen |

Die Aufnahme mit `--continuous` nutzt einen eigenen frischen Spielstand, denselben Controller und dieselben Wege ohne Neustart. Die Teststeuerung sendet Touch- und Tastenereignisse und richtet die Kamera aus. Die Figur läuft ohne Positionssprung. Das ist eine automatisierte Spielsitzung. Abnahme auf realen Geräten, natürliche Fingerkontakte aller Rollen, Gespräche mit Gästen, Nachfrage über den ganzen Tag und Autowäsche bleiben offen. Die [Rasenhilfe](RASENHILFE_050.md) und der [Glaceverkauf](GLACEMARKT_050.md) sind inzwischen separat geprüft.
