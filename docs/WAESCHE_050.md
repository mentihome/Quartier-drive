# Wäschehilfe im Quartier

[NEIGHBORS 0.5.0 · Spielcode 3ffe18d](https://github.com/mentihome/Quartier-drive/commit/3ffe18d81f5fa34b242c4d0509d9cc77c9578d60) · [Vergleich mit bc3f35c](review/linen-050/Leine-3ffe18d.mp4) · [Beide Haushalte im Spiel](review/linen-050/Waesche-3ffe18d.mp4)

![An der Leine](review/linen-050/Klammern-3ffe18d.jpg)

[Keller](review/linen-050/Keller-3ffe18d.jpg) · [Regen](review/linen-050/Regen-3ffe18d.jpg) · [Versionsanzeige](review/linen-050/Start-3ffe18d.jpg)

## So spielt man die Runde

1. Tagsüber mit freien Händen im normalen Spiel Haus 1 betreten. Mit der zweiten Erwachsenenfigur hilfst du hier einer anderen Familie. In der Wohnung rechts zur grünen Tür gehen und **Keller** antippen oder **E** drücken.
2. Am Tisch neben der Maschine **Korb mitnehmen** wählen. Über die Ausgangstür gelangst du zurück in die Wohnung und von da ins Quartier. Falls du den Auftrag verschieben willst, stell den vollen Korb am selben Tisch zurück.
3. Das hellblaue Rechteck mit weissem Strich auf der Karte zeigt den Weg zur Leine neben der Werkstatt. Dort am linken Ende den Korb abstellen. Geh zu einem freien Klammerpaar und wähle **Hängen**. Du kannst auf beiden Seiten der Leine arbeiten.
4. Jedes der vier Tücher braucht zwei Spielminuten. Wer bei Regen oder nachts aufhängt, wartet vier. Der Zeitpunkt beim Aufhängen zählt. Während der Wartezeit kannst du andere Aufträge spielen und die Figur wechseln. Nach dem Wechsel gehört die Wäsche weiterhin der ursprünglichen Figur.
5. Sobald das Tuch hell ist, lässt es sich mit **Falten** abnehmen. Hol alle vier Tücher im Korb und bring sie an denselben Kellertisch zurück. Für Hilfe in einem fremden Haushalt gibt es einmalig einen Sympathiepunkt bis zum Höchstwert 100. Der eigene Haushalt erhält keine Gutschrift. Die Geldbörsen und das Vereinsgeld bleiben gleich.

Die Leine fasst einen Auftrag. Der Haushalt hat frühestens zwei Spieltage nach der Rückgabe wieder Wäsche. Die bestehende Korbmission in der Küche, der Picknickkorb und die Suche nach dem blauen Wimpel haben eigene Kennungen.

## Was im Test passiert ist

| Spielweg | Ergebnis |
|---|---|
| Haus 1, zweite Erwachsenenfigur | Korb im Keller aufgenommen, zweimal aufgehängt, Figur gewechselt, nach Neustart fortgesetzt, vier Teile gefaltet und im selben Keller abgegeben. Ein absichtlich gesperrter Schreibversuch liess Korb und Sympathie unverändert. Nach der erfolgreichen Rückgabe und einem Neustart blieb es bei einem Punkt. |
| Haus 2, dritte Erwachsenenfigur | Gegenseite der Leine, unterbrochener Griff, Regen am Zeitlimit 19.59 Uhr. Die Tücher trockneten bei angehaltener Story-Uhr weiter. Nach zwei Minuten blieb der letzte Griff gesperrt. Nach vier Minuten waren alle Teile trocken. |
| Haus 3 und 4 | In drei Fensterformaten per simuliertem Touch die Tür benutzt, in den Keller gegangen, Korb angenommen, zurückgestellt und das Haus verlassen. Kein Punkt und keine Zahlung. Die Startposition vor dem Haus war gesetzt. |
| Griffe | 32 Messungen an den Klammern aus zwei vollständigen Runden und zwölf aus einer separaten Prüfung der sechs Erwachsenen. Maximaler Abstand zum Klammerzentrum im Testzeitpunkt unter 1,5 cm. Vier Handpositionen an Korbgriffen lagen innerhalb eines Millimeters. Die Messungen betreffen die Handflächen am Kontaktzeitpunkt. |
| Speichern | Der Leser berücksichtigt ältere Spielstände ohne Wäschefelder. Falsche Rollen, fehlende Gegenstände, ungültige Stockwerke, nicht plausible Zeitstempel und unvollständig gefaltete Rückgaben wurden abgewiesen. |
| Angefangener Auftrag | Mit zwei Teilen auf der Leine zur ersten Rolle gewechselt, M01 bis M27 mit Turniersieg und N03 durchgespielt, danach Rolle zurückgewechselt. Am zweiten Tag die Arbeit fortgesetzt und den Korb abgegeben. Sympathie stieg von 0 auf 1, das Vereinsgeld blieb bei 593 QF. |
| Erledigter Auftrag | Nach der Rückgabe aus dem Keller gestartet, Platzierungsweg bis M27 und N03 gespielt. Die Rückgabe blieb gespeichert und die Wiederholungssperre am Folgetag aktiv. |

## Wiederholen

Godot 4.8 stable und die öffentlichen Testfiguren verwenden. Im Repository-Stamm auf Linux ausführen. Falls Godot anders heisst, die Variable `GODOT` auf den vollständigen Pfad setzen.

```bash
python3 -m unittest discover -s tests
bash tools/check_game.sh
bash tools/linen-proof/check.sh --touch
```

Der dritte Aufruf legt ausschliesslich neue Testprofile an und protokolliert deren Verzeichnis. Er kopiert zwei Spielstände der ersten Runde in getrennte Testprofile. Es werden weder Geld noch Storyfortschritt gesetzt. Ohne X11 kann man `--touch` weglassen. In den beiden langen Läufen werden Ziele und Dialogentscheidungen über den bestehenden Kampagnentest bedient. Im zweiten Haushalt stellt die separate Prüfung Regen und die Uhrgrenze gezielt ein.

## Bild und Ton

![Gleiche Kamera vor und nach der Änderung](review/linen-050/Leine-3ffe18d.jpg)

Der stumme Vergleich zeigt die Laufstrecke an der ruhenden Leine in den beiden Linux-Spielpaketen. Godot 4.8 lud jeweils das eingebettete Paket. An vier Stellen wurden Spieler- und Kamerapositionen protokolliert. Beide Reihen stimmten überein.

Die 67,9 Sekunden lange Spielaufnahme zeigt Ausschnitte aus dem normalen Spiel in chronologischer Reihenfolge. Eingaben sind automatisiert. Laufwege, Wartezeiten und Neustarts sind gekürzt. Für die Lesbarkeit bleibt die Bestätigung bei beiden Rückgaben knapp anderthalb Sekunden stehen. Bild und Spielgeräusche stammen aus Godot. Der Ton ist um 15 dB angehoben und begrenzt. Die Klammern und das Rascheln sind synthetisierte Effekte ohne Musik. Die Aufnahmerate von 15 Bildern pro Sekunde ist für den Film festgelegt und erlaubt keine Leistungsaussage.

## Technische Grenzen

Die Keller nutzen vorhandene Materialien, die Korbgeometrie aus dem eigenen Marktmodell und eine separat geladene Ausstattung. Der Kellerzugang wechselt den Raum. Modellierte Treppen, ein durchgehender Griff vom Korb bis zur Leine, der Kontakt einzelner Finger und die visuelle Endabnahme mit den endgültigen Modellen von #9 und #10 stehen aus. Die Stoffbewegung ist ein Shader. Wetteränderungen nach dem Aufhängen berechnen die Trockenzeit nicht neu. Kein reales Android-Gerät und keine dedizierte PC-Grafikkarte waren angeschlossen.

## Prüfstand für 3ffe18d

Der [Buildlauf](https://github.com/mentihome/Quartier-drive/actions/runs/52424935341) und die [Kameraprüfung](https://github.com/mentihome/Quartier-drive/actions/runs/52424935335) bestanden zusammen zehn Prüfungen. GitHub testete 38615d2 auf Basis c507e74. Sein Dateibaum stimmt mit 3ffe18d überein. Die Testskripte und die Dokumentation dieses Nachweises liegen ausserhalb von game/.

- Lokal bestanden 29 Python-Tests und 110 Godot-Aufrufe einschliesslich Import, Start und vier regulären Kampagnenläufen bis M27 und N03. Die beiden Zusatzläufe mit der Wäsche kommen separat hinzu. In allen sechs Läufen wurde jede Hauptmission einmal abgerechnet.
- Die exportierten Spielrouten auf [Windows](https://github.com/mentihome/Quartier-drive/actions/runs/52424935341/job/162175373819) und Linux liefen ohne Bildausgabe bis M07 beziehungsweise M16. Die zwei Routen umfassen das Derby, drei Pässe, drei Tore, die Probe und die Rückkehr aus den Filmszenen. Die Menüaufnahme stammt aus dem in Godot geladenen Linux-Paket. Der erste direkte Aufruf der Linux-Datei mit einem externen Menütreiber endete am Zeitlimit.
- Der [Android-Test](https://github.com/mentihome/Quartier-drive/actions/runs/52424935341/job/162170252303) verwendete ein x86-64-Testgerät im Emulator und einen künstlichen 0.4.0-Spielstand. Das Update erhielt die Datei vor dem ersten Start bytegleich. Zwei Kaltstarts behielten Schritt 6, Figur 2, 137 QF und beide Kontakte. Die lokale ARM64-APK verwendet einen Testschlüssel. Für sie ein separates Testgerät ohne private Installation verwenden.
- Die Messung im laufenden Spiel auf Linux mit Mesa-Softwaregrafik bei 768 × 432 Pixeln ergab 4,7 und 5,4 FPS mit GL Compatibility sowie 1,0 und 1,0 FPS mit Forward+. Der Hardwarevergleich mit einem geeigneten PC und einem Android-Handy steht aus. Es gab keinen Merge und keine Freigabe.
