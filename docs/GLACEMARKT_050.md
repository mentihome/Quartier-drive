# Glace aus dem Quartier

[Erste Fahrt 46b6566](https://github.com/mentihome/Quartier-drive/commit/46b656694ea67168c9269a24ec37d1b821fbfd30) · [Fahrt und Übergabe ee3765c](https://github.com/mentihome/Quartier-drive/commit/ee3765cc00216387b4021d7627aa5f19fa267a99) · Godot 4.8 stable · PR #21

[Spielvideo mit Originalton · 1:34,8 min](review/ice-050/Glace-ee3765c.mp4)

Godot MovieWriter hat das Spiel von `ee3765c` ohne Sprung vom ersten Schieben bis zur Anzeige von 109 QF aufgenommen. Die Teststeuerung gibt Bewegungen und Bestellungen ein. Das Spiel simuliert die Fahrt, die Warteschlange und die Übergaben. Für die kleinere Vorschau wurden die 1422 Spielbilder von 1280 × 720 auf 768 × 432 skaliert und der Stereo-Spielton um 14 dB angehoben. Ausgelassen wurden die letzten 24 einfarbigen Bilder beim Beenden. Die festen 15 Bilder pro Sekunde sind die Zeitbasis der Aufnahme. Die Geschwindigkeit auf einem Handy oder PC ist hieraus nicht ablesbar.

## Von der Haustür zum ersten Verkauf

1. Tagsüber im normalen Spiel dem rosa Punkt folgen. Dort steht der bestehende Wagen am Haus. Die Hauptmission behält ihren gelben Marker.
2. Beim Griff auf den rosa Ring treten. Mit **T** oder der Taste unten anfassen. Mit **W** oder dem linken Touchbereich vorwärts schieben. Die Route führt über den Quartierweg. Der Wagen lenkt selbst. Ohne Vorwärtseingabe kommt er zur Ruhe. Mit **T** loslassen, um wegzugehen. Ein anderer Erwachsener kann die Fahrt übernehmen.
3. Nach der letzten Kurve steht der Wagen am Marktplatz. Vom Griff zur rosa Markierung vor der Theke gehen. Mit **T** oder der eingeblendeten Taste den ersten Vorrat für 3 QF kaufen. Drei Portionen gehören jetzt der aktuellen Spielfigur. Bei einem Wechsel kann nur diese Figur ihren Vorrat verkaufen.
4. Auf die Bestellung warten und die verlangte Sorte mit **1**, **2**, **3** oder über die passende Schaltfläche wählen. Die Hand führt die Waffel zum Gast. Pro Übergabe gibt es 4 QF. Ein falscher Versuch kostet nichts. Die nächste Person wartet hinter dem ersten Gast.
5. Nach dem dritten Gast kann der Stand frühestens am nächsten Spieltag erneut öffnen. Die Anzeige im Inventar nennt die zuständige Person und den Restbestand. Die Einkäufe und Verkäufe stehen in der persönlichen Kasse.

## Drei Vergleiche in Godot 4.8

Die [Auslage](review/ice-050/Auslage-394b051.mp4) wechselt nach 9,87 Sekunden von 7c32623 zu 394b051. Beide Verkäufe beginnen mit einer Portion und 105 QF und enden bei 109 QF. Früher blieben alle fünf Schalen gefüllt. Jetzt leert sich die Vitrine mit jedem Verkauf.

Das [Video zu M16](review/ice-050/M16-394b051.mp4) zeigt ab 10,13 Sekunden den neuen Weg. Beide Aufnahmen beginnen mit demselben gespeicherten Fest im Regen. In der zweiten Hälfte folgt die Kamera der Übergabe. Der Club hat danach 357 statt 352 QF.

| Ausgangslage | Nach der Änderung |
| --- | --- |
| ![Blick an der Bestellung vorbei](review/ice-050/Blick-Vorher.jpg) | ![Die Figur wendet sich dem Gast zu](review/ice-050/Blick-Nachher.jpg) |
| ![Alle Sorten trotz leerem Vorrat](review/ice-050/Auslage-Vorher.jpg) | ![Nach dem letzten Verkauf ist der Wagen leer](review/ice-050/Auslage-Nachher.jpg) |
| ![M16 mit Zeitleiste](review/ice-050/M16-Vorher.jpg) | ![Übergabe an den Festgast](review/ice-050/M16-Nachher.jpg) |

Die erste Bildzeile stammt aus dem lokalen Kameratest vor dem Commit. Die beiden anderen Zeilen zeigen Bilder aus den verglichenen Revisionen. Die Filme laufen jeweils zuerst mit dem alten und dann mit dem neuen Spielcode, mit bytegleichen fiktiven Startdaten pro Paar. Der Godot MovieWriter zeichnete die normale Hauptszene mit automatisierter Eingabe bei festen 15 Bildern pro Sekunde auf. Die Vorschau verwendet 768 × 432 Pixel und den Spielton mit 13 dB Verstärkung. Entfernt wurden jeweils die 24 Schlussbilder beim Herunterfahren. Die Bildrate ist hier vorgegeben.

## Was am zweiten Verkaufstag wechselt

Der Wagen enthält fünf bereits modellierte Sorten. Pro Einkauf gibt es drei Portionen. Am ersten Verkaufstag stehen Vanille, Erdbeere und Pistazie zur Auswahl. In der zweiten Charge gibt es Schoggi, Himbeere und Vanille. An den nächsten Tagen wechseln die Schalen und Bestellungen weiter. Auch nach einem Blick ins Menü oder einem Rollenwechsel bleibt die nächste Bestellung gleich. Die Kombination ergibt sich aus der gespeicherten Charge und der Anzahl verkaufter Portionen.

Sobald die Waffel sichtbar ist, verschwindet die Portion aus der Vitrine. Bei einem Abbruch oder einem fehlgeschlagenen Schreibzugriff erscheint sie wieder. Erst nach der erfolgreichen Übergabe belastet die Bestellung den gespeicherten Bestand. Der Verkauf erhöht das persönliche Guthaben um 4 QF. Die Figur wendet sich beim Warten dem ankommenden Gast zu. Sobald man losläuft, bestimmt die eigene Bewegung die Richtung.

## Die Einladung am Fest in M16

Nach der Torte richtet sich das Ziel nach dem Standort des Wagens.

- Am Haus bleibt die bisherige Aufgabe zum Portionieren mit der Aktionstaste verfügbar.
- Ist der Wagen bereits am Markt angedockt, führt der rosa Ring zur Bedienposition. Ein Festgast kommt auch bei leerer Auslage. Die Einladung gilt unabhängig davon, wem die angefangene Charge gehört. Bei der Bestellung die passende Sorte wählen. Der Gast nimmt die Waffel bei der Übergabe entgegen. Danach geht die Geschichte mit der Tanzfläche in M17 weiter.
- Eine falsche Sorte lässt sich korrigieren. Nach einem Menüabbruch kommt der Gast erneut. Die Einladung kostet den Erwachsenen nichts und erwirtschaftet keinen persönlichen Umsatz. Mit Abschluss bleiben die bisherigen Belohnungen erhalten. Die Tätigkeit bringt 3 Ruf und Übung, M16 zusätzlich 10 Ruf und 5 QF für den Club.
- Beim Wechsel zum Tagesverkauf erscheint wieder genau der persönliche Bestand von vor der Einladung. Die Tests starten sowohl mit dem ausverkauften Wagen als auch mit einer einzelnen Restportion.

Die zusätzlichen Kampagnenläufe in [market_story.gd](../game/tests/market_story.gd) verwenden die Routen aus [campaign_walk.gd](../game/tests/campaign_walk.gd). Sie beginnen mit Kopien des letzten Verkaufs und seiner Sicherung. Jeder Durchlauf umfasst die falsche Antwort, Menüabbruch, Schreibfehler, Wiederholung, Laden in M17 und anschliessend den Weg durch das Fest, das Turnier und die Nachtwache.

## Vorher und nachher im Spiel

| Erste Integration | Korrigierte Fahrt und Übergabe |
| --- | --- |
| ![Wagen auf der Grünfläche neben den Lampen](review/ice-050/Fahrt-Vorher.jpg) | ![Wagen auf dem befestigten Weg](review/ice-050/Fahrt-Nachher.jpg) |
| ![Verdeckte Übergabe und Schrittstellung](review/ice-050/Glace-Vorher.jpg) | ![Seitliche Sicht auf die Übergabe](review/ice-050/Glace-Nachher.jpg) |

Die Bilder stammen aus zwei lokalen Godot-Durchläufen während der Arbeit an 46b6566 und ee3765c. Beide zeigen dieselben Aktionen. Weg und Bildausschnitt ändern sich mit der Steuerung. Die frühere Kollisionsprobe übersah die dekorativen Lampen. Die neue Probe verwendet die zwölf Positionen aus dem Weltaufbau. Die Kamera zeigt das Schieben von der Seite und folgt der Übergabe an der Theke. Der Gast wartet, bis seine Schrittbewegung abgeklungen ist. Die Messung an den Handflächen erfasst die Punkte am Rig. Die Finger müssen noch individuell um Griff und Waffel greifen.

## Nachweise

| Aktion im Testprofil | Dauerhafter Zustand |
| --- | --- |
| M01 vor dem Einkauf | Rolle 0 hat 100 QF, Rolle 1 hat 100 QF, der Verein hat 250 QF |
| Pause nach gut 52 Metern und Neustart | Die Fahrt geht am gespeicherten Teilstück weiter |
| Erster Einkauf bei verweigertem Schreiben | 100 QF, kein Vorrat |
| Erste Charge kaufen, Taste wiederholen | 97 QF, drei Portionen, eine Buchung |
| Falsche Sorte, verweigerter Verkauf, Menü während der Übergabe | 97 QF, drei Portionen, kein Verkauf |
| Erdbeere übergeben | 101 QF, zwei Portionen |
| Kaltstart und Wechsel zu Rolle 1 | 100 QF für Rolle 1, kein Zugriff auf fremde Bestellungen |
| Mit Rolle 0 Pistazie und Vanille verkaufen | 105, dann 109 QF, ausverkauft |
| Neustart und Tageswechsel | 109 QF vor dem nächsten Einkauf, danach 106 QF. Ein alter Bon bleibt ungültig |

[ice_walk.gd](../game/tests/ice_walk.gd) läuft über [check_game.sh](../tools/check_game.sh) mit vier eigenen Godot-Prozessen und einem isolierten Speicherplatz. Die Prüfung umfasst beide Formen der Bedienung, simulierte Touch-Bewegung, Tasten, Klicks auf die Bildschirmsteuerung, Warteschlange, abgelehnte Doppelbuchungen und ungültige Spielstände. Ein fehlender Beleg oder eine Charge ohne vollständige Fahrt macht den Datensatz ungültig.

Die Strecke ist rund 106,34 m lang. An 2660 Positionen wurden die Körper der Figur und des Wagens gegen die Welt geprüft. Kein Treffer. Der geringste Abstand nach Abzug der Sicherheitsradien an den Leuchten war 0,72 m. Die rechnerische Prüfung von 70 416 nahen Positionen auf den fünf betroffenen Tagesrunden ergab keine Überschneidung. Sie deckt die getestete Lage und die üblichen Runden ab. Geänderte Gebäude, freie Gegenstände oder neue Wege müssen erneut geprüft werden.

Zwei zusätzliche lokale Testläufe mit der Steuerung aus `campaign_walk.gd` starteten nach dem Verkauf am Markt. In M16 war der Wagen am neuen Ort erreichbar. Beide Wege erreichten M27 mit je 27 einmaligen Zahlungen und danach N03 samt Neustart und Morgen. Der Turniersieg brachte 120 QF, die Platzierung 50 QF und die Rückgabe der Tasche je 45 QF. Die vier Glacebelege blieben bestehen. In einer weiteren lokalen Messung mit 60 Physikschritten pro Sekunde erreichten alle sechs Erwachsenen den Markt. Die grösste Abweichung zwischen den beiden berechneten Handflächen und ihren Griffzielen lag über 23 412 Einzelmessungen unter 0,017 mm. Diese Zusatzläufe sind separate Proben ausserhalb der CI.

## Weiter zum Quartierladen

Auf `ee3765c` konnte das Spiel nach einem fehlgeschlagenen Schreibzugriff den Kauf einer Grillschale oder von Laufschuhen als erfolgreich anzeigen. Seit `2ff7674` bleiben Kontostand, Beleg, Eigentum, Hände und Schuhzustand bei einem Schreibfehler unverändert. [shop_retry.gd](../game/tests/shop_retry.gd) führt denselben Spielstand direkt nach der zweiten Warenbestellung weiter. Die Figur geht zum Laden. Dort blockiert der Test die temporäre Datei vor vier einzelnen Aktionen und vergleicht Hauptdatei und Sicherung byteweise. Danach kauft Rolle 0 für 45 QF Schuhe und Rolle 1 für 80 QF die Schale. Ein weiterer Godot-Prozess prüft beide Rollen, 61 und 20 QF, sieben Buchungen, 250 QF im Verein und den unveränderten Stand von M01.

## Gemeinsame Daten für #8, #9 und #10

- Die Welt stellt das Fahrgestell, die Teile von `Fete.glb`, Beleuchtung und die bestehenden Anker `market/ice/home`, `market/ice/dock` und den Kundenweg. Die Reise ändert den bestehenden Standort `gelato`. Das bestehende Festziel in M16 folgt dem Wagen. Der Tagesverkauf löst die M16-Belohnung nicht aus. Bis ee3765c war das Portionieren an beiden Standorten gleich. Ab 394b051 bleibt die Zeitleiste nur am Haus.
- Die beiden Ziele am Griff sind (1,12 / 1,19 / ±0,23) m relativ zum Wagengestell. Die Räder haben 0,414 m Aussenradius und eine Spurweite von 1,02 m. Das Material für die Speichen erwartet die Radgeometrie von `CartSteel`. Ersatzmodelle mit separaten Rädern benötigen eigene Drehpunkte.
- Der optionale Eintrag `summer.ice` enthält `route` in Zehntausendsteln des Wegs, `seller` als Rollennummer oder −1, `batch` als laufende Charge, `sold` als Anzahl verkaufter Portionen und `last` als letzten Geschäftstag. Der Umsatz geht ausschliesslich ins bestehende Buch mit `ice/Charge/0` für den Einkauf und den Nummern 1 bis 3 für Verkäufe. Geprüft wird auch die Anzahl der Belege in früheren Chargen. Alte Profile ohne Glace-Daten starten mit dem Wagen am Haus.
- Der Wagen speichert nach jeweils rund 5,3 m sowie beim Loslassen und im Menü. Bei einem erzwungenen Prozessabbruch kann das letzte Teilstück fehlen. Beim Servieren wird erst nach der Übergabe gebucht.
- Offene Punkte sind frei gelenkte Fahrten, weitere Kundenfolgen, animierte einzelne Finger, dynamische Nachfrage, freigegebene Sprachaufnahmen, Test auf echter Hardware und der visuelle Vergleich mit dem privaten Zielbild. Alle hier verwendeten Personen sind fiktiv.

## Aufnahme wiederholen

Die Befehle setzen ein importiertes Projekt und ausschliesslich die öffentlichen Rollen voraus. `prepare` läuft vom Spielstart zum Griff. `film` übernimmt dort und spielt die Fahrt und den Verkauf ohne weiteren Neustart. `check` lädt die Einnahmen und prüft die nächste Charge.

```bash
export XDG_DATA_HOME=$(mktemp -d)
mkdir -p "$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS"
touch "$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS/ice-test"
ICE_STAGE=prepare godot --headless --path game -s tests/ice_walk.gd --fixed-fps 15
ICE_STAGE=film godot --path game -s tests/ice_walk.gd --fixed-fps 15 \
  --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility \
  --disable-vsync --write-movie "$XDG_DATA_HOME/glace.avi"
ICE_STAGE=check godot --headless --path game -s tests/ice_walk.gd --fixed-fps 15
```
