# Der verdeckte Spielball im 3 gegen 3

[Spielcode 4da3110](https://github.com/mentihome/Quartier-drive/commit/4da311041426f23207141fc932784282a7a68e8e) · [Vorher und nachher](review/ballsicht-050/Ballsicht-4da3110.mp4) · [Heimderby bis M07](review/ballsicht-050/Heimderby-4da3110.mp4) · [Dribbling und Sprintpass](FLUEGELSPIEL_050.md)

Im Heimderby mit W gerade anlaufen. Hinter dem eigenen Trikot erscheint ein heller Umriss an der tatsächlichen Position des Balls. Beim Abbiegen mit D wird das schwarz-weisse Muster wieder sichtbar. Bei teilweiser Verdeckung ergänzt die Kontur nur die fehlende Seite. Dasselbe Material ist am Turnierball aktiv.

![Drei Spielmomente im Forward+-Profil](review/ballsicht-050/Forward-4da3110.jpg)

Oben verdeckt der Rücken fast den ganzen Ball. In der Mitte ist die Sicht frei. Unten läuft die Figur schräg nach vorne. Die beiden Spalten zeigen je dieselbe angehaltene Spielszene in Godot 4.8. Links ist das zusätzliche Material aus, rechts ist es an.

Der [Shader](../game/world/summer/ball_silhouette.gdshader) zeichnet die verdeckten Fragmente mit umgekehrtem Tiefentest. Die kleine Verschiebung entlang des Blickstrahls verhindert, dass die Balloberfläche selbst die Kontur auslöst. Nur der neu erstellte Spielball einer Mannschaftspartie erhält das Material. Das gemeinsame Kugelmodell bleibt unverändert. Der Shader unterscheidet keine Objektklassen. Auch ein anderer undurchsichtiger Gegenstand vor dem Ball kann die Kontur auslösen.

## Zwei verschiedene Vergleiche

Der [Videotest](../tools/wing-proof/cut.gd) spielt dieselben Eingaben zuerst auf `fab49fe58f78725d70402656ebf2c3a5107cb094` und dann auf `4da311041426f23207141fc932784282a7a68e8e`. Beide Male lief das gemeinsame Projekt mit einem eigenen leeren Profil ab dem M06-Testpunkt. Gezeigt werden dieselben 101 Bilder der jeweiligen Godot-Aufnahme aus der Bildmitte, zweifach vergrössert und in halbem Tempo wiederholt. Die eingestellten 30 Bilder pro Sekunde sind die Aufnahmefrequenz. Die Physik lief mit 60 Schritten pro Spielsekunde.

Der [Bildtest](../tools/wing-proof/visibility.gd) misst dagegen bei feststehender Kamera und unveränderter Pose im neuen Build. Pro Messpunkt erzeugt er vier Bilder. Zuerst rendert er das Spiel mit und ohne Kontur, dann ohne Ball und zum Schluss wieder mit Kontur. Innerhalb der projizierten Kugelfläche zählt eine RGB-Differenzsumme über 0,08 gegenüber der Szene ohne Ball als Bildbeitrag. Die Zahl misst den Beitrag zum Bild, keine subjektive Erkennbarkeit oder Framerate.

| Physikschritt im Test | Bildpunkte in der Projektion | GL Compatibility ohne → mit | Forward+ ohne → mit | Mobile ohne → mit |
|---|---:|---:|---:|---:|
| 50 · Anlauf | 318 | 2 → 302 | 2 → 302 | 2 → 302 |
| 56 · erster Kontakt | 329 | 11 → 311 | 11 → 311 | 11 → 311 |
| 105 · seitlich frei | 345 | 327 → 327 | 328 → 328 | 328 → 328 |
| 140 · schräg | 331 | 118 → 316 | 118 → 316 | 118 → 316 |

Alle Messungen erfolgen unter Linux mit X11 und Mesa llvmpipe bei 1280 × 720. Der Test verlangt bei freier Sicht höchstens 1 % veränderte Pixel, bei wiederholter Aufnahme höchstens 2 % Abweichung und mit aktivem Material mindestens 85 % Bildbeitrag. Bei freier Sicht blieb die Abweichung in allen drei Profilen bei null Pixeln oberhalb des Schwellwerts. Auch bei der Wiederholung traten keine messbaren Abweichungen auf. Die Verfahren prüfen nur die vier festgelegten Situationen.

## Spiel und Speicherstände

- [M06](../game/tests/wing_derby.gd) startet am Dialog beim Platz. Die Steuerung spielt zwei Pässe, darunter einen aus dem Sprint, und erzielt drei Tore. Die Partie wechselt in C04. Nach der Szene ist der Matchball freigegeben, der Filmball hat weiterhin sein ursprüngliches Material, die Kamera folgt der wieder steuerbaren Figur. Gespeichert ist Schritt 21 bei der ursprünglichen Rolle.
- [Training](../game/tests/training.gd) prüft Pass, Dribbling und Schuss ohne die zusätzliche Kontur. Beim [Turnier](../game/tests/cup_60.gd) folgen auf vier Anpfiffe neun Tore, eine Niederlage gegen die KI, vier Ladevorgänge und der Titel.
- Der native Linux-Build bestand den Weg von der Garage über den Baum bis M07 und eine zweite Route mit 5400 Schritten bis Bühnenprobe, C08 und M16. Beide Testprofile behielten ihre vorbereiteten Dateien. Bei der Laubhilfe überstanden die Gruppen den Wechsel zwischen 60 und 30 Physikschritten pro Sekunde. Der beschädigte vierte Testslot wurde archiviert und aus der Sicherung geladen. Der erste blieb bytegleich.
- Die [Paketprüfung](../tools/wing-proof/pack.py) liest die eingebettete Kennung vor dem ersten Spielzug. Dribbling und Heimderby liefen aus den exportierten Ressourcen von Windows x64, Android ARM64 und Linux x64 im Linux-Editor. In einer separaten grafischen Sitzung auf demselben Linux-System ergab der Bildtest unter GL Compatibility in jedem der drei Pakete dieselben vier Werte wie im offenen Projekt. Die Prüfung der APK umfasst ausserdem die App-ID `ch.mentihome.quartierdrive`, Version 0.5.0, Versionscode 5, Ausrichtung, Signaturen v2 und v3 sowie das gleiche Debug-Zertifikat wie bei `bc8db1c`.

## Nachspielen unter Linux

Im Repository mit Godot 4.8, einer grafischen Sitzung und einem frischen öffentlichen Checkout ausführen. Die Bildprüfung erzeugt die PNGs jeweils im neuen Testverzeichnis. Für den Pakettest ist der Pfad zum zugehörigen Build als `BINARY` zu setzen.

```bash
set -euo pipefail
python3 -m unittest discover -s tests
bash tools/check_game.sh
for METHOD in gl_compatibility forward_plus mobile; do
  export METHOD
  XDG_DATA_HOME=$(mktemp -d)
  export XDG_DATA_HOME
  echo "$XDG_DATA_HOME"
  godot --path game --display-driver x11 --audio-driver Dummy --rendering-method "$METHOD" \
    --resolution 1280x720 --fixed-fps 15 -s "$PWD/tools/wing-proof/visibility.gd" \
    --quit-after 100 2>&1 | tee "$XDG_DATA_HOME/run.log"
  grep -F "VISIBILITY PASS $METHOD" "$XDG_DATA_HOME/run.log"
  if grep -E 'ERROR:|Assertion failed|leaked at exit' "$XDG_DATA_HOME/run.log"; then exit 1; fi
done
revision=4da311041426f23207141fc932784282a7a68e8e
python3 tools/wing-proof/pack.py "$BINARY" "$revision"
python3 tools/wing-proof/pack.py "$BINARY" "$revision" --renderer gl_compatibility
```

Der zweite Film zeigt das Heimderby ohne Schnitte zwischen Anstoss, Angriffen, C04 und M07. Er enthält 335 aufeinanderfolgende Bilder aus der Godot-Aufnahme mit 15 Bildern pro Spielsekunde.

Das Spielverzeichnis hat die Git-Kennung `62d92eea50bb1c658edb81f10eef75dba698282a`. Die Integrationsbasis ist `c507e7498d883fa9c84985547e60067b4f535dcd`. Die Aufnahmen zeigen die fiktive öffentliche Besetzung und enthalten keine Tonspur.

## Offene Abnahme

Auf einem Windows-PC und einem Android-Gerät müssen die Sicht aus anderen Kamerawinkeln, die Steuerung, die Bildraten von 60 und 30 FPS und das Verhalten bei Gerätewechsel noch geprüft werden. Die Debug-APK nur auf einem getrennten Testgerät mit passendem Zertifikat verwenden. Eine private Installation und ihre Spielstände erhalten. Die Modellabnahme aus #9 und #10 sowie der Vergleich mit den privaten Referenzen bleiben offen.
