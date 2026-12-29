# NEIGHBORS 0.5.0 auf Windows x86-64

Der neue [Rundgang bis zur Bühne](review/tour-050/README.md) dauert 90 Spielsekunden und steht auf PC und Android im Titelmenü zur Verfügung. Die nachstehende ältere Messung endet bereits nach dem Derby.

Das GitHub-Artefakt enthält `NEIGHBORS.exe`, dieses Blatt und das Manifest. Der Name des Artefakts enthält den ausgecheckten Commit. Bei einem Pull Request kann das der von GitHub gebildete Merge-Commit sein. `manifest.json` nennt zusätzlich den Stammbaum des Spiels, den Stand des Feature-Branches, den Zielstand und die SHA-256-Prüfsummen. Der Testexport ist unsigniert. Er läuft ohne Installation. Ein normaler Start öffnet das Spiel mit dem regulären Profil. Für die Messung ausschliesslich die nachstehenden Aufrufe verwenden.

## Teststand im Spiel ablesen

Seit `51e4fac` steht die Kennung rechts neben der Figurennummer. Die acht Stellen müssen mit dem Anfang von `head` aus dem Manifest übereinstimmen. Bei einem PR steht unter `checkout` zusätzlich der temporäre Merge von GitHub. Eine lokale Editorversion oder ein direkter Export ohne Kennung zeigt «lokal».

Zum Nachbauen im sauberen, importierten Projekt mit Godot 4.8 und installierten Vorlagen die Befehle im Repository-Stamm ausführen. Das Skript erzeugt die Kennung nur für den jeweiligen Export. Die Manifestprüfung vergleicht den vollständigen Wert in den beiden Paketen. Android benötigt die eingerichteten SDK-Werkzeuge und einen Testschlüssel.

```bash
mkdir -p game/build
python3 tools/stamp_export.py Windows build/NEIGHBORS.exe
python3 tools/stamp_export.py Android build/quartier-drive.apk
python3 tools/build_manifest.py game/build/quartier-drive.apk game/build/NEIGHBORS.exe > game/build/manifest.json
```

## Gleicher Rechner und gleiche Strecke

Einen geeigneten Test-PC verwenden, keine produktive Kasse. Das Artefakt entpacken und in seinem Ordner eine PowerShell öffnen. Für beide Läufe dieselbe Stromversorgung, Anzeige, Treibereinstellungen und Bildwiederholrate verwenden. Ein explizites Treiberlimit oder erzwungenes VSync im Bericht nennen. Während der Fahrt keine Eingaben machen, das Fenster unverändert im Vordergrund lassen und keine Bildschirmaufzeichnung starten.

```powershell
Get-FileHash .\NEIGHBORS.exe -Algorithm SHA256
foreach ($method in @("gl_compatibility","forward_plus")) {
    $log = if ($method -eq "gl_compatibility") { "compat.log" } else { "forward.log" }
    $arguments = @("--rendering-method",$method,"--resolution","1920x1080","--disable-vsync","--log-file",$log,"--","--benchmark","--expect",$method)
    $process = Start-Process -FilePath .\NEIGHBORS.exe -ArgumentList $arguments -PassThru -Wait
    Select-String -Path $log -Pattern "ROUTE ","ERROR:"
    if ($process.ExitCode -ne 0) { Write-Warning "Lauf fehlgeschlagen ($method)" }
}
```

Der Zusatz `-- --benchmark` schaltet nur für diesen Prozess auf eine synthetische M06-Situation um. Die Lade- und Schreibwege für Spielstände, lokale Dot-Texte, Musik und Atelierprofile werden dabei übersprungen. Die Strecke beginnt vor den Garagen, geht am Festbaum und an der Bühne vorbei, öffnet das Heimspiel, schiesst dreimal über die normale Steuerung und endet nach C04 bei M07. Das Spiel beendet sich selbst. Der Aufruf ohne diesen Zusatz ist zum Spielen gedacht.

