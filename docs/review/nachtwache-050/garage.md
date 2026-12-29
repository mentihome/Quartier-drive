# N03 · Die Clubtasche kommt zurück

[Vorher ansehen](garage-vorher.mp4) · [Nachher ansehen](garage-nachher.mp4) · [Nachtwache am Baum](README.md)

Die erste Figur meldet die offene Garage. Während die Spiel-Polizei kommt, übernimmt die zweite Figur. Im Auftragsbuch steht, wer die 45 QF erhalten hat. Die Vereinskasse bleibt unverändert.

| Vorher · [e87f7de](https://github.com/mentihome/Quartier-drive/commit/e87f7de63913aeb94d503349521ad4c3e47f8fe8) | Nachher · [5307680](https://github.com/mentihome/Quartier-drive/commit/5307680be89916fb415219aca0089de3f233fa1c) |
| --- | --- |
| ![Der untere Dialog verdeckt die Übergabe](abgabe-vorher.jpg) | ![Die Kamera zeigt die Tasche am Griff und nennt die meldende Figur](abgabe-nachher.jpg) |
| ![Die zweite Figur bekommt die Prämie](buchung-vorher.jpg) | ![Die ursprüngliche Figur bekommt die Prämie](buchung-nachher.jpg) |

Die beiden Aufnahmen beginnen mit öffentlichen Testfiguren in M15. Das [Aufnahmeskript](../../../tools/garage_report_reel.gd) setzt die Nacht und den Startpunkt vor der Garage. Danach verwendet es die Spielaktionen und Menütasten. Es liest die Buchung vor dem Ende aus dem gespeicherten Spielstand. Die Kamera gehört zum Spiel.

Beide Filme wurden unter Linux mit Godot 4.8, GL Compatibility und llvmpipe aufgenommen. Links lief der Inhalt der APK von e87f7de im Linux-Editor, rechts der geänderte Spielcode. Die ersten sieben schwarzen Bilder vor dem Spielstart fehlen. Die folgenden 208 Bilder laufen ohne Schnitt, mit um 31 dB angehobenem Spielton. Auf GitHub ist die Aufnahme von 1280 × 720 auf 768 × 432 verkleinert. Die feste Aufnahmefrequenz von 15 Bildern/s sagt nichts über die Leistung der Zielgeräte aus.

## Was passiert, wenn Speichern scheitert?

- Der Wechsel in die Nacht oder zum nächsten Morgen bleibt aus. Tageszeit und Wache passen weiterhin zum letzten Stand.
- Scheitert die Meldung, bleibt die Garage offen. Die Spiel-Polizei geht erst nach dem Speichern los.
- Bei einer fehlgeschlagenen Rückgabe bleiben Guthaben, Buchungen und Ruf unverändert. Die Übergabe lässt sich im Dialog und unter **Aufträge** erneut speichern. Die Anfahrt wird nach einem Neustart wiederholt.
- In V2 gibt es nur während einer laufenden Meldung das optionale Feld `summer.reporter`. Wenn es fehlt, gilt die im alten Spielstand gespeicherte Figur. Eine frühere, vor dem Speichern gewechselte Figur lässt sich nicht rekonstruieren. Bereits gutgeschriebene Beträge bleiben unverändert.

## Prüfung im gemeinsamen Projekt

Der [Regressionstest](../../../game/tests/garage_report.gd) prüft blockierte Schreibzugriffe, eine ältere Meldung ohne Rollenfeld, einen Wechsel, erneutes Laden, die Kamerarückkehr und die einmalige Auszahlung. Der Test misst den Abstand zwischen dem Griffursprung und dem Handpunkt des provisorischen Modells. Er bewertet keine Fingeranimation.

```bash
export GODOT=godot
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --headless --path game --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --headless --path game --fixed-fps 30 -s tests/garage_report.gd --quit-after 1400
export REPORT_VIEWS=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --rendering-method gl_compatibility --resolution 960x540 --fixed-fps 15 --write-movie "$REPORT_VIEWS/../n03-$$.avi" -s "$PWD/tools/garage_report_reel.gd" --quit-after 330
```

Das Modell stammt aus dem [Blender-Skript](../../../tools/garage-proof/build_bag.py). Die Tasche folgt dem Handpunkt und schwingt beim Gehen. Der geschlossene Handschuh ist für die zwei provisorischen Nebenfiguren modelliert. Diese Figuren brauchen weiterhin eigene vollständige Rigs, Gestik und eine natürliche Übergabe. Echte Stimmen, die private Besetzung und Messungen auf Windows-Grafikhardware und ARM64-Handys sind offen.
