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
