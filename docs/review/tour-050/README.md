# Von den Garagen zur Bühne

Im Titelmenü gibt es zwei Möglichkeiten, die bestehende Welt nach der Bandprobe zu erkunden. Die Proberunde verwendet einen eigenen temporären Zustand in derselben Hauptszene. Man beginnt um 18 Uhr mit einer gebauten Bühne und einem freigespielten Platz auf der Setlist. Das ist ein vorbereiteter Stand für M15. Die Aufträge M01–M14 müssen im regulären Spiel weiterhin gespielt werden.

## Selber spielen

1. Figur auswählen und «Proberunde spielen» wählen. Am Eingang den schmalen Weg an den Häusern entlang gehen. Bei der Festwiese zum grossen Baum und dann nach rechts zum Platz gehen. Auf dem PC mit WASD laufen, mit Umschalt sprinten und mit gedrückter rechter Maustaste umsehen. Auf Touch links ziehen, rechts umsehen und für den Sprint die Schaltfläche verwenden.
2. Beim Fussballplatz «Aktion» oder E und «3 gegen 3» wählen. Zum Ball laufen. Mit Q passen, den Lauf des Empfängers übernehmen und mit E schiessen. Tab wechselt die Figur. Die entsprechenden Schaltflächen bleiben am Bildschirm verfügbar. Die Partie geht auf drei Tore.
3. Das Ergebnis schliessen und zurück zur Tanzfläche vor der Bühne gehen. Mit E oder «Aktion» die zweite Probe starten. Beim grünen Signal links oder rechts antippen, auf dem PC A oder D. Sechs von acht Treffern reichen. Die Reihenfolge ist ohne Ton spielbar.
4. Nach dem Duett C08 geht es mit der gewählten Figur in M16 weiter. «Menü» oder «Probe beenden» bringt dich zurück zum Titel. Deine reguläre Kampagne behält ihren Stand. Auch für einen abgebrochenen Versuch gibt es dort keine Buchung.

## Wiederholbare Route

«90 s ansehen» verwendet die erste öffentliche Erwachsenenfigur, drei Pässe mit Ballannahme, drei Torschüsse, den Ergebnisdialog, acht Bühneneinsätze, C08 und den Weg von der Bühne zurück zum Quartierweg. Die Steuerung kommt nach dem Film zurück. Die letzten Meter prüfen die Bewegung vor dem Messdialog. Dort kannst du die Proberunde weiterspielen. Esc oder «Probe beenden» kehrt vorzeitig zum Titel zurück. Während der automatischen Runde ist die übrige Eingabe gesperrt.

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

Aufnahmetempo, Software-Rendering und Tests ohne Bildausgabe gelten jeweils separat. Die Abnahme der Bildrate auf PC und ARM64 steht aus. Ebenfalls offen sind die visuelle Beurteilung der Richtungswechsel und Fusskontakte, Detailarbeit an Hausfassaden und Bühne, die endgültigen Modelle sowie die Kamera beim Übergang vom Platz zum Ergebnisdialog.
