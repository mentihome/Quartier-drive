# Vom Garagenweg ins 3 gegen 3

[89,5 Sekunden im Spiel mit Live-Ton](spielweg.mp4) · [Eingabefolge und Aufzeichnung](../../../tools/quarter-proof/README.md) · [Herkunft der Effekte](../../../game/audio/effects/SOURCES.md)

Die Aufnahme entstand mit Godot 4.8 unter Linux am Spielstand
[5fe448c](https://github.com/mentihome/Quartier-drive/commit/5fe448c9a9223a5774cd9afbaf3139f69e6b0f0e).
Sie enthält die erste Baumrunde aus #32. Die fünf späteren Modelle aus
17a4399 und die Korrektur für den stummen Testtreiber sind hier noch nicht zu sehen.

| Zeit | Handlung im Spiel |
| --- | --- |
| 00:00 | Nach übersprungener Einleitung vor der Garage. Vögel, Blätter und Schritte auf dem Weg. |
| 00:28 | Am Festplatz zum Baum mit dem Turnierbrief abbiegen. |
| 00:45 | M01 mit dem Haushaltsprofi. Die erste Frage wird gewählt, die Antwort erscheint und ein Kontakt wird gespeichert. Der zweite Kontakt fehlt noch. |
| 01:08 | Freies 3 gegen 3 am Heimtor wählen. |
| 01:15 | Erste Ballberührung. Die Ballphysik meldet bis zum Ende neun Kontakte. |

Die Kamera gehört zum Spiel. Der Treiber betätigt die Bewegungs- und Dialogsteuerung.
Er setzt keine Figuren um. Der Monitor eines eigenen PulseAudio-Ausgangs lieferte
Stereo-PCM mit 48 kHz. Die Bilder tragen die Zeiten der tatsächlichen Godot-Ausgabe.
Die Videodatei verwendet 15 Bilder pro Sekunde mit Wiederholungen. Der Renderer
lieferte 215 Bilder in 89,5 Sekunden, rund 2,4 FPS bei 576 × 324 auf llvmpipe.
Die Bewegung stockt. Mehrere Schritte können direkt nacheinander hörbar werden.
Kein nachträglich eingespielter Ton. Spitzenpegel des PCM-Mitschnitts −1,1 dBFS,
nach AAC-Kodierung −1,2 dBFS. Der Mittelwert der kodierten Tonspur liegt bei −29,8 dBFS.

**Offene Abnahme** – Das Gespräch ist über Untertitel und Auswahl spielbar.
Es fehlen die Berndeutsch-Stimmen. Die Spielplatzatmosphäre ist ein generischer
Effekt. Das Material enthält keine private Sprache und keine Musik.
Kopfhörer, Android-Lautsprecher, Hardware-FPS, Trottinett sowie die Hörprobe
für Bühne und Grill bleiben offen.

## Getrennter Test von Zustand und Audio

`game/tests/quarter_sound.gd` lädt die alten zwei Lautstärkewerte, prüft vier
unabhängige Busse, den Dialogpegel, Tag und Nacht, die Holzoberfläche, Schritte,
Ballkontakt, Grillbeginn, Abbruch und Menüwechsel. Das Profil ist temporär.
`game/tests/local_speech.gd` verwendet künstliche Stille und prüft zusätzlich
die Untertitel bei stummgeschalteter Sprachspur. Diese Tests belegen keine
Sprachqualität. Der Fehler aus dem Wiederherstellungstest in ef9c3bc betraf
ein auslaufendes WAV im Dummy-Treiber. Der stumme Treiber erhält jetzt die
identischen Ereignisse und Klangquellen ohne Wiedergabeauftrag.

## Abstimmung mit #10

- [Baum, Pflaster und Hortensien mit Vergleichsfilm](https://github.com/mentihome/Quartier-drive/blob/54e150e6e988f9fbb36c2fa4d496d03d6be2d27d/docs/review/festbaum-10/abend/README.md)
- [13 Ansichten, Messungen und Rundgang der zweiten Runde](https://github.com/mentihome/Quartier-drive/blob/0ee072fbcfaee77c4ffba719f08583f4aaaa60a9/docs/review/modellprobe/README.md)

Die zweite Runde stellt die Terrasse, den Glacewagen, den Hängesessel und den
Salbei in der bestehenden Welt dar. Der Integrationstest fand beide Terrassen,
die zwei Wagenteile, das Polster und 24 Salbeigruppen. Die alten Kollisionen,
Figuren-IDs, Speicherformate und Missionsschritte bleiben erhalten.

## Vergleich der exportierten Welten

[Vorher · aba053b](https://github.com/mentihome/Quartier-drive/commit/aba053bf3dc583c1b36cfcf530a6fb79e34f0ea4) und [nachher · a199986](https://github.com/mentihome/Quartier-drive/commit/a199986617243c5c455c3348dabc2fe0370d7e33). Jeweils alle Spieldateien aus dem Verzeichnis `assets` der lokal geprüften APK, byteweise abgeglichen und über Godot 4.8 unter Linux geladen. M15 um 19 Uhr mit aufgebauter Bühne, 960 × 540, GL Compatibility auf llvmpipe. Die 13 Kameratransformationen aus [material_views.gd](../../../tools/material_views.gd) stimmen paarweise überein. Die Bilder sind unveränderte Godot-JPEGs. Für den Vergleich sind die Kameras fest, die Welt läuft weiter. Der Treiber konvertierte ETC2-Texturen für die Anzeige in RGBA8. Diese Bilder prüfen die Geometrie und die Einbindung, die Laufzeit auf dem Telefon bleibt offen.

| Ansicht | Profil | aba053b | a199986 | Zeichenaufrufe vorher → nachher | Primitive vorher → nachher |
| --- | --- | --- | --- | --- | --- |
| Glacewagen | Hoch | [Vorher](aba053b/glace2.jpg) | [Nachher](a199986/glace2.jpg) | 815 → 823 | 1339420 → 1359088 |
| Festbaum | Hoch | [Vorher](aba053b/baum2.jpg) | [Nachher](a199986/baum2.jpg) | 772 → 774 | 1765259 → 1798791 |
| Hängesessel | Hoch | [Vorher](aba053b/sitz2.jpg) | [Nachher](a199986/sitz2.jpg) | 670 → 660 | 1013196 → 1030724 |
| Salbeibeet | Hoch | [Vorher](aba053b/garten2.jpg) | [Nachher](a199986/garten2.jpg) | 571 → 561 | 818522 → 836658 |
| Terrasse | Hoch | [Vorher](aba053b/haus2.jpg) | [Nachher](a199986/haus2.jpg) | 366 → 369 | 292587 → 296955 |
| Garage | Hoch | [Vorher](aba053b/garage2.jpg) | [Nachher](a199986/garage2.jpg) | 728 → 729 | 1166442 → 1166734 |
| Grill | Hoch | [Vorher](aba053b/grill2.jpg) | [Nachher](a199986/grill2.jpg) | 801 → 798 | 1775783 → 1807987 |
| Bühne | Hoch | [Vorher](aba053b/buehne2.jpg) | [Nachher](a199986/buehne2.jpg) | 553 → 545 | 802599 → 812079 |
| Heimtor | Hoch | [Vorher](aba053b/tor2.jpg) | [Nachher](a199986/tor2.jpg) | 932 → 931 | 1428555 → 1433527 |
| Glacewagen | Mobil | [Vorher](aba053b/glace0.jpg) | [Nachher](a199986/glace0.jpg) | 347 → 349 | 376796 → 379204 |
| Hängesessel | Mobil | [Vorher](aba053b/sitz0.jpg) | [Nachher](a199986/sitz0.jpg) | 331 → 332 | 309017 → 309337 |
| Salbeibeet | Mobil | [Vorher](aba053b/garten0.jpg) | [Nachher](a199986/garten0.jpg) | 202 → 204 | 189475 → 189971 |
| Terrasse | Mobil | [Vorher](aba053b/haus0.jpg) | [Nachher](a199986/haus0.jpg) | 230 → 232 | 89920 → 91608 |

Die zusätzlichen Details kosten Geometrie. Sichtweite und Detailstufe sind besonders am Glacewagen und im Garten auf echter Hardware zu prüfen. Die Zähler sind Momentwerte je Ansicht.
