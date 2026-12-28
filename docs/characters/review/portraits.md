# Figurenprüfung #9 · Gesichter und Bewegung

**Zwischenstand im gemeinsamen Spiel.** Diese Prüfung verwendet ausschliesslich die drei fiktiven Rollen der Pipeline. Sie belegt keine Ähnlichkeit mit realen Personen. Das Referenzniveau ist noch nicht erreicht.

[Porträts](pair-face.jpg) · [Ganzkörper](pair-front.jpg) · [Profile](pair-side.jpg) · [Spielaufnahme vorher](previous.mp4) · [Spielaufnahme nachher](gait.mp4)

![Jeweils links das vorige Modell und rechts der neue Export](pair-face.jpg)

## Was sich sichtbar geändert hat

Die Iris ist jetzt Teil einer gewölbten Fläche. Beim ersten Durchlauf ragte die Fläche sichtbar unter den Lidern hervor. Die zweite Fassung begrenzt sie auf die Lidöffnung. Die Brauen folgen per Strahltest der Stirn. Die feinsten Haare entfallen ab der mittleren Detailstufe. Der Dutt hat gedrehte Strähnen. Der Bart hat eine dichtere Grundfarbe, einzelne Stoppeln bleiben bei Bewegung unruhig. Der Generator berechnet lokale Verschattung auf Haut und Stoff vor dem Export. Die Beleuchtung der Welt ist unverändert. Mundwinkel, Sprechpausen, Nicken und Oberkörperbewegung wurden angepasst.

## Aufnahmebedingungen

Blender 4.3.2, Godot 4.8 Stable, `res://world/main.tscn`, OpenGL Compatibility mit Mesa llvmpipe. Die Bildpaare zeigen links die GLBs aus `83a8c3c` und rechts die neue Geometrie, beide im neuen Shader. Die gleiche Kamera zeigt die sitzende Rolle in beiden Spalten auf angepasster Höhe. Die Aufnahmen zeigen vollständige, verkleinerte Kamerabilder. Die zwei stummen Vergleichsfilme verwenden jeweils den zugehörigen Shader, dieselbe gesteuerte Eingabefolge und dieselbe Testkamera. Hintergrundfiguren können sich bewegen. Die Zeitbasis von 20 Bildern pro Sekunde ist für die Aufnahme festgesetzt und keine Leistungsmessung.

Eine echte Kamera aus dem laufenden Spiel filmt das Gehen, Greifen, Tragen, Abstellen, Rennen und Gespräch mit der Rollstuhlrolle. Die Szene verwendet eine vorgegebene Begegnung und eine geskriptete Kamerafahrt. Die Bildpaare und Vergleichsfilme stammen aus dem Figurenbranch auf #17. Die geänderte Platzierung aus #10 gehört nicht zu diesem Bildvergleich.

## Geometrie

| Fiktive Rolle | Nah | Mittel | Fern |
| --- | ---: | ---: | ---: |
| A | 132124 | 54655 | 13680 |
| B | 121683 | 51021 | 12580 |
| C mit Rollstuhl | 115759 | 50505 | 15217 |

Die Werte zählen Dreiecke aller GLB-Primitives einschliesslich Zubehör. Gegenüber dem ersten neuen Export entfallen bei Mittel und Fern je 1694 bis 1750 Dreiecke. Gegenüber `83a8c3c` bleibt ein Mehraufwand. Die fernste Stufe ist noch zu überprüfen, wenn alle zwölf Rollen gleichzeitig sichtbar sind.

## Bewegungsmessung

Für die Standphase der Erwachsenen tastet Godot beide Fussgelenke eines importierten Clips an je 21 Zeitpunkten ab. Als Sollwert dient die geradlinige Strecke aus der Zykluslänge des Profils bei konstanter Geschwindigkeit. Verglichen wird die maximale dreidimensionale Differenz zum Soll ab Beginn der Standphase. Das ist ein Test des Animationsexports ohne Kollisionen, Beschleunigung oder Hänge. Er misst weder den Abstand der Schuhsohle zum Boden noch den Schlupf in jeder Spielsituation.

| Maximum über beide Seiten und alle drei Detailstufen | A vorher | A neu | B vorher | B neu |
| --- | ---: | ---: | ---: | ---: |
| Gehen | 18,3 mm | 1,9 mm | 21,1 mm | 3,4 mm |
| Rennen | 72,6 mm | 4,0 mm | 69,5 mm | 5,1 mm |

