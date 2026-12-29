# Modellprobe am Quartierfest · #10

[Spielweg am Festbaum](rundgang.mp4) · [Messwerte aller 13 Bildpaare](messungen.csv) · [Blender-Quelle](../../../tools/model_craft.py)

## Visueller Vergleich

Jeweils oben 54e150e und unten 17a4399 auf der gemeinsamen Basis aba053b von #21. Die laufende M15 lädt die grosse Bühne, den Wagen am Haus und die öffentliche Besetzung. Die Vergleichskamera ist für jedes Motiv fest eingestellt. Godot 4.8, 19 Uhr, gleiche Wetterwahl, 1152 × 648 je Ansicht, GL Compatibility unter Linux mit Mesa llvmpipe. Die protokollierten Kameratransformationen sind paarweise identisch. Vegetation bewegt sich und die Spielfiguren bleiben aktiv. Die Bildpaare zur zweiten Runde zeigen separat den ersten funktionsfähigen Modellstand und die Korrektur. Die Vergleichsbilder wurden übereinandergestellt und als WebP komprimiert.

| Studie | Profil 2 | Profil 0 am PC | Änderung |
|---|---|---|---|
| Hausfassade | [Violette Terrasse](haus2.webp) | [Mobilprofil](haus0.webp) | Geöffnete Lamellenläden, Scharniere, Konsolen und ein an die bestehende Geländeneigung angepasster Dielenboden |
| Glacewagen | [Ansicht am Haus](glace2.webp) | [Mobilprofil](glace0.webp) | Messingrahmen, Waffelstapel, Sortenmarken, blühende Kletterrose am vorhandenen Bogen |
| Gartengegenstand | [Hängesessel](sitz2.webp) | [Mobilprofil](sitz0.webp) | Geformte Polster mit Keder, Druckstellen und Stoffstruktur im vorhandenen Korb |
| Pflanze | [Beet](garten2.webp) | [Mobilprofil](garten0.webp) | 24 Salbeigruppen mit verzweigten Blütenständen, variierten Höhen und Wind |

![Glacewagen vor und nach der Änderung](glace2.webp)

Weitere Prüfstellen sind [Garagen](garage2.webp), [Baum](baum2.webp), [Grill](grill2.webp), [Bühne](buehne2.webp) und [Heimtor](tor2.webp). Die Garagentore verwenden Tannenholz mit Relief und Rauheit. Die Strassenränder erhalten einen weicheren Staubübergang. Der Bühnenshader ermittelt die Ausrichtung der Trittflächen in Weltkoordinaten. Beim Grill wurden Emaille und Rauheit angepasst. Torraum und Spielfeld erhalten unterschiedliche Abnutzung und Mährichtung. Das sind Materialänderungen. Die bestehenden Gebäudekörper, Baumkronen, Wege, Fussballphysik und Kollisionsformen bleiben erhalten.

Der erste Versuch zeigte eine vom Apfelbaum verdeckte Fassade und eine verdeckte Garagenkamera. Für die Auswertung wurden die freien Kamerapositionen auf beiden Ständen benutzt. Nach Sichtprüfung der ersten Modelle wurde die [sichtbare Terrasse am Hang korrigiert](runde-haus2.webp) und der [Salbei aus dem Inneren der Sträucher an den Beetrand versetzt](runde-garten2.webp).

## Werkzeugversuche

Alle Anbieterprüfungen liefen ohne Upload privater Fotos oder Spielstände. Es wurde kein Abo abgeschlossen und kein kostenpflichtiger Generierungsauftrag versandt.

