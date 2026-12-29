# Figurenpilot für #9 im gemeinsamen Quartier

[Vergleichsfilm · 25,9 Sekunden](compare.mp4) · [Grillprobe](grill.mp4) · [Ganzkörper](front.jpg) · [Profil](side.jpg) · [Bewegung und Ballkontakt](motion.jpg) · [Aufbau und Wiederholung](../../../tools/characters/pilot/README.md)

![Links die bisherige Figur, rechts der Pilot, beide in der Spielwelt](face.jpg)

## Aktueller Integrationsstand

![Links die gebündelte Rolle, rechts das lokale Modell im Auswahlmenü](selection.jpg)

[Vergleich nach dem Betreten des Quartiers](game.jpg)

Diese beiden Bildpaare stammen aus `f2ee025` nach dem Abgleich mit #21 auf `4ae6047`. Godot 4.8 lief zweimal mit 1280 × 720, jeweils in einem leeren Testprofil. Rechts war nur der Pilot für adult0 lokal eingebunden. Beide Tests wechselten von der ersten zur zweiten Figur und wieder zurück. Sie prüften die Slot-ID im Menü und am Spieler, starteten das Spiel und prüften den aktiven Gehclip. Die Vorschau und das Modell im Spiel folgten dem Wechsel. Die gebündelten Modelle blieben unverändert.

Der aktualisierte Stand bestand 14 Python-Tests sowie Import, Start und 20 Godot-Testgruppen im unmodifizierten Spielprofil. Dazu gehören die 27 Missionen, die Kontrolle einmaliger Auszahlungen, die Nachtwache mit Neuladen und die sechs Startrollen beim Derby. Der separate Humanoid-Test bestand mit allen drei Detailstufen. Ein zweiter Kampagnendurchlauf mit lokaler Pilotbindung bestand ebenfalls M01–M27 und N03 einschliesslich erneutem Laden. Alle Kampagnentests liefen automatisiert und ohne Bildausgabe.

## Grundlage der Filme und übrigen Bildpaare

Godot 4.8 Stable, Hauptszene `res://world/main.tscn`, gemeinsamer Stand #21 (`87dd6de`) mit den Bewegungskorrekturen aus #19 (`e18acb2`). Code für den Piloten in `74c7cbc`. Die Kamera, die Tageszeit und die gesteuerten Eingaben sind pro Vergleichspaar gleich. Beide Seiten zeigen vollständige 960 × 540 Spielbilder. Das Video enthält eine Beschriftungsleiste und Schnitte zwischen vier Testläufen. Es ist stumm. Die 20 Bilder pro Sekunde sind eine Aufnahmevorgabe.

| Zeit in Sekunden | Inhalt |
| --- | --- |
| 0–3 | Schulterkamera im laufenden Spiel mit HUD und Touch-Eingabe |
| 3–23 | Durchgehende Testfahrt mit Gehen, Greifen, Tragen, Abstellen, Richtungswechsel, Rennen und Gespräch mit der Rollstuhlrolle. Eine Testkamera folgt den Figuren. |
| 23–25,3 | Ballannahme aus C00. Für diesen Test übernimmt die Vergleichsfigur den Part von adult4. |
| 25,3–25,9 | Blaue Teamfarbe am Pullover, direkt im Material aktiviert |

