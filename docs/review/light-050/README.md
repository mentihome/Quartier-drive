# NEIGHBORS 0.5.0 · Schatten, Fussball und Bedienung

[PR #21](https://github.com/mentihome/Quartier-drive/pull/21) · [Vergleich ab ad4b816](https://github.com/mentihome/Quartier-drive/compare/ad4b816..8b72085) · [Gerätetest](../../PC_TEST.md)

## Spielen

Im Quartier unter **Aufträge → Bildrate im Spiel** vor einer Messung die Grafikstufe auswählen. Die Taste zeigt die jeweils nächste Stufe an. F7 wechselt weiterhin per Tastatur. Die Änderung gilt für die laufende Sitzung. Android startet weiterhin mit niedriger Stufe. Die bisherige Wahl des Renderers bleibt erhalten.

Namen und Hinweise im Quartier treten zurück, sobald ihr Text hinter die Auftragsanzeige, Karte oder Touch-Tasten geraten würde. Im Match bleiben Ringe, Spielstand und Passanzeige sichtbar. Auf dem Heimfeld und in Trubschachen werden die Bodenschatten von sechs Spielern und dem Ball zusammen gezeichnet. Die kleinen Schatten unter den Füssen folgen den vorhandenen Knöchelknochen. Fehlen diese bei einer Figur, bleibt der weiche Körperschatten. Die niedrige Stufe verwendet dafür keine Schattenkarte.

## Vergleich in Godot 4.8

Der neue Stand bis 8b72085 enthält zwei Schattenkaskaden auf den Stufen Mittel und Hoch. Bei Hoch enden die Sonnenschatten nach 47 Metern, bei Mittel nach 36 Metern. Für entfernte Passanten werden die Schatten der Figur früher beendet. Drei Meter Abstand zwischen Ausschalt- und Einschaltpunkt verhindern ständiges Umschalten bei kleinen Kamerabewegungen. Nahaufnahmen, spielbare Figur und Teams behalten ihre Körperschatten. Die Hüllform einer Hecke wirft den Schatten der Blätter mit.

Der erste lokale Versuch ergab folgende gerundete Zähler an den gleichen Kamerapunkten unter GL Compatibility mit Mesa llvmpipe. Hier ist die hohe Stufe angegeben. Die Werte zählen auch Schatten- und weitere Zeichenvorgänge. Sie sind weder eindeutige Dreieckszahlen der Modelle noch FPS.

| Ort | Primitive vorher | Primitive danach | Zeichenaufrufe vorher | danach |
| --- | ---: | ---: | ---: | ---: |
| Trikotweg | 3,70 Mio. | 1,90 Mio. | 1609 | 1112 |
| Festbaum | 2,15 Mio. | 1,51 Mio. | 838 | 623 |
| Heimspiel | 2,97 Mio. | 1,50 Mio. | 1147 | 623 |

Für den Vergleich den untenstehenden Treiber aus 8b72085 auch für den alten Stand verwenden. Im öffentlichen Checkout ohne lokale Profile arbeiten. Die Bildausgabe erfolgt ausserhalb des Spiels. Der Treiber führt zuerst den Trikotweg aus. Für das dritte Motiv wählt er einen vorbereiteten M06-Stand. Jedes Motiv wird bei angehaltener Kamera mit allen drei Grafikstufen aufgenommen. Für die tatsächliche Spielgeschwindigkeit den [separaten Parcours](../../PC_TEST.md) ohne Aufnahme und ohne festen Zeitschritt verwenden.

```bash
export XDG_DATA_HOME=$(mktemp -d)
export WALK_DIR=$(mktemp -d)
driver=$(mktemp --suffix=.gd)
git show 8b72085:game/tests/lighting_views.gd > "$driver"
godot --headless --path game --editor --import --quit
xvfb-run -a godot --path game --rendering-method gl_compatibility --display-driver x11 \
  --audio-driver Dummy --disable-vsync --fixed-fps 15 --resolution 960x540 -s "$driver"
```

Der Test `lighting.gd` schaltet die Grafik per Schaltfläche um, prüft den gespeicherten Stand, die Randbereiche der Anzeige, die Kameradistanz, die Beschattung sowie einen Spielerwechsel auf beiden Plätzen. Er ist Teil von `tools/check_game.sh`. Für das vollständige Derby mit C04 und die Rückkehr zu M07 dient `derby_reel.gd`. Ein zusätzlicher lokaler Durchlauf mit der niedrigen Stufe 0 simuliert das Grafikprofil von Android. Die Prüfung auf einem physischen Android-Gerät und einer PC-Grafikkarte steht aus. Auch die Entfernung, ab der Schatten verblassen, und der Übergang bei bewegter Kamera benötigen eine Sichtprüfung auf diesen Geräten.