Der Lauf vor der Gangkorrektur nutzte 54 % bzw. 26 % Standphase. An den interpolierten Rändern wurde der Fuss schon angehoben. Die neuen 50 % bzw. 30 % legen die Grenzen auf ganze Frames. Die Hüfte sitzt im Lauf etwas tiefer, damit das Bein die Zielposition erreichen kann. Die Phasen gelten für die zwei Erwachsenen, die sitzende Rolle folgt ihrem eigenen Profil.

## Nachvollziehen

Aus einem sauberen temporären Checkout mit Godot 4.8, Blender 4.3.2, Python, FFmpeg und Xvfb erzeugt `xvfb-run -a bash tools/characters/review.sh after` die neuen GLBs, testet sie und nimmt die gemeinsame Szene auf. Der Ablauf lädt öffentliche MakeHuman-Basisdaten zum Bauen. Zum Spielen ist dieser Download nicht nötig. Für die linke Bildspalte den Generator aus `83a8c3c` bei derselben Kameraführung und aktuellem Shader verwenden. Der ältere Modus `before` bezieht sich weiterhin auf die erste Projektbasis aus #17.

- Die 11 Python-Tests und die 14 Godot-Testgruppen prüfen unter anderem Spielstände, Story, Turnier, Steuerung und Durchgänge.
- Der Test mit drei geladenen Figuren prüft unter anderem Rollenwechsel, Transport, Blickziel und die Route des Rollstuhls. Der separate Importtest prüft die tatsächliche Bewegung von Kiefer und Lid aller neun GLBs sowie die Standphase bei den sechs gehfähigen Exporten. Ab 10 mm Abweichung schlägt er fehl.
- Weiter offen sind natürlichere Haut, Augen und Haare, ein gleichmässiger Kragen, lockererer Stoff, überzeugendere Silhouetten und die Bewegungsqualität an Steigungen. Es gibt keinen neuen Motion-Capture-Datensatz, keinen Nachweis für zwölf fertige private Figuren und keinen Gerätetest auf Android. Das ist keine Freigabe für eine APK.

## Weitere Aufnahmen

[Grillieren, 4,2 s](grill.mp4) zeigt die echte Aktivität in der Hauptszene. Das Testskript startet sie mit `g.activity.start("grill")` und kontrolliert 84 Frames lang den aktiven Clip und das sichtbare Grillmodell. Die Kamerafahrt und die Position sind für die Sichtprüfung vorgegeben. Der Clip testet weder das Öffnen des Dialogs am Missionsort noch einen physikalisch exakten Kontakt zwischen Zange und Grillgut.

[Schulterkamera, 2 s](shoulder.mp4) ist eine lokale Integrationsprobe mit HUD und Touch-Eingabe im neuen Quartier. Für diesen separaten Testlauf im selben Projekt wurden die Änderungen unter `game/` aus #10 (`36c5ead`) und die beiden Spielskripte aus #8 (`9e7b463`) vorübergehend kombiniert. Der Wetterkonflikt zwischen diesen beiden Branches wurde für die Probe zugunsten von #10 aufgelöst. Die Testfahrt beginnt am Spielstart mit Abendlicht und vorwärts gerichtetem Eingabesignal. Die Probe belegt weder einen endgültigen Merge noch die Lage aller Spielanker. Die fremden Änderungen sind nicht in diesem PR.

## Lokaler Durchlauf auf 596d7bb

Beide Vergleichsfilme umfassen je 400 Frames mit 960 × 540 Pixeln. Beide liefen bis `REVIEW PASS` mit sieben erkannten Clips und drei Stopps der Rollstuhlrolle. Im neuen Durchlauf wurden für C00 an beiden Handflächen weniger als 0,01 mm Abstand zum rechnerischen Griffziel gemessen. Dieser Einzeltest belegt keine durchgehend fehlerfreien Fingerkontakte.

Die Medianwerte über 400 Bilder stiegen von 429 auf 430 Zeichenaufrufe und von 663243 auf 704276 gerenderte Primitive pro Frame. Die erfasste Framezeit des Software-Renderers betrug im Median 219 ms vorher und 300 ms nachher. Andere Prozesse liefen parallel, die Last war unterschiedlich. Daraus lässt sich keine belastbare Aussage über die Leistung auf Zielgeräten ableiten.

[Automatischer Durchlauf für den Spielcode](https://github.com/mentihome/Quartier-drive/actions/runs/52251933307)