| Werkzeug | Geprüft | Ergebnis |
|---|---|---|
| [Tripo P2](https://developers.tripo3d.ai/en/docs/models-and-versions) | CLI 0.8.1, vier neutrale Textbeschreibungen, P2-20260801, PBR, Limit 8 000 und Dry-Run | Die installierte CLI verlangt schon beim Trockenlauf eine Anmeldung. Die API-Verbindung wurde vom Proxy mit 403 abgelehnt. npm markiert diese CLI-Version als veraltet. |
| [Meshy 7.5](https://docs.meshy.ai/en/api/v2/models) | CLI 1.2.0 und lokaler MCP-Server 0.7.0, initialize, tools/list und vier lokale Mehrbild-Trockenläufe | Die CLI erzeugte pro Motiv einen Request mit zwei neutralen example.org-Platzhalteradressen und PBR. Die lokale MCP-Modellliste führt 7.5 noch nicht explizit. Remote-MCP und API waren durch den Proxy gesperrt. Keine Generierung. Die lokale Funktion inspect model hat alle fünf Blender-Exporte geprüft. |
| [Pixal3D](https://github.com/TencentARC/Pixal3D) | Laufzeit und GPU geprüft | Kein installiertes Pixal3D oder PyTorch, kein CUDA-Gerät. Keine Inferenz. |
| [TRELLIS.2](https://github.com/microsoft/TRELLIS.2) | Linux und GPU geprüft | Keine NVIDIA-GPU. Das Projekt nennt mindestens 24 GB GPU-Speicher. |
| [RealityScan](https://www.realityscan.com/download) | Linux-Installation und Hardware geprüft | Keine Installation und keine NVIDIA-GPU für die Linux-Version. Kein Fotodatensatz übertragen. |
| [Poly Haven](https://polyhaven.com/license) | Katalog, Dateimetadaten und direkter Texturabruf | CONNECT vom Proxy mit 403 abgelehnt. Vorhandene CC0-Rinde Bark Brown 02 bleibt im Spiel. |
| Blender 4.3.2 und Godot 4.8 | Geometrie, UV, Vertexfarben, Import, LOD und Vergleiche im Spiel | Einziger durchgehend ausführbarer Modellierungsweg. Kein belastbarer Qualitätsvergleich mit den nicht gerenderten Cloud-Verfahren möglich. |

## Herkunft und Kosten

Die neuen Modelle sind eigene Geometrie, reproduzierbar durch das Blender-Skript. Alle Dateien enthalten je ein Mesh mit einer Oberfläche und keine Bilder, externen Verweise, Kameras oder Tonspuren. Der Shader verwendet UV-Bereiche für fünf Materialarten. Die bereits vorhandenen komprimierten Tannenholzkarten liefern Farbe, Normalen und Rauheit. [Herkunft der Holz-, Boden-, Stein- und Rindenkarten sowie MIT- und CC0-Hinweise](../../../game/world/oak/SOURCES.md). Für die neuen Modelle wurden keine fremden Bibliotheksmodelle übernommen. Die bestehenden Lizenzbedingungen des Projekts bleiben unverändert.

| Datei | Dreiecke vor Godot-LOD | Breite × Höhe × Tiefe, m |
|---|---:|---|
| Porch.glb | 1 456 | 8,67 × 1,76 × 2,34 |
| CartTrim.glb | 2 176 | 1,51 × 1,42 × 0,63 |
| CartRose.glb | 6 940 | 2,82 × 2,49 × 0,51 |
| Linen.glb | 6 480 | 0,99 × 1,06 × 0,86 |
| Sage.glb | 1 232 | 0,35 × 0,55 × 0,35 |

Gemessen mit Meshy CLI inspect model. Godot erzeugt LODs beim Import. MultiMesh bündelt Wiederholungen. Profil 0 verwendet die leichten Bestandskissen und lässt Kletterrose und Salbei weg. Die Detailprofile 1 und 2 nutzen das neue Polster. In der Wagenansicht steigen die Zeichenaufrufe bei Profil 2 von 813 auf 822, bei Profil 0 sinken sie von 353 auf 350. Einzelne Frame-Zähler sagen nichts über die reale Bildrate aus.

## Prüfungen und Grenzen

29 Python-Tests, Headless-Import und Start, world_graphics, festival_zone, world_corridor, market_walk, stage_saves, chair_landing und save_integrity wurden lokal geprüft. Der zusätzliche Test kontrolliert UV- und Farbdaten, Profilumschaltung und Rückkehr beider Wagenmodule zur Ausgangsposition. market_access und die 46 Hindernisanläufe liefen im Verlauf der Runde. Die letzte Anpassung betraf Dielen, Pflanzen und Materialabstimmung.

Der begehbare Abschnitt liegt in der vorhandenen M15. Vom Grill am Festbaum führt der Weg am Hängesessel vorbei zur Bühne. Am Haus steht der bestehende Glacewagen. Für den Marktwechsel bleibt die vorhandene Verankerung zuständig. Der kurze Testfilm steuert die reguläre Spielfigur über den virtuellen Stick. Er ist stumm und mit festen 12 Aufnahmebildern je Sekunde gerendert.

Offen bleiben die kantigen Blätter der bestehenden Hecken, die Wiederholung im Gras und die noch flache Tiefenwirkung hinter den Fenstern. Als Nächstes die Hecken im Gegenlicht mit der Gartenkamera prüfen. Ein realer Ziel-PC und ein angeschlossenes Android-Gerät fehlen. Die Freigabe für 60 bzw. 30 FPS steht aus.

## Wiederholen

Mit einem leeren Testprofil aus dem Projektstamm aufrufen. Für den alten Stand die unveränderte Vergleichsdatei aus 17a4399 vor dem Wechsel ausserhalb des Repositories sichern und deren absoluten Pfad verwenden. Die fertigen GLBs sind eingecheckt.

```sh
blender -b -t 2 -P tools/model_craft.py
export MODEL_VIEWS="$(mktemp -d)" XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path game --import
godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 1152x648 --fixed-fps 30 -s ../tools/material_views.gd --quit-after 210
XDG_DATA_HOME="$(mktemp -d)" WALK_SHOTS="$(mktemp -d)" godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 832x468 --fixed-fps 12 -s ../tools/flower_walk.gd --quit-after 160
```

Für die Dateiprüfung wurde die lokale Meshy-CLI in einem temporären Verzeichnis ausserhalb des Projekts installiert. Die Kopie der Tripo-CLI ist veraltet und gehört nicht zu den Spielabhängigkeiten. Diese Befehle prüfen die exportierten Dateien und das Anfrageformat ohne Übermittlung.

```sh
for file in game/world/craft/*.glb
do
  meshy inspect model "$file" --format json
done
meshy multi-image-to-3d create --dry-run --ai-model meshy-7.5 --enable-pbr --image-urls https://example.org/sage-front.jpg --image-urls https://example.org/sage-left.jpg
```

### Offene Forward+-Prüfung

Godot meldete Vulkan 1.4.305 mit Mesa llvmpipe. Bei 1152 × 648 wurde innerhalb von 450 Sekunden kein Kamerabild gespeichert. Ein zweiter Lauf bei 640 × 360 mit GALLIVM_PERF=nopt und drei LLVMpipe-Threads erreichte ebenfalls das Zeitlimit von 115 Sekunden. Die Ursache ist ungeklärt. Zum Wiederholen auf einem PC mit echter GPU den oben gezeigten Bildlauf mit `--rendering-method forward_plus` und dem zusätzlichen Argument `-- pc-study` am Ende starten. Dieser Lauf wählt die vier Hauptmotive in Profil 2.
