# Von den Garagen zur Bühne

Im Titelmenü gibt es zwei Möglichkeiten, die bestehende Welt nach der Bandprobe zu erkunden. Die Proberunde verwendet einen eigenen temporären Zustand in derselben Hauptszene. Man beginnt um 18 Uhr mit einer gebauten Bühne und einem freigespielten Platz auf der Setlist. Das ist ein vorbereiteter Stand für M15. Die Aufträge M01–M14 müssen im regulären Spiel weiterhin gespielt werden.

## Selber spielen

1. Figur auswählen und «Proberunde spielen» wählen. Am Eingang den schmalen Weg an den Häusern entlang gehen. Bei der Festwiese zum grossen Baum und dann nach rechts zum Platz gehen. Auf dem PC mit WASD laufen, mit Umschalt sprinten und mit gedrückter rechter Maustaste umsehen. Auf Touch links ziehen, rechts umsehen und für den Sprint die Schaltfläche verwenden.
2. Beim Fussballplatz «Aktion» oder E und «3 gegen 3» wählen. Zum Ball laufen. Mit Q passen, den Lauf des Empfängers übernehmen und mit E schiessen. Tab wechselt die Figur. Die entsprechenden Schaltflächen bleiben am Bildschirm verfügbar. Die Partie geht auf drei Tore.
3. Nach dem Handschlag mit «Weiter», E oder Esc die Ergebnisszene beenden und zurück zur Tanzfläche vor der Bühne gehen. Mit E oder «Aktion» die zweite Probe starten. Beim grünen Signal links oder rechts antippen, auf dem PC A oder D. Sechs von acht Treffern reichen. Die Reihenfolge ist ohne Ton spielbar.
4. Nach dem Duett C08 geht es mit der gewählten Figur in M16 weiter. «Menü» oder «Probe beenden» bringt dich zurück zum Titel. Deine reguläre Kampagne behält ihren Stand. Auch für einen abgebrochenen Versuch gibt es dort keine Buchung.

## Wiederholbare Route

«90 s ansehen» verwendet die erste öffentliche Erwachsenenfigur, drei Pässe mit Ballannahme, drei Torschüsse, den Handschlag mit Spielstand, acht Bühneneinsätze, C08 und den Weg von der Bühne zurück zum Quartierweg. Die Steuerung kommt nach dem Film zurück. Die letzten Meter prüfen die Bewegung vor dem Messdialog. Dort kannst du die Proberunde weiterspielen. Esc oder «Probe beenden» kehrt vorzeitig zum Titel zurück. Während der automatischen Runde ist die übrige Eingabe gesperrt.

Die feste Eingabe läuft über 5 400 Physikschritte bei 60 Hz nach einer Sekunde Vorlauf. Auf langsamen Rechnern kann dafür mehr als 90 Sekunden Echtzeit nötig sein. In der Kampagne gibt es keine Zeitvorgabe für diesen Weg. Die Begegnung auf dem Platz ist ein freies Match. Sie überspringt keine Turnier- oder Setlist-Voraussetzung.

| Abschnitt | Startzeit im lokalen Durchlauf, gerundet |
| --- | ---: |
| Garagen und Hausreihe | 0 s |
| Festplatz | 25 s |
| Anpfiff | 39 s |
| Ergebnis | 48 s |
| Probe | 57 s |
| C08 | 66 s |
| Kontrollrückgabe | 80 s |

## Prüfung am Gerät

Für einen Vergleich möglichst auf beiden Plattformen den automatischen Rundgang im Titelmenü verwenden. Der PC startet die Runde auf Hoch. Android verwendet Niedrig. Die Anzeige nennt Adapter, Renderer, interne Auflösung, Anzahl Bilder, p50, p95, p99 und Bilder über 100 ms. Die vollständigen Abschnitte stehen als `TOUR CONFIG` und `TOUR RESULT` im lokalen Godot-Protokoll. Uhrzeit, Wetter und Eingaben bleiben gleich. Ohne Änderung der Grafikstufe und ohne Hintergrundwechsel testen. Den Gerätenamen, die Treiberversion, den tatsächlichen Renderer und die Auflösung mitprotokollieren.

Für den PC gibt es ausserdem die Kommandozeile, hier am Beispiel des Windows-Testexports in PowerShell.

```powershell
$arguments = @("--resolution","1920x1080","--rendering-method","forward_plus","--disable-vsync","--log-file","tour.log","--","--tour","--expect","forward_plus")
$process = Start-Process -FilePath .\NEIGHBORS.exe -ArgumentList $arguments -Wait -PassThru
Select-String -Path tour.log -Pattern "TOUR ","ERROR:"
```

Der Kommandozeilenlauf endet nach dem letzten Abschnitt. Für eine zweite Prüfung mit GL Compatibility beide Werte von `forward_plus` zu `gl_compatibility` ändern. Es bleiben dieselben 60 Physikschritte pro Spielsekunde. Sie sagen nichts über die Zahl gerenderter Bilder aus. Der ältere Aufruf mit `--benchmark` behält seine kürzere Vergleichsstrecke bis C04 und M07.

## Nach dem freien 3 gegen 3

Vorher stand nach dem letzten Angriff für ein Bild noch der alte Spielstand über dem Ergebnisfenster. Das Fenster verdeckte den Grossteil des Platzes. Nun begrüsst die gewählte Figur den gegnerischen Captain am Mittelkreis. Die obere Zeile zeigt das Ergebnis und bei einem Sieg den tatsächlichen Rufgewinn. Die untere Zeile zeigt die Antwort. Das freie Spiel vergibt dafür kein Turniergeld. Die Szene bleibt bis zur Bestätigung stehen. Bei «90 s ansehen» erfolgt die Bestätigung nach 150 Physikschritten. Der normale Missionsfortschritt, die Belohnung von M06 und die Turnierauszahlungen benutzen weiter ihre bisherigen Wege.

