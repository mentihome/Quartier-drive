# Blickkontakt in der gemeinsamen Spielwelt

[Spielaufnahme mit 124 Bildpaaren und 6,20 Sekunden Laufzeit](https://github.com/mentihome/Quartier-drive/raw/37c388fb60aae91c2544bf45c294899fc6b4703c/docs/characters/review/dialogue.mp4) · [Vergleich in voller Auflösung](https://github.com/mentihome/Quartier-drive/raw/37c388fb60aae91c2544bf45c294899fc6b4703c/docs/characters/review/dialogue.jpg)

Links steht der bisherige öffentliche Spieler aus 30556f6, rechts der spielbare Pilot in demselben Dialog. Die Reihen zeigen die Gesprächsgeste aus der Schulterperspektive, offene Augen, den Lidschluss und das Weggehen. Die Kamera wechselt beim Übergang zur Nahaufnahme und beim Zurücktreten. Die Person am rechten Bildrand ist die zweite fiktive Testrolle.

![Godot-Spielvergleich mit vier identischen Zeitpunkten](https://github.com/mentihome/Quartier-drive/raw/37c388fb60aae91c2544bf45c294899fc6b4703c/docs/characters/review/dialogue.jpg)

## Neue M01-Spielkamera aus #8

[16 Sekunden M01 mit Pilot und unveränderter Spielkamera](https://github.com/mentihome/Quartier-drive/raw/37c388fb60aae91c2544bf45c294899fc6b4703c/docs/characters/review/pilot-m01.mp4). Nach dem Abgleich mit b09fa53 erhielt das Gespräch zwei getrennte Sprechphasen. Die Figur hebt die Hand zur Begrüssung und hört anschliessend zu. Der Ablauf aus [dialogue_reel.gd](../../../game/tests/dialogue_reel.gd) spielt M01 mit sechs Klicks, Esc und anschliessendem Weggehen. Er prüft die Rückgabe der Kamera und den gespeicherten Kontakt. 240 Bilder bei 15 Schritten pro Sekunde, 960 × 540, niedrige Detailstufe. Eine Hecke verdeckt Teile der unteren Körperhälfte. Beide Gesichter bleiben sichtbar. [Aufnahmebefehl](../../review/tour-050/README.md)

Der obere direkte Vergleich und die Leistungsmessung dokumentieren den Stand vor diesem Kamerawechsel. Zum Nachstellen der ursprünglichen Aufnahme den Vergleichsstand 5b62918 mit demselben damaligen Prüfskript verwenden. Ein erneuter Durchlauf des Blicktests mit den Sprechphasen aus b09fa53 ergab 0,18° im Median und 4,05° maximal. Der Prüfmoment für die Begrüssung liegt jetzt bei Schritt 15.

## Übergabe an die Integration

Die erste spielbare Rolle lädt aus `game/cast/adult0.res`. [Blender-Quelle und GLB neu erzeugen](../../../tools/characters/pilot/README.md). Die anderen 14 Ressourcen haben unveränderte Prüfsummen. Der Pilot ist fiktiv. Weder Fotos noch private Modelle sind in diesem Vergleich enthalten.

Der Kopf basiert auf Microsoft Rocketbox Male Adult 20 unter [MIT-Lizenz](../../../tools/characters/pilot/LICENSE-Rocketbox.md). Der Körper basiert auf MakeHuman CC0. Die beiden Augenflächen sind getrennte Teile des Gesichtsmeshs mit eigenen Drehzentren. Die Zentren ergeben sich aus der Krümmung der Oberflächen. Ober- und Unterlid bewegen sich unabhängig von den Augen. Die Figur nutzt drei zusätzliche Gelenke, 21 Clips, den bisherigen Griff, das Trikot und die bestehenden Spielaktionen. Die Haarsträhnen teilen sich das Material der Schuhe. Die Stoffkanten folgen den Oberarmen. Der Saum überdeckt den zuvor sichtbaren Hosenbund.

Die Testfigur hat 60 054 Dreiecke. Die komprimierte Spielressource wächst von 1 628 808 auf 3 199 245 Bytes. Es gibt für diesen Kopf bisher nur die mittlere Stufe. Der Kragen wirkt zu starr, die Haarkante flimmert bei Bewegung und das Mundspiel folgt keiner Sprachaufnahme. Die Gesichtsform ist kein Nachweis für die Ähnlichkeit der zwölf privaten Figuren. Keine Freigabe für den gesamten Kader oder die Zielgeräte.

## Aufnahme wiederholen

Die Kamera ist für die Prüfung gesetzt. Der Ablauf startet die normale Hauptszene, beendet das Intro, stellt eine zweite Spielfigur gegenüber und ruft die Dialog- und Bewegungsfunktionen auf. Testposition, Wetterstufe 1, Startzeit 16.13 Uhr und Blickrichtung bleiben in beiden Durchläufen gleich. Die Spielfiguren folgen der laufenden Simulation. Das Skript blendet die Bedienoberfläche ausser den Geodatenhinweisen aus. Die Aufnahmen enthalten keinen Ton. Es gibt keine nachträgliche Animation oder Zwischenbildberechnung.

```bash
work=$(mktemp -d)
mkdir "$work/film"
XDG_DATA_HOME="$work" godot --path game --audio-driver Dummy --resolution 864x486 \
  --disable-vsync --disable-render-loop --fixed-fps 20 --quit-after 210 \
  -s "$PWD/tools/characters/pilot/dialogue.gd" -- "$work/film"
ffmpeg -framerate 20 -i "$work/film/%04d.png" -an -c:v libx264 -pix_fmt yuv420p -crf 17 "$work/film.mp4"
```

Für die ältere Aufnahme dasselbe Prüfskript mit dem Spielstand 30556f6 in einem frischen Datenverzeichnis nutzen. Beide Läufe müssen `DIALOGUE PASS` ohne Skriptfehler ausgeben. Identische Schritte 18, 29, 43 und 111 bilden das Standbild. Die protokollierten Spielerpositionen, Clips und Clipzeiten stimmen über alle 124 Schritte überein. Je 20 Simulationsschritte ergeben eine Sekunde Video bei normaler Spielgeschwindigkeit.

## Gemessen und getestet

* Godot 4.8 überprüft im geladenen Modell 397 ausschliesslich an das jeweilige Auge gebundene Vertices pro Seite, 391 Einflüsse am Oberlid und 538 am Unterlid. Der Test kontrolliert Eltern, Achsen, Abstand, Gewichte und Animationsspuren.
* Ein zusätzlicher Durchlauf ohne Bildausgabe misst nach der Blickkorrektur in 54 Dialogschritten den Winkel von beiden Gelenkachsen zum Kopfzentrum des Gegenübers. Median 0,56°, grösster Wert 4,08° einschliesslich der gewollten Blickwechsel. Die Korrektur klingt beim Weggehen auf null ab. Diese Messung erfasst die Gelenke. Die optische Pupillenrichtung muss weiterhin am Bild beurteilt werden.
* Import, Start, Figurenwechsel, Schritte, Kiste, Grill, alle sechs Rollen auf den Bühnenstufen und selbstständiger Rollstuhlbesuch auf beiden Bühnen bestanden. Die Kampagne erreicht M01 bis M27 mit 27 einmaligen Auszahlungen, Turniersieg und Nachtwache N03 samt Neuladen.
* Separater Lauf ohne feste Schrittzahl mit dem eingebauten Spielmesser nach dem Intro. Zwölf aktive Modelle, Bewegung vom Startpunkt, Linux, Mesa 25.0.7 llvmpipe LLVM 19.1.7, OpenGL 3 Compatibility, 864 × 486, Stufe Mittel. Nach fünf Sekunden Aufwärmen wurden 22 Bilder in 20,1 Sekunden gezeichnet. Das ergibt 1,1 FPS mit p50 854,4 ms, p95 1265,1 ms und p99 1426,3 ms. Alle 22 Bilder dauerten länger als 100 ms. Es war kein GPU-Gerät verfügbar. Die Softwaremessung erlaubt keine Aussage über Android oder eine PC-Grafikkarte.

## Geometrischer Test nach der Übernahme in 0b1cfd0

`tests/eye_contact.gd` prüft die verformte Gesichtsoberfläche des geladenen Piloten im Clip `Talk`. Die Prüfung tastet jedes Auge mit einem Raster von 31 × 23 Strahlen im Millimeterabstand entlang der Kopfachse ab. Sie zählt Treffer auf der Augenfläche, die vor der nächsten Hautfläche liegen. Bei 0,2 s waren es im lokalen Lauf je 178, beim Lidschluss nach 40/24 s je 0 und bei 2,2 s wieder je 178. Der Test fordert beidseits mehr als 100 offene Treffer vor und nach dem Lidschluss und keinen offenen Treffer währenddessen. Er läuft im bestehenden Testprozess ohne zusätzliche Arbeit pro Spielbild. Er prüft drei Zeitpunkte aus einer Richtung. Für die Beurteilung des Bewegungsablaufs bleiben die Aufnahmen wichtig.