Das kostenlose Scan-Angebot von [Renderpeople](https://renderpeople.com/free-3d-people/) war aus der Build-Umgebung nicht abrufbar (HTTP 403). Der Ersatz ist ein [MIT-lizenziertes Microsoft-Rocketbox-Modell](../../../tools/characters/pilot/LICENSE-Rocketbox.md) mit Kleidung, fertiger Hautgewichtung und Texturen. Es ist ein generischer Erwachsener. Ein Scan-Ursprung ist nicht belegt. Der lokale Pilot ersetzt nur adult0. Die bisherigen Rollen bleiben als Rückfall verfügbar. Die Prüfungen zeigen keine Familienmitglieder. Weder die Ausgangsdateien noch abgeleitete Modelle werden in Git abgelegt.

## Ergebnisse und Grenzen

- Der Kapuzenpullover zeigt Stofffalten, Nähte und Kordeln. Im Gesicht sind Hautstruktur und Bartschatten sichtbar. Der Haaransatz ist noch flach. Augen und Haar sind im Kopfatlas enthalten. Für die Referenzqualität fehlen eigenständige Haargeometrie, natürlichere Augen und stärkere individuelle Mimik.
- Blender 4.3.2 übernahm 3578 Ausgangsvertices und 80 Knochen. Der Adapter überträgt die Gewichte auf das Spielrig. Alle drei GLBs tragen 21 Clips. Godot hat zusätzlich 57 Spuren eines vorhandenen Gehclips über Humanoid-Rollen auf jeder Stufe getestet. Die neuen Binärdateien stimmen in zwei lokalen Builds per SHA-256 überein.
- 14 Python-Tests und 17 Godot-Testgruppen einschliesslich Story bis M10, Save/Load, Derby und Rollstuhlroute bestanden. Zusätzliche Durchläufe mit dem lokalen Piloten bestanden die Rollen-, Griff-, Augenlid-, Kiefer- und Gangtests. Beide C00-Handziele lagen am Ende der Probe unter 1 mm Abstand zum rechnerischen Handkontakt. Beim Bücken verschwinden in beiden Fassungen zeitweise die Füsse im Boden. Die C00-Kamera schneidet den Kopf der stehenden Figur teilweise ab. Für #8 bleiben Standhöhe und Bildausschnitt offen.
- Das Grillvideo zeigt den echten Clip und die eingeblendete Ausrüstung nach direktem Start der Aktivität. Fingerkontakt und Wendepunkt an der Zangenspitze wurden nicht über alle Frames vermessen.

| Stufe | Dreiecke Körper und Kopf | Atlasauflösung je Teil | GLB inkl. Clips und Grill |
| --- | ---: | ---: | ---: |
| Nah | 7120 | 2048 | 18,29 MiB |
| Mittel | 5340 | 1024 | 5,58 MiB |
| Fern | 2562 | 512 | 2,35 MiB |

Die normalerweise ausgeblendeten Requisiten addieren 3244 Dreiecke je Datei. Die mittlere Stufe bleibt für das Mobilprofil relevant. Im 400-Frame-Lauf sank die Medianzahl der Zeichenaufrufe von 533 auf 523, die Zahl der dargestellten Primitive von 943916 auf 578636. Auf dem Software-Renderer Mesa llvmpipe im Kompatibilitätsmodus betrugen die erfassten Medianzeiten 385 bzw. 608 ms bei unterschiedlicher paralleler CPU-Last. Das erlaubt keine Aussage über einen Geschwindigkeitsgewinn. Für #8 ausstehend sind vergleichbare GPU-Messungen ohne Aufnahme, Speicherverbrauch, Framezeiten am Zielgerät und die Android-Abnahme.

## Weitere Werkzeuge

[Character Creator 5](https://www.reallusion.com/character-creator/get-cc-section.html) bietet FBX-Export. Der vorgesehene Weg wäre über Blender und GLB. Die [Windows-Anforderungen](https://manual.reallusion.com/Character-Creator-5/Content/ENU/5.0/04-Introducing-the-User-Interface/System-Requirements.htm) und die [Lizenz jeder Komponente](https://www.reallusion.com/license/content.html) sind vor Verwendung im Spiel oder Editor zu prüfen. Das Produkt ist kostenpflichtig. Der beobachtete Aktionspreis für die Dauerlizenz war 179,40 USD. Keine Beschaffung.

[MetaHuman](https://www.metahuman.com/license) ist laut Epic auch für andere Engines nutzbar. Unter 1 Mio. USD Umsatz nennt Epic kostenlose Nutzung im Rahmen der Unreal-Lizenz. Für Creator empfiehlt Epic [16 physische Kerne, 32 GB RAM und mindestens 8 GB Grafikspeicher](https://dev.epicgames.com/documentation/metahuman/metahuman-hardware-requirements-in-unreal-engine). Ein DCC-Export mit nachfolgender Vereinfachung von Gesicht, Haaren und Materialien für GLB müsste separat am Gerät getestet werden. Weder CC5 noch MetaHuman wurden hier nach Godot exportiert. Es gab keinen Enginewechsel.