## Auswertung

* `ROUTE CONFIG` nennt angeforderte und aktive Render-Methode, Adapter, Grafik-API, Treiberangaben soweit vom System verfügbar, Betriebssystem, Fenstergrösse, logische Fläche, Rendergrösse, 3D-Skalierung und MSAA. Die Fläche für die Bedienung misst 1280 × 720. Der Test berechnet die 3D-Grösse aus der gestreckten Fläche und dem 3D-Faktor. Ein anderer aktiver Renderer beendet den Lauf als Fehler. Bei `software=true` liegt kein GPU-Leistungsnachweis vor. Den tatsächlichen Adapter und die Treiberversion mit dem System abgleichen.
* Die Strecke verwendet Stufe 2, klares Wetter, Start um 18 Uhr und 300 Physikschritte zum Aufwärmen. Es gelten die normalen 60 Physikschritte pro Spielsekunde. Die Bildrate ist frei. VSync wird ausgeschaltet, wobei die Anzeige oder der Treiber weiterhin begrenzen können. Keinen Parameter für feste Bildrate oder Filmaufnahme hinzufügen.
* `ROUTE RESULT` zeigt Intervalle zwischen gerenderten Bildern in Millisekunden. Ausgegeben werden je Abschnitt und insgesamt die Anzahl, p50, p95, p99, Maximum und die Anzahlen über 50 und 100 ms. Die Messung verwendet die monotone Uhr nach dem Zeichnen. Sie liest keine Bilddaten und misst keine isolierte GPU-Zeit. Der erste Bildabstand beginnt nach dem Aufwärmen. Als Orientierung gelten 16,7 ms für 60 Bilder/s am PC und separat 33,3 ms für 30 Bilder/s auf Android.
* Nur Läufe mit `ROUTE PASS`, passendem Adapter, gleichen Abmessungen, unveränderter Stufe und ohne Fehler vergleichen. Die Logs und das Manifest lokal aufbewahren. Vor jeder Weitergabe Pfade und private Informationen prüfen. Ein Headless-Lauf verifiziert die Eingaben, liefert jedoch keine Bildzeiten.

## Bildrate am Gerät messen

Im laufenden Spiel das Auftragsbuch mit J oder «Aufträge» öffnen und unter «Bildrate im Spiel» die Messung starten. Die nächsten fünf Sekunden dienen zum Aufwärmen. Dann folgen 20 Sekunden mit normaler Steuerung. Der Startpunkt und die Strecke sind frei. Für Wiederholungen dieselbe Figur, Stelle, Blickrichtung, Tageszeit und Grafikeinstellung wählen. Eine gute Teststrecke führt von den Garagen zur Wiese. Das Menü und andere Apps erst nach Ende der Probe öffnen. Die Messung lässt sich über denselben Dialog abbrechen.

Der Dialog zeigt das letzte Ergebnis der Sitzung mit Plattform, Adapter, tatsächlichem Renderer, Grafikstufe, interner Auflösung, durchschnittlicher Bildrate, Perzentilen der Bildzeiten und Anzahl langsamer Bilder. Gemessen wird zwischen abgeschlossenen Renderbildern. VSync bleibt wie im Spiel eingestellt. Keine Telemetrie, keine Datei und keine Übertragung. Für vergleichbare Windows-Läufe weiter die feste Strecke mit `--benchmark` verwenden. Die Referenzwerte betragen 16,7 ms für 60 FPS am PC und 33,3 ms für 30 FPS auf Android.

Vor dem Start lässt sich über **Grafik umstellen für diese Sitzung** die nächste Stufe wählen. Die Stufen 0, 1 und 2 entsprechen Niedrig, Mittel und Hoch. Ein Wechsel setzt die letzte Anzeige im Dialog zurück. F7 während einer Messung verwirft die laufende Probe. Die Auswahl ändert weder den Renderer noch den Spielstand. Die feste PC-Strecke verwendet weiterhin Stufe 2.
