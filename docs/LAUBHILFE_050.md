# Laubhilfe im Quartier

[Spielstand 2c7f84c](https://github.com/mentihome/Quartier-drive/commit/2c7f84c2167c3f8e7f55d021a2d35eb8a887683e) · [Garten 01a mit Touch](review/laub-050/Touch-2c7f84c.mp4) · [Garten 02a mit Neustart](review/laub-050/Laub-7d14cf2.mp4) · [Vorher und nachher](review/laub-050/Garten-7d14cf2.mp4) · [Versionsanzeige](review/laub-050/Start-2c7f84c.jpg)

![Garten 02a vor und nach der Integration](review/laub-050/Garten-7d14cf2.jpg)

## Eine Runde ausprobieren

1. Mit dem Grillmeister tagsüber die Nachbarin von Garten 02a ansprechen. Die Route im Test beginnt vor dem Lesen des Briefs. Die Nachbarin kann sich im Verlauf des Tages bewegen.
2. «Kann ich dir helfen?» auswählen und «Laub blasen · Garten 02a» annehmen. Der gelbe Bläser steht beim Apfelbaum an der Zufahrt. Im Inventar stehen Gartennummer und Entfernung.
3. Beim Gerät «Bläser nehmen» antippen oder R drücken. Die Kamera zum grünen Tuch ausrichten. Am PC mit gedrückter rechter Maustaste zielen, auf dem Touchscreen rechts ziehen. Mit E oder der Aktionstaste den Motor ein- und ausschalten. Für die Lenkung WASD oder den linken Daumen benutzen.
4. Die Düse seitlich über die Laubgruppen führen. Eine Gruppe zählt erst, wenn sie den Tuchrand überquert. Bleiben direkt an den Füssen Blätter liegen, einen Schritt zurückgehen. Zum Unterbrechen R drücken oder «Ablegen» antippen. Dieselbe Figur kann das Gerät später wieder aufnehmen.

[Gerät am Ständer](review/laub-050/Aufnahme-2c7f84c.jpg) · [Luftstrom](review/laub-050/Motor-2c7f84c.jpg) · [Gesammeltes Laub](review/laub-050/Gesammelt-2c7f84c.jpg)

## Regeln und Messwerte

| Prüfung | Beobachtung |
|---|---|
| Einladung | Die sechs zugeordneten Gärten 01a bis 04a, 01b und 02b haben je einen eigenen Auftrag. Selbsthilfe ist ausgeschlossen. 03b und 04b bleiben privat. Beim ersten Haushalt ist der vorhandene Mähauftrag weiter auswählbar. |
| Bewegung | Das eigene [Blender-Modell](../tools/leaf_blower.py) hat seinen Ursprung am Griff. Die rechte Hand folgt diesem Punkt. Die 18 Gruppen enthalten je neun visuelle Blätter des vorhandenen Apfelbaum-Modells. Windgeräusch und Luftpartikel folgen dem Gerät. |
| Strahl | Richtung, Entfernung und seitlicher Abstand zur Düse bestimmen die Bewegung. Der Strahl reicht 1,60 m ab Düsenspitze. Berechnet werden die Gruppen, die einzelnen Blätter zeigen ihre Bewegung und den Auftrieb. Seitliche Grenzen halten die Gruppen auf der Arbeitsfläche. |
| Laden | Version 2 bleibt lesbar, auch ohne das optionale Feld `summer.leaves`. In der geprüften Runde waren nach einem Kaltstart 8 von 18 Gruppen gesammelt. Die zehn übrigen Positionen stimmten auf den Millimeter mit dem gespeicherten Stand überein. |
| Fehlerfälle | Schreibfehler bei der Annahme, während der Arbeit und beim Abschluss wurden mit einem ungültigen Speicherslot simuliert. Keine ungespeicherte Gutschrift. Acht beschädigte Varianten wurden verworfen. Wechsel zur anderen Figur sperrt die Bedienung bis zur Rückkehr. |
| Beziehung | In der Runde mit Begrüssung stieg die Sympathie von 0 auf 1 und erst nach vollständiger Arbeit auf 2. Die sechs separaten Touch-Runden starteten ohne vorherige Begrüssung und ergaben jeweils +1. Keine QF, kein zweites Guthaben beim Laden. Eine neue Bitte ist frühestens zwei Spieltage nach Abschluss möglich. |
| M01–M27 und N03 | Zwei zusätzliche Durchläufe mit bestehenden Gartenständen. Der Sieg brachte 120 QF, die Platzierung 50 QF. Je 27 einmalige Hauptzahlungen und 45 QF für N03. Der offene Gartenauftrag blieb über beide Tage erhalten. Nach der Rückkehr an Tag 2 wurden die letzten zehn Gruppen gesammelt. Persönliche 240 QF, 593 Club-QF und die Missionsbelohnungen blieben dabei unverändert. M03 und M21 behalten ihre eigenen Aufgaben. |

## Was die Aufnahmen zeigen

**Im ersten Durchlauf** auf 7d14cf2 ging die Figur in der normalen Welt zum Gespräch und zum Bläser, unterbrach die erste Bahn, wechselte die Rolle und nahm nach dem Neustart die Arbeit wieder auf. Das Video zu Garten 02a zeigt Ausschnitte mit Spielton. Der stille Vergleich verwendet die Linux-Spielpakete 3ffe18d und 7d14cf2, eine vorbereitete Startposition und den angenommenen Auftrag im neueren Paket. Die Kamera und die Spielerposition stimmen an vier Messpunkten überein.

**Im Folgetest** verschwand in 01a, 04a, 01b und 02b die Motortaste, sobald keine gewöhnliche Aktion in Reichweite lag. Seit 2c7f84c bleibt sie beim Führen des Geräts sichtbar. Die Aufnahme von 01a zeigt die korrigierte Bedienung. Für den Touch-Test wurden die Figuren am jeweiligen Werkzeug platziert. Die Bewegung danach verwendet den regulären virtuellen Stick, die Tasten und die Kollision der Spielfigur. Alle 18 Kombinationen aus sechs Figuren und drei Fenstergrössen erreichten 18 von 18 Gruppen. Getestet wurden 1280 × 720, 1024 × 768 und 1560 × 720 unter Linux/X11 mit synthetischen Touch-Ereignissen.

Alle Filme stammen aus Godot 4.8 mit 15 festen Aufnahmeschritten pro Sekunde. Die Gartenrunden enthalten den Spielton der Testprofile. Vergleich, Turnier und Festbühne sind stumm. Private Fotos, lokale Profile und Musikaufnahmen wurden nicht verwendet. Aufnahmegeschwindigkeit und Laufzeitmessung sind getrennt.

## Vom Quartier zum Turnier

Beim [Finale in Trubschachen](review/laub-050/Turnier-2c7f84c.mp4) lädt die Prüfroute einen vorbereiteten M25-Stand mit zwei Gruppensiegen. Sie spielt ab Anstoss mit den regulären Eingaben weiter. Drei Pässe wechseln die Spielfigur zwischen 0 und 2. Nach dem 3:0 gegen die Emmental-Freunde bestätigt die Spieloberfläche 120 QF für die Clubkasse, den Kontakt und den nächsten Auftrag M26. Der Ablauf ist automatisiert. Ein sportlicher Qualitätsvergleich braucht zusätzlich freie Partien mit menschlichen Spielern.

Ein [zweiter Turniertest](../game/tests/cup_60.gd) lief ohne Bildausgabe mit 60 Physikschritten pro Sekunde. Zwei Gruppenspiele und das Finale endeten mit einem Sieg. Im anderen Gruppenspiel gewann die KI 3:0. Nach jedem Spiel wurde der Stand neu geladen. Vor dem ersten Schritt wartete die Eingabe 6, 45 oder 120 Physikschritte. Uhr und Gegner blieben bis zum Antritt stehen. Alle neun Angriffe führten über einen Pass, eine Ballannahme und einen Schuss zum Tor.

Die [Bühnenprobe mit C08](review/laub-050/Buehne-2c7f84c.mp4) beginnt mit einem vorbereiteten M15-Stand nach der Wahl von grosser Bühne und Band. Der [Test](../game/tests/stage_reel.gd) traf alle acht Einsätze über beide Bildschirmtasten und schaltete den zweiten Platz der Setliste frei. Ohne lokale Musikdateien bleibt die Probe stumm. 260 Messungen prüften die Sicht auf die Gesichter und Füsse während der Probe. In C08 wurde zusätzlich der rechte Handkontakt am Mikrofon geprüft. Nach dem Ende der Szene übernahm wieder die Spielkamera. Die Figur lief mehr als 1,4 m weiter. Der gespeicherte Schritt 33 blieb während des Films unverändert.

### Schussrichtung im Heimderby

Mit der Standardphysik von 60 Schritten pro Sekunde prüft [der Schusstest](../tools/check_shot_aim.gd) drei Richtungen nach demselben Anlauf und derselben Ladezeit. Die neun Kombinationen ergaben bei 15, 30 und 60 simulierten Bildern pro Sekunde je Richtung denselben protokollierten Geschwindigkeitsvektor und dasselbe Ergebnis.

| Stick vor Normalisierung | Ball nach der Freigabe in m/s, X und Z | Ergebnis |
|---|---|---|
| 0,50 und −0,866 | 1,712 und −14,347 | Parade |
| 0,80 und −0,866 | 2,483 und −14,234 | Tor |
| 1,10 und −0,866 | 3,054 und −14,122 | Vorbei |

Wird auch der Physiktakt abgesenkt, können dieselben kurzen Lenkbewegungen anders ausfallen. In einer gesonderten Probe bei 15 Physikschritten traf die erste Richtung. Bei 60 Schritten hielt der Torwart. Die Aufnahme des Turniers mit reduziertem Testtakt ist damit kein Beleg für die Balance bei normalem Takt. Ohne Spielereingabe erzielte der Gegner in einem separaten Anstossversuch nach rund 5,7 Spielsekunden das erste Tor.

## Reproduktion

Die folgenden Befehle im Wurzelverzeichnis verwenden isolierte Profile. Der Touch-Test benötigt X11.

```bash
python3 -m unittest discover -s tests
bash tools/check_game.sh
bash tools/check_route.sh
bash tools/check_shot_aim.sh
bash tools/leaf-proof/check.sh
bash tools/leaf-proof/story.sh
```

Das Linux-Paket von 2c7f84c lässt sich zusätzlich mit einem Godot-4.8-Editor über den folgenden Aufruf kontrollieren. Der Treiber prüft die eingebettete Kennung vor der ersten Spieleingabe. Das Testprofil wird vorübergehend in einem leeren Verzeichnis angelegt.

```bash
python3 tools/leaf-proof/pack.py ./NEIGHBORS-0.5.0-2c7f84c.x86_64 2c7f84c2167c3f8e7f55d021a2d35eb8a887683e --rates 30 60
python3 tools/leaf-proof/pack.py ./NEIGHBORS-0.5.0-2c7f84c.x86_64 2c7f84c2167c3f8e7f55d021a2d35eb8a887683e --rates 60 30 --recover
```

## Grenzen

Die realen Kollisionen der Spielerfigur gelten weiter. Der Wind ist eine begrenzte Simulation auf den gemessenen Flächen. Gegenstände schirmen den Strahl nicht einzeln ab. Das Gerät kehrt beim Ablegen zum Ständer zurück. Beim unvorhergesehenen Prozessabbruch kann die Bewegung seit dem letzten Speicherpunkt fehlen. Während der Arbeit speichert das Spiel nach rund 0,7 Sekunden, ausserdem beim Anhalten und Ablegen. Für die Griffmessung zählt der Abstand des berechneten Handkontakts zum Griffpunkt. Der grösste gemessene Abstand nach der Aufnahme des Werkzeugs lag bei 0,005 mm oder weniger. Die Messung betrifft die stabile Griffphase. Einzelne Finger, der Übergang zum Abstellen und der Kontakt der Schuhe mit dem Boden brauchen weitere Sichtprüfungen. Regeneration und Wind reagieren bisher nicht auf das Wetter. Weitere Gärten benötigen eine Einladung. Strassenreinigung, Abfalltransport und separate Platzpflege bleiben offen.

## Abnahme des Spielstands 2c7f84c

Godot 4.8.stable.official.6b1d9928d, Spielcode `2c7f84c2167c3f8e7f55d021a2d35eb8a887683e`, Spielverzeichnis `66fdc319468438521c5597d4595e3db919789e53`, Zielbranch `integration/0.5.0` auf `c507e7498d883fa9c84985547e60067b4f535dcd`. Die späteren Nachweise ändern den Spielcode nicht.

- Lokal 29 Python-Tests, Godot-Import und Start, kompakte Oberfläche, vier getrennte Prozesse für denselben Garten, zwei komplette weitere Kampagnenpfade und die 18 Touch-Durchläufe bestanden. Die lokale Gesamtreihe mit 114 Godot-Aufrufen startete auf 7d14cf2. Während des Laufs wurde der kompakte Modus korrigiert. Import, Start, vollständige Tests und PC-Route waren auch im [separaten GitHub-Lauf](https://github.com/mentihome/Quartier-drive/actions/runs/52432119370) für 2c7f84c erfolgreich.
- Das externe Prüfskript wechselte mit dem eingebetteten Linux-Paket beim Kaltstart von 30 auf 60 Physikschritte pro Sekunde und in einer zweiten Runde von 60 auf 30. Die acht gesammelten Gruppen sowie alle übrigen Positionen blieben in beiden Richtungen erhalten. Für 60 Schritte musste das Zeitlimit des automatischen Hinwegs auf die ursprünglichen 14 Sekunden umgerechnet werden. Die Spielgeschwindigkeit blieb unverändert.
- Beim Test mit `--recover` diente der Zwischenstand als Sicherung für einen vierten Testslot. Die zugehörige Hauptdatei enthielt eine ungültige Blattposition. Das Spiel lud die Sicherung, archivierte die beschädigte Datei bytegleich und schloss den Auftrag im vierten Slot ab. Der erste Slot blieb bytegleich.
- Der [Android-Update-Test](https://github.com/mentihome/Quartier-drive/actions/runs/52432119370/job/162194182122) auf einem isolierten x86-64-Emulator hat die synthetische 0.4.0-Datei vor dem ersten Start bytegleich erhalten. Zwei Kaltstarts bestätigten Schritt 6, Figur 2, 137 QF und die Kontakte 0 und 1. Das Update auf einem echten ARM64-Gerät mit der ursprünglichen Signatur steht aus.
- Alle drei lokalen Testpakete enthalten die richtige Kennung und die importierte Bläser-Szene. Linux x86-64 hat nativ ohne Anzeige den Start, den Weg über die Garage und das Derby bis M07 sowie die 5 400 Schritte der Tour mit drei Pässen und drei Toren, Probe, C08 und M16 bestanden. In Godot mit dem eingebetteten Linux-Spielpaket wurden das Startmenü, der Ausstieg sowie der gesamte vierteilige Gartentest inklusive Speicherfehler geprüft.
- Der [Windows-Test auf GitHub](https://github.com/mentihome/Quartier-drive/actions/runs/52432119370/job/162199459163) prüfte die dort exportierte EXE ohne Bildausgabe bis C04 und in der zweiten Route bis M16. Zwei Editorprozesse prüften M01, das Beenden und den Neustart. Die lokale EXE wurde separat erzeugt und auf Kennung und Inhalt geprüft. Sie ist unsigniert. Eine Sichtprüfung unter Windows steht aus. Android ARM64 ist ein Testpaket mit der App-ID `ch.mentihome.quartierdrive`, Version 0.5.0, Code 5 und Testschlüssel. Nur ein getrenntes Testgerät ohne private Installation verwenden. Keine private App ersetzen oder deinstallieren.
- Alle zehn GitHub-Prüfungen für 2c7f84c waren erfolgreich. Die [GitHub-Grafikprüfungen](https://github.com/mentihome/Quartier-drive/actions/runs/52432119441) verwenden öffentliche Testfiguren und Software-Renderer. Die Bildqualität der künftigen Modelle von #9 und #10 sowie die Freigabe für das geforderte Referenzniveau sind offen. Kein Merge und keine Veröffentlichung.

### Bildrate im laufenden Spiel

Gemessen beim Gehen nahe der Festbühne mit dem eingebauten Messdialog, Linux/X11, Mesa llvmpipe und 768 × 432 Pixeln. Je Profil zwei Zeitfenster ohne Aufzeichnung, feste Bildrate oder VSync. Die Geometriewerte sind die Mediane des Renderzählers.

| Profil | Zeit | Bilder | FPS | p95 Bildzeit | Zeichenaufrufe | Primitive |
|---|---:|---:|---:|---:|---:|---:|
| GL Compatibility niedrig | 20,2 s | 106 | 5,2 | 278,4 ms | 383 | 459 979 |
| GL Compatibility niedrig | 20,1 s | 104 | 5,2 | 261,4 ms | 385 | 460 923 |
| Forward+ hoch | 20,8 s | 19 | 0,9 | 1 319,7 ms | 661 | 1 167 618 |
| Forward+ hoch | 20,3 s | 19 | 0,9 | 1 218,7 ms | 664 | 1 168 950 |

Die CPU berechnete auch die Grafik. Die Figur legte deshalb je nach Profil unterschiedlich viel Strecke zurück. Das Ziel von 60 FPS auf einem geeigneten PC und 30 FPS auf Android bleibt auf beiden Gerätetypen zu belegen.