```sh
export XDG_DATA_HOME=$(mktemp -d)
godot --headless --path game --fixed-fps 15 -s tests/friendly_result.gd --quit-after 12000
```

Der Test beginnt mit einem vorbereiteten Stand vor M15 am Fussballplatz. Die sechs Figuren spielen abwechselnd auf Sieg oder lassen die KI angreifen. Geprüft werden die drei tatsächlichen Tore, die Reaktion auf Pause, Rückkehr über die Schaltfläche, E und Esc, Bewegungssteuerung, Spielstand nach dem Laden, Ruf, Geld und gesehene Szenen. Die Sichtprüfung im Test misst die Kopfpositionen und das Bildfeld für beide Handflächen. Bei den öffentlichen Figuren beträgt der maximal erlaubte Abstand der Handflächen während des Kontakts 9 cm. Mit einem weiteren leeren Testprofil und `-- --fallback` lässt sich der Ablauf ohne die importierten Figuren prüfen.

## Probe und Kamerafahrt in M15

Die beiden Figuren behalten beim Schnitt in C08 ihre Plätze neben den Mikrofonen. Die Tasten liegen links und rechts der acht Einsätze. Gold kündigt die Seite an, Grün und «Jetzt» öffnen das Zeitfenster. Während der Probe verschwinden die Hinweise zur Bewegung. Bei Abbruch und nach dem Film erscheinen sie wieder.

```sh
export XDG_DATA_HOME=$(mktemp -d)
godot --headless --path game --fixed-fps 15 -s tests/stage_reel.gd --quit-after 850 -- --role=0
```

Für jede der sechs Rollen (0 bis 5) mit einem neuen Testprofil wiederholen. Der Test steigt mit einem vorbereiteten Stand nach M14 ein. Er sendet acht Mausklicks an die Tastenmitten durch die Eingabeverarbeitung von Godot. Das prüft auch überlagerte Bedienelemente. Ein Test auf einem Touchscreen steht aus. `setlist.gd` prüft Tastatur, Fehleingaben, Abbruch, Neustart, bessere Ergebnisse und das Laden der Setlist.

Bei 1280 × 720 logischen Bildpunkten prüft `stage_reel.gd` beide Figuren vom vierten Probenbild bis zum Schnitt. Gemessen werden der Abstand der Knöchel zum oberen Rand des Bedienfelds und der Abstand der geschätzten Gesichtsmitte zur Achse von Ständer und Mikrofon. Als Vergleichsmass dient die projizierte Breite von 10,5 cm auf Kopfhöhe. Die sechs öffentlichen Besetzungen erreichten bei je 260 Messungen mindestens 44 Bildpunkte und das 1,60-Fache des Vergleichsmasses. Die Testgrenzen liegen bei 20 Bildpunkten und dem 1,3-Fachen. Die Messung erfasst weder die ganze Schuhsohle noch den exakten Gesichtsumriss.

## Sicht und Kontakt in C08

Im ersten Rundgang lag die letzte Kamera hinter dem Trampolinnetz. Die Sichtlinie verlief im Test 58 cm innerhalb des Netzkreises. Das Netz hat keinen Kollisionskörper. Die Prüfung in `stage_reel.gd` berücksichtigt deshalb die Position und den Radius direkt aus der Welt. Beide Darsteller müssen bei der Probe und in den gemeinsamen Einstellungen mindestens 24 cm seitlichen Abstand zwischen Sichtlinie und Netzkreis haben. In der Nahaufnahme gilt die Prüfung für die Hauptfigur. Sie greift mit der rechten Hand an den Mikrofonständer. Der Abstand der Handfläche zur Ständermitte lag beim lokalen Test mit sechs öffentlichen Figuren bei höchstens 3,1 cm. Die Prüfung ersetzt keine Abnahme von Fingern, Mundbewegungen oder der Haltung eines weiteren Rigs.

## Technische Überprüfung

