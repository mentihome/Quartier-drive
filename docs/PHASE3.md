# NEIGHBORS · Sichtprüfung und Export

Der zugängliche Projektstand meldet 0.1.0. Die private 0.4.0 lag bei der Prüfung nicht vor. Die Tests gelten für diesen Branch. Vor Übernahme in eine andere Fassung müssen insbesondere deren Speicherformat, Missions-IDs, Eingabebelegung und Szenen geprüft werden.

## Werkzeuge und Rechte

| Quelle | Prüfung und Entscheidung |
|---|---|
| [MakeHuman](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482) | Lokal geprüft. Ausgewählte CC0-Assets für Grundmesh, Rig, Wichtungen und Morphs über die Positivliste in prepare.py. Lizenz beim Export der Arbeitsdaten mitkopieren. Der Anwendungscode wird nicht eingebettet. |
| [MPFB](https://github.com/makehumancommunity/mpfb2) | Manifest 2.0.18, Mindestversion Blender 4.2, Code GPL-3.0-or-later, mitgelieferte Assets gemäss LICENSE.md CC0. Als manuelle Ergänzung geeignet. Die Erweiterung wurde nicht installiert oder ausgeführt. Der Export lädt die Morphdaten direkt. |
| [COLMAP](https://github.com/colmap/colmap/blob/main/LICENSE) | BSD für die Bibliothek, Abhängigkeiten separat prüfen. Hier nicht installiert. Für Photogrammetrie fehlen überlappende Ansichten eines unbewegten Gesichts. Keine Rekonstruktion aus Gruppenbildern behaupten. |
| [MediaPipe](https://github.com/google-ai-edge/mediapipe/blob/master/LICENSE) | Code Apache 2.0. Keine Modellgewichte übernommen. Die Lizenz und Zuverlässigkeit eines konkreten Landmarkenmodells wären getrennt zu prüfen. Der lokale Schätzer verwendet NumPy. |
| [Blender](https://www.blender.org/about/license/) 4.3.2 | GPL. Sculpting und Shape Keys sind verfügbar. Das parametrische Sculpting wird vor der Unterteilung in die Geometrie eingerechnet. Die Mimik läuft über Gelenke, da die automatische Netzreduktion die Punktzahl ändert. Manuelle Sculpting-Änderungen in einer Kopie sichern. |
| BVH, Rigify und glTF | Blender-Module lokal vorhanden. Der GLB-Export wurde getestet. Kein fremder Bewegungsdatensatz mit geklärten Rechten lag vor. Kein automatisches MoCap-Retargeting getestet. Vor einem Import Achsen, Ruhepose, Massstab, Gelenkzuordnung und Bodenkontakt prüfen. |
| Materialien, Haare und LOD | Eigene opake, verjüngte Haarstreifen, eingebettete Gewebe- und Normalentextur, Blender Subdivision und Decimate. Keine externen Texturen, gescannten Köpfe oder proprietären Kleidungsbibliotheken übernommen. |

Die Freigabe eines Basismeshs umfasst keine Bild- oder Persönlichkeitsrechte. Private Eingaben, Profile, Modelle, APKs und Aufnahmen bleiben ausserhalb der Versionsverwaltung.

## Arbeitsablauf

1. [Werkstatt einrichten](CHARACTERS.md) und mit prepare.py den CC0-Bestand aktualisieren. Die alte Auswahl enthält die neuen Morphs noch nicht.
2. Mit **+ Neu** ein Profil anlegen. Unter **Gesicht**, **Profil** und **Ganzkörper** die Ansichten einzeln importieren. Profilbild und Vorderansicht möglichst in neutraler Pose. Bei fehlenden Ansichten Annahmen ins Profil schreiben.
3. **Bildwerte übernehmen** aktivieren und exportieren. Automatisch ermittelt werden unter anderem Kiefer, Kopfbreite, Nasenprojektion und der Augenabstand aus zwei kontrastreichen Bildbereichen. Bei unplausibler Distanz, Schieflage oder zu wenig Kontrast entfällt die Augenmessung. Brillen, Schlagschatten und der Zuschnitt können die Schätzung verfälschen.
4. Ergebnis speichern. Die Automatik für die Feinabstimmung deaktivieren. Wangenvolumen, Jochbein, Mundwinkel, Lippen, Ohren, Augenöffnung, Brauen, Haaransatz und Kopfform im Reiter **Kopf** nach Sicht korrigieren. Kleidung und Zubehör im Reiter **Stil** wählen. Nach jedem erneuten Export das Ergebnis in Ruhe und Bewegung prüfen.
5. Für die fünf Ansichten eines etwa 1,8 m grossen Erwachsenen jeweils dieselbe Kamera, Lichtanordnung, Idle-Pose und Bildgrösse verwenden. Zwei getrennte Ausgabeordner wählen.

```sh
blender -b /privat/alt/source/01.blend -t 3 --python-exit-code 1 -P tools/characters/portraits.py -- /privat/before
blender -b /privat/neu/source/01.blend -t 3 --python-exit-code 1 -P tools/characters/portraits.py -- /privat/after
```

## Bewegung und Grenzen

Beim Gehen und Rennen bestimmt eine zweigliedrige IK in Blender aus Stützzeit und Schrittlänge die Knieposition. Godot koppelt das Abspieltempo an Strecke und Körpergrösse. Die Arm-IK für Objekte läuft in Godot. Kopfwendungen werden geglättet. Längere Clips haben einen Lidschlag. Die kurzen Zyklen und das Rollstuhlprofil verwenden eigene Bewegungsabläufe. Keine dynamische Fuss-IK für beliebige Steigungen. Die Kollision von Stoff, Haut und Fingern ist nicht für alle Posen abgesichert.

## Grafikprofile und Messung

| Auswahl | 3D-Skalierung | Schatten | MSAA | Nebenfiguren |
|---|---:|---|---|---|
| Niedrig | 59 % | aus | aus | LOD |
| Mittel | 75 % | aus | aus | LOD |
| Hoch | 100 % | an | 2× | LOD |
| Ultra · PC | 100 % | an | 4× | volle Geometrie |

Die Hauptfigur behält alle Requisiten und das volle Mesh. Niedrig deaktiviert die Normalentextur im Shader. Die Prozentangaben sind angeforderte Viewport-Werte. Treiber und Renderer können Einstellungen begrenzen.

```sh
godot --path game --resolution 1280x720 --disable-vsync --script ../tests/performance.gd
```

Pro Profil startet der Testhof mit zwölf Figuren. Nach zwölf Aufwärmbildern werden mindestens 30 Bilder und mindestens fünf Sekunden mit einer monotonen Uhr gemessen. Die Messung umfasst die Bildausgabe, der Szenenaufbau ist ausgenommen. Der Testhof zeigt auch die aktuelle Engine-Bildrate. Auf Zielhardware dieselbe Szene mehrere Minuten mit Bewegung, Dialogen und Interaktionen prüfen. Gerät, Temperaturzustand, Treiber und Auflösung festhalten. Videobildraten sind kein Leistungsnachweis.

### Messprotokoll des Entwicklungsrechners

Godot 4.8 Stable, GL Compatibility, Linux, Xvfb, Mesa llvmpipe (LLVM 19.1.7), vier CPU-Kerne, 1280 × 720. Das Grafiksystem meldete, dass es den VSync-Modus nicht ändern konnte. Es wurde keine feste Simulationsrate erzwungen. Erster Messdurchgang vor dem abschliessenden Wechsel auf 24 Laufposen pro Sekunde.

| Profil | Bilder | Zeit in s | FPS | 95. Perzentil der Bilddauer in ms |
|---|---:|---:|---:|---:|
| Niedrig | 30 | 6,013 | 4,99 | 307,17 |
| Mittel | 30 | 5,835 | 5,14 | 303,00 |
| Hoch | 30 | 16,755 | 1,79 | 729,07 |
| Ultra · PC | 30 | 51,118 | 0,59 | 2119,00 |

Die kleine Stichprobe erlaubt keine Rangfolge zwischen Niedrig und Mittel. Ultra verarbeitet hier 1 379 253 Dreiecke über alle Figuren. Die zwölf reduzierten Dateien enthalten zusammen 107 924 Dreiecke. Im Spiel bleibt die gewählte Person auch bei Niedrig in voller Auflösung. Weder ein Android-Gerät noch eine physische GPU stand für die Zielmessungen zur Verfügung.

### Bodenkontakt

```sh
blender -b /privat/neu/source/01.blend -t 2 --python-exit-code 1 -P tools/characters/check_floor.py
```

Der Test ermittelt pro ganzzahligem Blender-Frame nach dem Skinning die niedrigste Stelle der Schuhe auf der horizontalen Ebene. Nach der Umstellung auf einen IK-Schlüssel pro Bild lagen die Minima beim Gehen über 28 Frames bei 0,32 bis 1,01 mm und beim Rennen über 20 Frames bei 1,01 bis 22,63 mm einschliesslich der Flugphase. Geprüft ist der stehende Referenzslot, keine abschliessende Aussage zu Zwischenbildern, Steigungen, Fussgleiten oder Objektkontakten.

Der abschliessende Test über alle zehn gehenden Profile umfasst 440 ganze Blender-Bilder. Rollstuhl und Krabbeln sind aus diesem Test ausgenommen.

Für den Grill bindet Godot die rechte Handfläche mit der vorhandenen Arm-IK an den Griff. Das Grillgut wird während der Aktion an der Spitze geführt. Der Test misst die Handfläche gegen die Griffachse und den Mittelpunkt des Grillguts gegen die Spitze. Bei sechs spielbaren Figuren und je 85 Zeitpunkten müssen beide Abstände unter 5 mm bleiben. Diese Kontrolle erfasst weder die Silhouette der Finger noch die Kollision mit dem Rost.

```sh
godot --headless --path game --script ../tests/grill.gd
```
