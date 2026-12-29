# N02 · Wache am Baum

[Durchgehenden Godot-Film ansehen](nachtwache.mp4) · [Spielweg](../../../STORY.md#n02--wache-am-baum) · [Missionsdaten](../../../game/world/MISSION_REGISTRY.json)

Die Wache beginnt nach M03 über **Aufträge → Nachtwache starten**. Am Festbaum teilt eine erwachsene Figur die Arbeit mit dir. Du wählst die Startecke der Wiese oder den Wäscheplatz. Die Antwort steckt im Modell der Laterne. Zähle die breiten Streifen, markiere die lockere Halterung und melde dich am Baum zurück. Eine falsche Antwort erlaubt einen zweiten Blick. Ein Punkt Zusammenhalt wird beim Abschluss gespeichert. Du kannst auch direkt zur Garage gehen. Dort bleibt es bei der eigenen Vergütung von N03.

![Am Baum teilt ein Erwachsener die Wache ein](tree-detail.jpg)

[Weiter zur Garage mit N03, Figurenwechsel und Buchungen](garage.md)

## Vorher und nachher

Alle Bilder zeigen dieselben drei Standorte in der gemeinsamen Welt zur gleichen Uhrzeit. Links läuft der Spielinhalt aus der APK [cf9568e](https://github.com/mentihome/Quartier-drive/commit/cf9568eceea4eecbee18018f729a872f04fa55d1) mit Godot unter Linux, rechts der lokale Spielstand [6d3a0ff](https://github.com/mentihome/Quartier-drive/commit/6d3a0ffd80eb8b08c385c856d56effeebb5a569f). Für diese Einzelbilder setzt [night_views.gd](../../../tools/night_views.gd) die Startposition, M15 und den jeweiligen Auftrag. Die Figur, das Licht, die Kamera und die Eingabeoberfläche gehören zum Spiel.

| Vorher | Nachher |
| --- | --- |
| ![Festbaum ohne Wache](tree-vorher.jpg) | ![Erwachsene Wache am Weg](tree-nachher.jpg) |
| ![Fahne ohne Laterne](gate-vorher.jpg) | ![Laterne an der Startfahne](gate-nachher.jpg) |
| ![Wäscheplatz vor der Änderung](line-vorher.jpg) | ![Laterne am linken Pfosten der Wäscheleine](line-nachher.jpg) |

An der Wäscheleine verdeckt die Spielfigur in dieser Schulteransicht einen Teil der Laterne. **Prüfen** wechselt zur Nahaufnahme. Die Welt bleibt dieselbe. Der Antwortbereich lässt die Streifen frei. Nach der Antwort kehrt der Blick zur Spielfigur zurück.

| Startfahne | Wäscheleine |
| --- | --- |
| ![Zwei dunkle Bänder](gate-detail.jpg) | ![Ein dunkles Band](line-detail.jpg) |

## Was geprüft wurde

- [Beide Wege](../../../game/tests/night_watch.gd) mit künstlicher M15-Ausgangslage, Bewegung über die Spielsteuerung, falscher Antwort, Wiederholung, Figurenwechsel, Tageswechsel, drei geblockten Schreibvorgängen und drei neu geladenen Spielszenen je Weg. Bei einem Schreibfehler bleibt das letzte gültige Ziel erhalten. Ein altes V2-Profil braucht keinen Eintrag `patrol`.
- Im Durchlauf über die Fahne folgen der Gang zur Garage, die Meldung, Laden während der Reaktion, eine weitere Wiederaufnahme und genau 45 QF für N03. Beim zweiten Weg ist N03 bereits als erledigt vorbelegt. Der reguläre Kampagnentest behält seinen direkten Weg zur Garage.
- [Touch](../../../tools/night_touch.gd) in drei Linux-Fenstern mit 960 × 720, 1280 × 720 und 1560 × 720 Pixeln. Je elf simulierte Berührungen durch die Eingabeverarbeitung bis zur Rückmeldung am Baum. Die logische Oberfläche bleibt 1280 × 720. Die Umrechnung berücksichtigt die schwarzen Ränder.
- Die Handlung konkretisiert den freiwilligen Wachdienst aus dem [Kampagnenkonzept](../../story/CAMPAIGN.md). Laternen, Streifen und der eine Punkt Zusammenhalt sind Entscheidungen für diese Umsetzung. Dot kann die Texte einschliesslich der Antworten im [lokalen Paket](../../dot.example.json) austauschen.

## Was der Film zeigt

[Die durchgehende Aufnahme](nachtwache.mp4) beginnt in M15 vor dem Festbaum am Abend.
Die Teststeuerung öffnet die Aufträge, startet die Nacht, geht zum Gespräch, sucht
die Laterne an der Fahne, meldet die Beobachtung und gibt die Figur wieder frei.
Dabei bleibt N03 an der Garage offen. Der Film endet vor dieser separaten Mission.
[Das Skript](../../../tools/night_reel.gd) setzt nur die Ausgangslage. Es bewegt
die Spielfigur über die normale Steuerung und betätigt die Schaltflächen.

Godot 4.8 auf Linux, GL Compatibility, Stufe 2, Mesa llvmpipe. Das Original
misst 1280 × 720 Pixel. Für GitHub wurde es auf 768 × 432 Pixel verkleinert.
Die ersten vier schwarzen Bilder vor dem Spiel wurden entfernt. Der Spielton
wurde um 31 dB angehoben. Keine Musik und keine nachträgliche Tonspur.
Die 15 festen Bilder pro Sekunde legen die Filmdauer fest. Für die Berechnung
der 34,6 Sekunden brauchte der Software-Renderer etwa acht Minuten.

## Aufnahme wiederholen

In einem öffentlichen Checkout ohne private Dateien, mit Godot 4.8 und einem X11-Bildschirm unter Linux. Jeder Aufruf erhält ein eigenes Profil.

```bash
export GODOT=godot
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --headless --path game --editor --import --quit
for post in gate line; do
  XDG_DATA_HOME=$(mktemp -d) "$GODOT" --headless --path game --fixed-fps 30 -s tests/night_watch.gd --quit-after 2800 -- "--$post"
done
for size in 960x720 1280x720 1560x720; do
  XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --resolution "$size" --rendering-method gl_compatibility --fixed-fps 30 -s "$PWD/tools/night_touch.gd" --quit-after 2200
done
export NIGHT_VIEWS=$(mktemp -d) NIGHT_INSERTS=1
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --rendering-method gl_compatibility --resolution 960x540 --fixed-fps 30 -s "$PWD/tools/night_views.gd" --quit-after 160
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --rendering-method gl_compatibility --resolution 960x540 --fixed-fps 15 --write-movie "$NIGHT_VIEWS/n02.avi" -s "$PWD/tools/night_reel.gd" --quit-after 620
```

Die Aufnahmen verwenden die öffentlichen Testfiguren. Gespräche sind als Text zu sehen. Offen sind die Sprachaufnahmen, die Prüfung auf einem ARM64-Telefon und einem Windows-PC mit GPU, die private Besetzung, der Vergleich mit den Zielbildern und die vier übrigen Nachtmissionen.