- `tests/tour_modes.gd` startet aus einem synthetischen Profil mit zwei verschiedenen Speicherdateien. Der Test fährt mit der ausgewählten Figur los, bricht eine automatische Fahrt ab und führt eine weitere bis zur freien Bewegung durch. Er vergleicht die Bytes der Hauptdatei und der Sicherung nach jeder Rückkehr.
- `tests/stride.gd` prüft analoge Geschwindigkeit, Sprint, Umkehr, Anhalten, Dialog und einen festen Widerstand. Die Bewegungssteuerung wertet den tatsächlichen Weg nach Kollisionen aus. Der Fussball behält seinen eigenen Anlauf.
- `tests/characters.gd` prüft die Änderung aus [#24](https://github.com/mentihome/Quartier-drive/pull/24) an der NPC-Zeitbasis. Sie verhindert, dass nach einem Gespräch alle verstrichenen Sekunden auf einmal als Weg zurückgelegt werden.
- `tests/tour_reel.gd` nimmt die Route im gemeinsamen Spiel auf. In einem importierten Checkout unter Linux mit laufender Anzeige kann man die folgenden Befehle verwenden.

```bash
export XDG_DATA_HOME=$(mktemp -d)
export TOUR_FOLDER=$(mktemp -d)
godot --path game --rendering-method gl_compatibility --resolution 640x360 --audio-driver Dummy --fixed-fps 15 -s tests/tour_reel.gd -- --tour --tour-low --tour-capture
ffmpeg -framerate 15 -i "$TOUR_FOLDER/%04d.jpg" -frames:v 1350 -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$TOUR_FOLDER/tour.mp4"
```

Aufnahmetempo, Software-Rendering und Tests ohne Bildausgabe gelten jeweils separat. Die Abnahme der Bildrate auf PC und ARM64 steht aus. Ebenfalls offen sind die visuelle Beurteilung der Richtungswechsel und Fusskontakte, Detailarbeit an Hausfassaden und Bühne, die endgültigen Modelle sowie die Detailansicht der Finger beim Handschlag.

## Abgleich der gemeinsamen Spielstände

- [#24](https://github.com/mentihome/Quartier-drive/pull/24) ist mit dem Originalcommit ea7def6 enthalten. Die NPCs holen nach einer Unterbrechung des Gesprächs keine Echtzeit nach. Die Rollstuhlfahrt folgt weiterhin dem eigenen Weg.
- [#25](https://github.com/mentihome/Quartier-drive/pull/25) steuert das Blender-Modell Emme für Haus 1 und die Werkstatt, die Wege, die Materialvarianten und die Prüfpunkte der Eingänge bei. Integriert sind die beiden Spielcommits bis f1ea40b mit dem [erfolgreichen Testlauf](https://github.com/mentihome/Quartier-drive/actions/runs/52289595391). Der Teilbaum game/ hat in f1ea40b und im späteren [Bildnachweis 7aa5ce8](https://github.com/mentihome/Quartier-drive/blob/7aa5ce8/docs/hausreihe/README.md) dieselbe ID b24bc534e69b89fa38ab0439826382efe825dd2f. Häuser 2 und 4 bleiben in der bisherigen Ausführung. Die spätere Dokumentation und die 30-Sekunden-Aufnahme liegen weiter beim Weltbau.
- Die drei Funktionen für Giebel, Dachfirst und Fenster aus [#1](https://github.com/mentihome/Quartier-drive/pull/1) bei d8c7bba sind in main.gd bereits identisch vorhanden. Ein erneuter Austausch des Einstiegspunkts entfällt.
- Aus [#4](https://github.com/mentihome/Quartier-drive/pull/4) bei 9ff3b9f stammen der ursprüngliche Test der Grillzange und die Kontaktlogik. Die Logik ist in grip.gd vorhanden. Der angepasste Test lädt alle sechs gebündelten Erwachsenen über public_actor und prüft je 85 Posen. Das prüft die Bewegung der Zange und des Grillguts im Clip «Grill». Die drei Spiesse am Festplatz verwenden die gesonderten M11-Tests. Die ältere alternative Hofszene und die alten Speicherwege bleiben getrennt.
- Die bereits enthaltenen Commits aus #17, #18 und #19 bleiben als gemeinsame Vorfahren erhalten. Der Stand bleibt ein Testkandidat für integration/0.5.0.

## Grill und Wege im gemeinsamen Stand

Der Grill aus #26 gehört zur Festwiese. Für die Bedienung der drei Spiesse M11 in der regulären Kampagne oder über den [separaten Test](../grill-050/README.md) prüfen. Die Proberunde setzt später ein. Die Geometrie des Mikrofonständers und der Griffpunkt in C08 sind unabhängig vom Grill.

`bash tools/check_game.sh` führt mit getrennten Testprofilen unter anderem diese Prüfungen aus.

- `grill_choices`, `grill_reel`, `stage_reel` und `tour_modes` prüfen Einnahmen, Grill, Bühne und Rückkehr aus der Proberunde. Die Aufnahmen verwenden ausschliesslich die öffentlichen Figuren.
- `characters` prüft bei der Werkstatt den Abstand der drei Laufkreise unabhängig von der Phase. Pro Kreis werden 64 Punkte am Weg mit einer Kapsel von 27 cm Radius gegen die statischen Hindernisse geprüft. Das deckt keine dynamische Ausweichbewegung ab.
- `tools/characters/check_stride.gd` vergleicht bei 30 festen Zeitschritten pro Sekunde die Fussposition auf der Rampe mit und ohne Korrektur. Der Test prüft zudem Hände beim Tragen und die Fahrt im Rollstuhl. Die Rampe dieser Messung ist kein Nachweis für eine selbständig befahrbare Bühne. Der Zustieg und das Verlassen der Bühne bleiben separat zu prüfen.

## Die Getränkekiste bei den Garagen

Die Kiste steht am Anfang der Strecke. Im freien Spiel die Kiste mit Aktion oder E auswählen. Die Figur richtet sich aus und geht bei Bedarf näher heran. Während dieser Annäherung lässt sich der Versuch mit derselben Taste oder dem Menü abbrechen. Erst am Griff wird die Kiste übernommen. Im Auftragsbuch lässt sie sich drehen. Ein Stück gehen und die Kiste mit Ablegen oder F absetzen. Die automatische Proberunde läuft an der Kiste vorbei. Der separate Prüffilm zeigt das Bücken an der Kiste.

Das Modell stammt aus `blender -b --factory-startup -P tools/model_crate.py`. Das GLB enthält einen eigenen opaken Körper mit 6470 Dreiecken und einer Oberfläche. Der Mittelpunkt, die Masse von 62 × 47 × 43 cm und die Griffe in 18,33 cm Höhe über dem Mittelpunkt entsprechen der vorhandenen Tragebewegung. Die Korrektur bewegt das Becken nach dem Bestimmen der Fussziele. Physikposition der Spielfigur, Ablage, Geld und Speicherformat bleiben gleich. Bei niedriger Grafikstufe gibt es draussen einen gemeinsamen Zeichenaufruf für den Körper, beide Schuhe und die Kiste. Das Fussballfeld hat eine eigene Ebene.

Für die sechs öffentlichen Erwachsenen und die beiden Abstände lässt sich der Ablauf unter Linux mit Godot 4.8 in temporären Profilen wiederholen.

```bash
set -eu
for role in 0 1 2 3 4 5; do
    for distance in --close --normal; do
        XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/crate_contact.gd --quit-after 620 -- "--role=$role" "$distance"
    done
done
```

Jeder erfolgreiche Versuch endet mit `CRATE PASS`. Für eine Aufnahme `--headless` durch `--rendering-method gl_compatibility --resolution 768x432 --audio-driver Dummy` ersetzen und `CRATE_FRAMES` auf einen leeren absoluten Zielordner setzen. Der Ablauf zeichnet 120 Bilder auf. Es sind 15 Bilder pro Spielsekunde. Nur mit öffentlichem Kader in einer sauberen Arbeitskopie ausführen.

Die Messung erfasst den jeweils kleinsten Abstand der Kniegelenke zum umschliessenden Quader der Kiste sowie die Handflächen bei vollem Griffgewicht. Auf ad929f7 lag bei gerader Annäherung aus 50 und 79 cm der kleinste Wert in zwölf lokalen Versuchen bei 8,9 cm. Die Messung deckt die Oberfläche von Kleidung und Fingern sowie andere Annäherungswinkel nicht ab. An einer Wegkante kann der vereinfachte Bodenschatten sichtbar abgeschnitten sein.

### Heben aus seitlicher Stellung

Der Stand 71d780c enthält die Handgelenke aus [#27](https://github.com/mentihome/Quartier-drive/blob/8eaf234/docs/characters/review/stride-contact.md), die Fussverankerung und die an die Vierkantgriffe angepasste Hocke. Der Hüftversatz wird einmal vor der Beinkorrektur angewendet. Die Handflächen folgen der Drehung der Kiste im Auftragsbuch. Der Spieler steuert weiterhin die Spielfigur über denselben Körper mit Kollisionen.

Ab e99eff5 wartet der Aktionsknopf bis zum Ende der Drehung und dem Erreichen der Kiste. Bei 60 Grad Anfangsdrehung und 79 cm Abstand sank die grösste Abweichung vom Griffziel im 120-Bilder-Test von 34,1 cm auf unter einen Millimeter. Es sind Messpunkte der Handfläche mit seitlichem Abstand für die Dicke der Hand. Die Finger folgen der Seitenwand. Ein vollständiges Umschliessen des Griffs bleibt offen. In 374c96e und 62073e3 drehte die Figur noch ohne eigene Schrittanimation.

Für die gleiche Kamera und die feste Eingabefolge den Befehl oben mit `-- --role=0 --angled` am Ende aufrufen. Die Aufnahme benutzt eine gesetzte Startposition mit der öffentlichen ersten Figur. Der separate Test fährt auch die beiden Wände, Abbruch mit der Aktionstaste und Rückkehr zum Menü an. Er prüft vier Startpositionen, anschliessend jeweils eine Vierteldrehung und Ablegen.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 -s tests/crate_approach.gd --quit-after 1350
```

## Freie Grillübung

Ausserhalb M11 am Grill beim Festbaum die Aufgabe starten. Die Figur geht bei Bedarf bis zum Rand des Kugelgrills. Es gilt die normale Bewegung mit Kollisionen. Bei blockiertem Weg endet der Versuch nach 2,5 Sekunden. Die Übung kann über das Menü abgebrochen werden. Nach Abschluss oder Abbruch liegen die drei Spiesse wieder am Rost. Die gekaufte Schale verwendet weiterhin die tragbare Ausführung. Das Missionsmenü in M11 öffnet weiterhin die separate Bedienung für drei Portionen.

Der Test `tests/free_grill.gd` verwendet alle sechs Erwachsenen und misst die Position des Grillguts und der Hand während der Animation. Die Kugelgrillhöhe wird gemeinsam aus dem Rostmodell gelesen. Die Prüfung erfasst die Kontaktpunkte der Knochen. Für die Ellbogenführung aus #9 stehen der [Vergleich vor der Integration](https://github.com/mentihome/Quartier-drive/blob/bc26aab/docs/characters/review/stride-contact.md) und der Test `grill_contact.gd` mit 85 Posen je Figur zur Verfügung.

## Sohlen vor der Bühne

Der Kiesweg hat eine eigene sichtbare Fläche über dem Kollisionsboden. Die Figuren und die weichen Schatten lesen deren Höhe aus einem gemeinsam genutzten Dreiecksnetz. Physik, Wege und Standorte der Aufträge bleiben unverändert. Auf der Rampe berücksichtigt die Korrektur aus #27 bei 3dfd399 den aufgesetzten Fuss und die Neigung der Sohle beim Abbremsen. Die Hocke und die Griffsteuerung aus 374c96e bleiben erhalten.

Die Seitenaufnahme verwendet dieselbe kontrollierte Bewegung wie der Rampentest. Die erste Figur wird zu Beginn vor der vorhandenen Rampe platziert. Es folgen Aufstieg, Wende, Abstieg und Halt mit regulären Bewegungseingaben. Die Prüfung der Rollstuhlrolle verwendet vorgegebene Endpunkte. Der Film zeigt die Füsse der gehenden Figur.

```sh
export XDG_DATA_HOME=$(mktemp -d)
godot --path game --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 30 \
  --resolution 768x432 --disable-render-loop -s "$PWD/tools/characters/check_stride.gd" \
  --quit-after 1500 -- --side-movie
```

Nur mit den fiktiven Figuren und leerem Testprofil verwenden. 132 Bilder in `user://shoe-0000.jpg` bis `user://shoe-0131.jpg`, jeder zweite Simulationsschritt. Wiedergabe mit 15 Bildern pro Spielsekunde. Der Test misst die mittlere Knöchelhöhenabweichung relativ zur sichtbaren Wegoberfläche und die horizontale Bewegung in den Standphasen. Die Prüfung der Auflage von Zehen, Ferse und Rädern sowie der eigenständigen Anfahrt vom Quartierweg bleibt offen.

## Drehung zur Getränkekiste

Der Schritt aus [#27](https://github.com/mentihome/Quartier-drive/commit/22c978c) ist seit a7e5c05 im gemeinsamen Controller enthalten. Die beiden Füsse wechseln beim Ausrichten zur Kiste zwischen Stand und Schwung. Bei 140° prüft `check_stride.gd` je vier Schritte in beiden Richtungen. Für kleine Korrekturen unter rund 18° gibt es keine zusätzlichen Schritte. Die Änderung betrifft die Kistenaktion. Freies Drehen, Richtungswechsel mit Ball und Bühnenauftritte brauchen jeweils eigene Bewegungsprüfungen.

Im niedrigen Grafikprofil berechnet Godot die weichen Schatten aus der endgültigen Pose. Der Bildtest bewegt die Figur an den Ausgangspunkt 79 cm vor der Kiste bei der Garage. Ab Bild 12 läuft die reguläre Aktion. Bei 60 festen Simulationsschritten werden 90 Bilder mit je zwei Schuhen gemessen. Nach jedem gezeichneten Bild muss der horizontale Abstand des Schattenzentrums vom Knöchel unter 1 mm bleiben. Die Kontrolle erfasst keine Umrisse der Sohle. `lighting.gd` prüft zusätzlich den Figurenwechsel und das Abschalten im höheren Grafikprofil.

```sh
export XDG_DATA_HOME=$(mktemp -d)
export CRATE_FRAMES=$(mktemp -d)
godot --path game --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 \
  --resolution 768x432 -s tests/crate_contact.gd --quit-after 710 -- --turn
```

Den zweiten Lauf mit neuem, leerem Ausgabeordner und `--turn --left` starten. Ohne `CRATE_FRAMES` bleibt die Messung aktiv und es entstehen keine Bilddateien. Beide Varianten benötigen ein Grafikfenster und die öffentlichen Testfiguren. Für Zeitlupe die 90 Bilder bei 15 Bildern pro Sekunde abspielen.

## Platz zwischen Unterarm, Knie und Kiste

Die Korrektur aus [6f4025f](https://github.com/mentihome/Quartier-drive/commit/6f4025f) begrenzt den seitlichen Kniewinkel beim Aufheben. Die Bewegungsdatei und der Test der Steigung in 3c3598a sind identisch mit [#27 bei 6e4a932](https://github.com/mentihome/Quartier-drive/commit/6e4a932). Bei 49 cm Startabstand erreichte der erste Erwachsene damit 15,8 cm Mindestabstand zwischen dem Kniegelenk und der Unterarmachse. Bei der anderen Teststrecke mit 50 cm Abstand blieben bei Figur 3 kurz vor dem vollen Griff nur 12,1 cm. Deshalb führt die Spielfigur die Hand in der tiefen Hocke länger seitlich am Knie vorbei. Bei vollem Griff bleibt das Handziel auf der Kiste. Ab 73 cm Vorwärtsabstand behält die Bewegung den bisherigen Verlauf.

Die reguläre Prüfung verwendet bei 50 cm Abstand alle sechs Rollen. Zusätzlich läuft der identische Ablauf bei Figur 3 mit viermal so vielen Bildern. Die zeitlich feinere Prüfung erfasst auch Posen direkt vor dem Griff. Nach der Anpassung verbleiben bei dieser Rolle mindestens 14,28 cm vom Kniegelenk zur Unterarmachse und 7,94 cm vom Kniegelenk zum Kistenquader. Die Grenzen von 13,5 cm und 6 cm gelten für diese Testbewegungen mit den fiktiven Figuren. Die Abstände am Skelett sind keine Prüfung der gesamten Kleidung.

```sh
export XDG_DATA_HOME=$(mktemp -d)
godot --headless --path game --fixed-fps 60 -s tests/crate_contact.gd \
  --quit-after 920 -- --close --role=3 --dense
```

## Finger an der Griffleiste und Vierteldrehung

Die Fingerhaltung aus [#27 bei a6b3665](https://github.com/mentihome/Quartier-drive/commit/a6b3665) ergänzt die vorhandene Kiste aus #21. Die normale Drehung übers Journal, der Abbruch der Annäherung und das Speichern der Lage verwenden weiter dieselbe Logik. Die Handflächen folgen den Griffpunkten am sichtbaren Modell. Die Daumen liegen oberhalb der Leiste, die anderen Finger beugen sich in die Öffnung. Bei der längs ausgerichteten Kiste verschiebt sich die getragene Last um 5,5 cm nach vorn. Die Kiste bleibt am bisherigen Ort liegen.

Auf 5272cb3 ergab die zusätzliche Messung bei 50 cm Startabstand und 90° Kistendrehung für Figur 3 eine Überschneidung am Knie von 12,2 mm. Die erste gemeinsame Fassung hielt die Kiste vom Knie fern. Zwischen zwei Bildern blieben bei 60 Hz aber nur 114,7 mm Abstand zur Unterarmachse. Deshalb führt die Figur den Ellbogen in der tiefen Hocke weiter nach aussen und lehnt sich beim Griff an die kurze Seite vor. Beim Ablegen folgt der Oberkörper den letzten Zentimetern, damit auch die kleinere Figur den Griff erreicht. Die Schwellen bleiben bei 60 mm zwischen Knie und Kistenquader, 135 mm zwischen Knie und Unterarmachse und maximal 5 mm Abstand der Hand zum Ziel bei vollem Griff.

Die zusätzliche Kontrolle für die Griffform prüft Gelenke in den lokalen Koordinaten der Kiste. Der äussere Messpunkt des Mittelfingers muss unter die Leiste und hinter die Seitenebene reichen, der letzte Daumenansatz darüber. Die Kontrolle misst weder die gesamte Hautoberfläche noch die Berührung jeder Flasche. Der Test mit Vierteldrehung beginnt mit einer entsprechend gedrehten Kiste. Die Rotation über das Journal während des Tragens ist ein separater Fall in `crate_approach.gd`.

```sh
export XDG_DATA_HOME=$(mktemp -d)
export CRATE_FRAMES=$(mktemp -d)
godot --path game --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 15 \
  --resolution 768x432 -s tests/crate_contact.gd --quit-after 710 -- --close --role=3 --hands
```

Die Nahaufnahme zeigt 120 Bilder beim Aufheben, Gehen und Absetzen. Für die Messung ohne Aufnahme `CRATE_FRAMES` weglassen, `--headless` verwenden und die Rollen 0 bis 5 mit und ohne `--across` aufrufen. Die Option `--close` entspricht 50 cm, ohne diese Option sind es 79 cm. Für die dichte Prüfung bei 50 cm `--fixed-fps 60`, `--quit-after 920` und die zusätzliche Spieloption `--dense` verwenden.

Der lokale Abgleich umfasste 24 Läufe mit 15 Schritten pro Sekunde und 12 weitere mit 60 Schritten pro Sekunde. Über beide Ausrichtungen und alle sechs Rollen blieben mindestens 62,1 mm vom Knie zur Kiste und 141,4 mm vom Knie zur Unterarmachse. In den 8424 Handproben bei voller Last ausserhalb der Hocke reichte der Messpunkt des Mittelfingers mindestens 8,3 mm hinter die Seitenebene. Die zusätzliche dichte Prüfung mit Figur 1 deckt insbesondere die letzten drei Bilder vor dem Loslassen ab.

Abgleich mit [#27 bei 3d430d4](https://github.com/mentihome/Quartier-drive/commit/3d430d4) nach d0800b6. Die Positionen der Kiste und der Hände in `neighbor_avatar.gd` stimmen überein. Die Projektion der Schulter und die engere Knieführung aus dem späteren Branch bleiben dort. Im gemeinsamen Spiel erreicht die Figur das Ziel bereits durch den Oberkörper, ohne den Schulteransatz im Skelett zu verschieben. Der reguläre Test umfasst auch die enge Vierteldrehung mit Figur 5 aus #27. Zwölf zusätzliche 60-Hz-Läufe bei 79 cm ergaben mindestens 61,86 mm zwischen Knie und Kiste. Über alle 48 Läufe blieben die Hände bei vollem Griff innerhalb 0,01 mm der Zielpunkte. Die Reserve zur Kollisionsgrenze ist beim langen Griff nach der Vierteldrehung am kleinsten. Die reguläre Prüfung enthält deshalb auch diesen Fall mit Figur 3.

## Von beiden Seiten auf die Bühne

Der [Aufgang aus #27](https://github.com/mentihome/Quartier-drive/commit/9c7830d) verbindet die bestehenden Stufen mit dem Bühnenboden. Die Kapsel folgt einer durchgehenden Fläche. Für die Beinbewegung verwendet das Spiel die sichtbaren Tritte in 20, 40 und 60 cm Höhe. Auf der kleinen Bühne haben die beiden vorhandenen Handläufe der Rampe jetzt schmale Kollisionskörper. Die lichte Breite zwischen ihnen beträgt 1,06 m. Die Bühnenmitte und die Zugänge haben ihre Position behalten.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 \
  -s tests/stage_steps.gd --quit-after 3700 -- --all-roles
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 30 \
  -s "$PWD/tools/characters/check_stride.gd" --quit-after 1400
```

Die erste Prüfung beginnt mit zwei geraden Wegen aus unterschiedlichen Abständen. Danach startet die Figur 70 cm rechts und links der Mitte. Auf der Rampenseite drückt sie zunächst gegen den Handlauf. Bei beiden schrägen Wegen geht sie mit demselben Stickausschlag auf die Bühne, hält an und kehrt zurück. Bergab bremst sie früher. Der Test prüft jeden Bewegungsabschnitt bei 30 Bildern pro Spielsekunde auf Bodenkontakt und eine Rückkehr bis auf 5 cm zum Ausgangspunkt. Er kontrolliert die Auflagepunkte der Füsse auf den drei Stufen beim geraden Gang. Der isolierte Bewegungstest in `check_stride.gd` gibt die Wegpunkte vor. Die selbständige Fahrt hat einen eigenen Test. Ein Sprint über die Aussenkante bleibt offen.

### Fussbewegung über die Stufenkante

In der Seitenaufnahme von 2a19181 verschwand im Vorschwingen ein Schuh im Holz. Die erste Korrektur berücksichtigte Ferse, Mitte und Spitze entlang der Schuhachse. Bei einer Drehung erreichte eine seitliche Ecke die Stufe früher. Die Korrektur aus [#27](https://github.com/mentihome/Quartier-drive/commit/7488248f7eb0ae5094a0826d836c6c3a51118b81) folgt 14 Punkten am Umriss in aktueller Fussrichtung und beginnt auf den letzten 5,8 cm vor der Kante. Sie bleibt auch aktiv, wenn sich die Hüfte senkt. Die Bewegung der Spielerkapsel und die Stufenmasse bleiben gleich.

Mit `--all-roles` wechselt die Prüfung über das Figurenmenü durch alle sechs Erwachsenen. Sie misst drei geschätzte Sohlenpunkte nach der Beinkorrektur an den harten Stufengrenzen. Pro Figur müssen mehr als 450 Messpunkte erfasst sein. Eine Unterschreitung um mehr als 25 mm schlägt fehl. Ohne die Option laufen beide schrägen Wege mit der ersten Figur. Eine zweite Messung verwendet die tatsächlichen, an die Fussknochen gebundenen Schuhpunkte der beiden Turnschuhe. Die grösste Unterschreitung sank im Abgleich mit c99bcc7 von 110,38 auf 9,68 mm. In 991 von 1010 Zeitschritten mit Schuhpunkten über den Stufen lag der tiefste Abstand innerhalb von ±30 mm. Vorher waren es 875 von 1010. Die Grenze pro Figur liegt bei 90 Prozent und die zulässige Unterschreitung bei 20 mm. Das ist keine Garantie für durchgehenden Kontakt. Ein Sprint, Drehungen an der Aussenkante und private Modelle sind offen.

## Griff um die Grillzange

Der erweiterte Kontaktversuch aus [#27 bei 86548c0](https://github.com/mentihome/Quartier-drive/commit/86548c0) deckte in 1506b40 eine Überschneidung zwischen Handrücken und Zange auf. Ein Zielpunkt in der Hand lag zwar auf der Griffachse, die Finger blieben aber offen. Jetzt orientiert sich die rechte Hand an der Längsachse. Sie schliesst sich mit dem Daumen gegenüber den Fingern um beide Schienen. Die Schulterbewegung beim Kistengriff und die Knie- und Hüftführung aus #21 bleiben erhalten. Die Änderung am Quergreifen aus ad4eabd gehört zur engeren Kniehaltung auf dem anderen Branch.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 60 -s tests/grill_contact.gd
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/free_grill.gd --quit-after 1800
```

Der erste Test verformt die Punkte der Hand mit den aktuellen Knochentransformationen. Er vergleicht die Haut in 85 Posen je Rolle mit den beiden Schienenachsen und misst den Handgelenkwinkel. Der zweite prüft die Übung mit Bedienung und Abbruch in der Hauptszene. Die sechs öffentlichen Erwachsenen ergaben zwischen 9,34 und 13,67 mm von der jeweils nächsten Schienenachse zum nächstliegenden Hautpunkt. Der Aussenradius beträgt 9 mm. Ein Luftspalt und Schnittpunkte zwischen den Stichproben bleiben möglich. Der Unterarm dreht sich noch zu wenig mit der Zange mit.

## Selbständige Fahrt zur Bühne

Nach dem Aufbau in M12 zweigt die Figur im Rollstuhl am Ende ihrer normalen Runde vom Quartierweg ab. Tagsüber fährt sie einmal pro Spieltag zur Bühne, hält an, dreht auf dem Podest und fährt zur ursprünglichen Runde zurück. Nach dem Neuladen kann sie den Besuch wiederholen. Der Spielstand braucht dafür keine neuen Felder. Die Rampe ist an beiden Bühnen vorhanden. Die linke Box steht hinten, der Radius des Trampolins am selben Standort beträgt jetzt 1,58 m.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 \
  -s tests/stage_visit.gd --quit-after 2100
```

Die Prüfung lädt für jede Bühne einen Nachmittag in M15. Sie setzt weder Position noch Ziel der Figur im Rollstuhl. An der kleinen Bühne tritt die Spielfigur neben die Rampe und spricht die Figur an. Der Test prüft während des Gesprächs das Blickziel, die Position und die Ausrichtung des Rollstuhls. Die Fahrt muss anhalten, die Richtung beibehalten und danach weitergehen. An der grossen Bühne bleibt die Spielfigur am Start. Beide Fahrten müssen am Ausgangspunkt enden. Die Prüfung misst die Drehung, die Höhe und die Abstände der Achsmitte zu Netz, Box und Mikrofon. Zusätzlich prüft ein Zylinder mit 34,5 cm Radius und 93 cm Höhe den Freiraum gegenüber den Kollisionskörpern. Das deckt weder jede Speiche noch alle Handkontakte ab. Die Figur folgt den vorhandenen Weganschlüssen. Sie plant keinen Umweg um eine dauerhaft blockierte Rampe.

## Freie Wege beim Fest

Der alte Treffpunkt der Band lag nach dem Ausbau unter dem linken Seitenflügel. Mit beiden Handläufen scheiterte der direkte Weg von der Festdekoration zur Probe. Auch die frühere Verbindung von der Tanzfläche zur Bedienung der Lichtshow führte durch das Geländer.

Die Dekoration in M13 und M27 steht vor dem rechten Flügel. Die Band trifft sich in M14 vor der Treppe. M12 behält den bisherigen Lieferort. Nach dem Aufbau zeigt derselbe Bühnenmarker auf die Publikumsseite für M18. Die Bühnenmitte, die Tanzfläche und die gespeicherten Entscheidungen bleiben unverändert.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/campaign_walk.gd
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/campaign_walk.gd -- --placement
```

Der erste Weg wählt die grosse Bühne, der zweite die kleine. Nach dem Neuladen gehen die Figuren mit der normalen Touch-Eingabe direkt zu den Zielen der drei aufeinanderfolgenden Aufgaben M13 bis M15. Nach dem Tanz in M17 muss auch der Weg zum Lichtschalter frei sein. Beide Prüfungen laufen bis zum Festabschluss und zur Nachtwache.

### Radkontakt an der oberen Rampenkante

Direkt am Übergang kann die Vorderseite eines Brettes die Bodenabfrage verdecken. Die Korrektur aus [#27](https://github.com/mentihome/Quartier-drive/commit/0fc6867f8c45c9e2f823fa074e3138cddfeb0c0b) verwendet die Oberseite des Podests innerhalb der Bühnenfläche als untere Grenze, sobald die Figur hoch genug ist. Die Fahrt benötigt weiter drei Bodenabfragen pro Aktualisierung.

```sh
for hz in 15 30 60
do
  XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps "$hz" \
    -s tests/chair_landing.gd --quit-after 8300
done
```

Die Prüfung erweitert die selbständige Fahrt samt Gespräch. Sie prüft die gebundenen Punkte beider Hinterräder und die tiefsten Punkte der kleinen Vorderräder an den Planken. Bei 30 festen Bildern pro Spielsekunde erfasste sie 71 Posen pro Bühne. Die grösste Überschneidung sank von 29,85 mm auf 1,69 mm. Bei 15 Bildern liess sich der Fehler im alten Stand nicht zuverlässig erkennen. Deshalb verwendet die automatische Spielprüfung hier 30. Die Zahlen messen den Abstand an der oberen Kante. Am Rampenfuss, bei seitlicher Neigung und an jeder einzelnen vorderen Rolle bleibt der Kontakt gesondert zu prüfen.

## Gespräch am Quartierweg

Im regulären Spiel den Turnierbrief lesen und der ersten erwachsenen Zielperson folgen. E oder «Reden» öffnet die Begrüssung. Mit einer Zahl oder der entsprechenden Schaltfläche eine Antwort wählen. Esc oder «Schliessen» beendet das Gespräch. Beim zweiten Ansprechen «Witeri Frage» wählen. «Wie geht es dir?» darf keinen zweiten Freundschaftspunkt geben.

Die Kamera verwendet die beiden Kopfpositionen zu Gesprächsbeginn. Sie bleibt bis zum Schliessen oder einem Wechsel der Fenstergrösse ruhig. Ist die erste Blickrichtung durch einen Körper mit Kollision versperrt, prüft sie die Gegenseite. Sind beide blockiert, gilt die normale Schulterkamera. Blätter ohne Kollisionskörper können ins Bild ragen. Die Körper der beiden Figuren bleiben am Spielort. Beim Tragen dreht sich die Spielfigur nicht samt Gegenstand und der Rollstuhl dreht sich auf der Rampe nicht quer.

`game/tests/conversation.gd` geht vom Start zum Brief und zur ersten Zielperson. Die Prüfung misst beide Kopfpositionen im Bild, prüft die Antworten auch bei Namensgleichheit, versperrt nacheinander beide Kamerapositionen und lädt den gespeicherten Kontakt nach einem Neustart. `game/tests/eye_contact.gd` prüft die optionale Blicksteuerung an Skeletten mit null, einem und zwei Augengelenken. Zusätzlich prüft der Test Augenflächen, Lider und alle 21 Clips der [Pilotfigur](../../characters/review/dialogue.md). Die Qualität der Mimik und die Lesbarkeit auf echten Mobilgeräten bleiben offen.

### Aufnahme für den Modellabgleich

`tests/dialogue_reel.gd` spielt den Brief und den ersten Kontakt mit den gebündelten Figuren. Der Vergleich verwendet die Spielkamera, sechs Mausklicks, Esc und anschliessendes Weggehen. Die Aufnahme läuft im niedrigen Grafikprofil stumm über 240 Bilder. Die 15 Bilder je Spielsekunde bestimmen das Abspieltempo. Für eine Messung der Geräteleistung muss das Spiel ohne feste Bildrate laufen.

Im Repository mit importiertem Projekt unter Linux und mit grafischer Sitzung ausführen.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
export DIALOGUE_FOLDER="$(mktemp -d)"
godot --path game --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 960x540 --fixed-fps 15 --disable-vsync -s tests/dialogue_reel.gd --quit-after 1200
ffmpeg -framerate 15 -i "$DIALOGUE_FOLDER/%04d.jpg" -an -c:v libx264 -pix_fmt yuv420p \
  "$DIALOGUE_FOLDER/M01-$(git rev-parse --short HEAD).mp4"
```

Nur mit öffentlichen Figuren ausführen. Geprüft werden die Schaltflächen, das Ende des Gesprächs, der gespeicherte Kontakt und die Rückgabe der Bewegung. Der sichtbare Blickwechsel eines neuen Modells und das Blinzeln sind separat zu beurteilen.

In M02 stehen die beiden Figuren auf dem Testweg nur rund 52 cm auseinander. Beim Vorbeugen können ihre Kopfgelenke näher als 50 cm zusammenkommen. Die Kamera verwendet dann die Standorte für die seitliche Blickrichtung. Bei weniger als 85 cm Abstand bleiben die Hände unten, während sich die Figuren einander zuwenden. Die Rollstuhlroute und die Spielerposition bleiben unverändert. Der Kapiteltest prüft, dass der horizontale Abstand der Köpfe grösser als ein Zehntel der Bildbreite bleibt.
