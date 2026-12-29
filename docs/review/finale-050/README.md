# M27 · Eine Bühne für alle

Am Festplatz nahe der Bühne **Benutzen** drücken. Wer mit einer bestimmten Figur auftreten möchte, kann vor dem Dialog die eigene Figur wechseln. Die drei Vorschläge berücksichtigen Mannschaft, Freundschaft und Vertrauen. Ein verletzter Nachbar braucht Abstand. Wenn alle fünf absagen, lässt sich der Sommer mit einem Solo abschliessen.

[Vorher · Festdekoration](vorher.mp4) · [Nachher · Wahl, Schlussfilm und Rückkehr](nachher.mp4) · [Schriftprüfung in Chromium](web.md)

| Vorher · 3f2794e | Nachher · 861a10d |
| --- | --- |
| ![Dialog vor der letzten Timingrunde](alt.jpg) | ![Besetzung und erspielte Setlist](wahl.jpg) |
| ![Dekoration zum Abschluss](timing.jpg) | ![Abschlussduett auf der grossen Bühne](duett.jpg) |

## Was der Sommer verändert

| Turniersieg | Platzierung |
| --- | --- |
| ![Wanderpokal neben der Festkasse](preis.jpg) | ![Bronzemedaille mit Vereinsband](medaille.jpg) |

- C16 zeigt den Preis für das Turnierergebnis. M25 bleibt für das Siegergeld verantwortlich. Beim Fest gibt es keine zweite Turnierprämie.
- Am Grill erinnert der Dialog an die Hilfe beim Mähen. Die Kasse und der Begleittext greifen die Suche und den Entscheid in M20 auf. Bei Verlust wird die Kasse als Ersatzkasse bezeichnet.
- Bühnenbreite, Ausstattung und Zahl der freigeschalteten Plätze folgen dem gebauten und geprobten Programm. Mit lokal autorisierten Frescoflow-Dateien erscheint die Songwahl. Wenn der lokale Titelsong lief, kehrt er beim Abspann zurück. In den öffentlichen Aufnahmen fehlt die Musik.
- Die zweite Bühne bleibt ein Scherz zwischen zwei Erwachsenen. Für ihre beiden Sätze sind unter `user://speech/` die optionalen Dateien `C16.space.wav` und `C16.no.wav` vorgesehen. Eine Änderung in [Dots Textvorlage](../../dot.example.json) unterdrückt die alte Aufnahme. Die Auswahlhilfe, der Grill und die Kasse sind Textdialoge.

![Im Publikum am unteren Bühnenrand](publikum.jpg)

## Was gespeichert wird

Der letzte Schritt bleibt `M27.game.party`. Nach der Besetzungswahl speichert das Spiel die Ausführung der Aktivität, 3 Ruf, die reguläre Missionsprämie von 10 Ruf, 5 QF für den FC und die öffentlichen Rollenindizes in einem Durchgang. `M27-lead` und `M27-duet` sind optionale Einträge in `summer.choices`. Der Wert −1 im zweiten Feld steht für ein Solo. Alte abgeschlossene V2-Spielstände ohne Besetzung zeigen beim Wiederholen die aktuelle Rolle und ihre Nachbarrolle. Ein fehlgeschlagener Schreibzugriff lässt M27 offen. Die Wahl lässt sich wiederholen.

Der 29-sekündige Film beginnt nach erfolgreicher Speicherung. Pause und Überspringen ändern die Buchung nicht. Im freien Spiel kann man am Festplatz **Schlussfilm ansehen** wählen. Es gibt dafür weder Erfahrung noch Geld. Die reguläre Festaktivität bleibt daneben verfügbar.

## Testweg

- [Gesamtdurchlauf](../../../game/tests/campaign_walk.gd) auf 861a10d mit simulierten Eingaben unter Godot 4.8 und 15 festen Simulationsschritten pro Sekunde. Beide Wege starteten neu und erreichten M27, Filmende, Neustart, freie Bewegung und N03. Die 27 Hauptaufträge wurden je einmal gebucht. Turnierpreis 120 QF bei Sieg, 50 QF auf dem geprüften Platzierungsweg. N03 brachte nach erneutem Laden 45 QF.
- [Einzeltest](../../../game/tests/finale.gd) mit vorbereitetem letzten Schritt, absichtlich blockierter temporärer Datei, zweitem Vorschlag, Pause, Überspringen, Neuladen, Figurenwechsel, Wiederholung, älterem Speicherformat und Solo. [Sprachtest](../../../game/tests/local_speech.gd) mit künstlicher Stille für beide Rollen, Untertiteln, Sprecherwechsel und abweichender Textvorlage.
- Für jede Zeile einen leeren Benutzerordner nutzen, im Projektstamm mit einer Godot-4.8-Installation im Suchpfad ausführen.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/campaign_walk.gd
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/campaign_walk.gd -- --placement
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/finale.gd --quit-after 1200
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --max-fps 60 -s tests/local_speech.gd --quit-after 10000
```

## Exportprüfung zum ersten Spielstand

[GitHub Actions 52545466775](https://github.com/mentihome/Quartier-drive/actions/runs/52545466775) baute den gemeinsamen Prüfstand f199f74 mit PR-Kopf 861a10d, vor der späteren Schriftkorrektur. Der Windows-Export bestand ohne Grafik die Spielroute bis M07 und die Festtour mit drei Pässen, drei Toren, Probe und Film bis M16. Der Windows-Lauf prüfte ausserdem Abbruch, Schreibfehler, Wiederholung und erneutes Öffnen von Speicherplatz 2. Auf dem Android-x86-64-Emulator blieb beim Update von 0.4.0 zweimal Schritt 6 mit Rollenindex 2, 137 QF und den Kontakten 0 und 1 erhalten. Die 27 Missionen liefen in den isolierten Godot-Tests. Eine vollständige Kampagne auf Windows oder Android ist damit weiterhin offen.

## Aufnahmen und Grenzen

Der [Aufnahmetest](../../../game/tests/final_reel.gd) setzt für die Vergleichbarkeit den letzten Schritt, das Team, den Ort, den Zeitpunkt und die Vorgeschichte. Er benutzt die Spielaktion, wählt die erste Schaltfläche, wartet bis zum Ende, prüft die Buchung und bewegt die Figur wieder. Der Vorher-Film benutzt die Daten aus der APK von 3f2794e unter Linux. Der Nachher-Film stammt aus dem Projektstand von 861a10d. Die Medaille stammt aus einem separaten Godot-Durchlauf mit kleiner Bühne und Platzierung. Für die Aufnahmen liefen GL Compatibility und Mesa llvmpipe. Die Bildrate des Movie Writers ist vorgegeben. Sie ist keine Messung der Geräteleistung.

```sh
out=$(mktemp -d)
mkdir "$out/views"
XDG_DATA_HOME=$(mktemp -d) FINAL_VIEWS="$out/views" godot --path game --audio-driver Dummy --rendering-method gl_compatibility --resolution 960x540 --disable-vsync --fixed-fps 15 --write-movie "$out/fest.avi" -s tests/final_reel.gd --quit-after 620
```

Offen bleiben der visuelle Abgleich mit den privaten Referenzen, die natürliche Mimik beim Lachen, das zweite Mikrofon als Kontaktziel, die Abnahme mit dem nächsten Kader, ein echter Musikdurchlauf und die Bildraten auf Zielgeräten. Der Film setzt für die Feier Abendlicht und stellt danach die Tagesdarstellung wieder her. Er verändert die Spieluhr nicht.
