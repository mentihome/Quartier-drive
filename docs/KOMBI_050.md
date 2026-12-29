# Der Kombi im gemeinsamen Spiel

[Spielcode 525f637](https://github.com/mentihome/Quartier-drive/commit/525f637a25fe6a41b7b05703dae0ccb244617a1d) · [Modell und Fahrzeugcode aus #10](https://github.com/mentihome/Quartier-drive/commit/b8c115b7312ee9688e8a3681a44c651cf72d5680) · [Bedienung und Aufträge](AUTOWAESCHE_050.md) · [Rückkehr nach dem Derby](DERBY_RUECKKEHR_050.md)

Der neue Blender-Kombi ersetzt das bisherige Auto am Waschplatz und in den Parkbuchten. Die Integration übernimmt den Fahrzeugbeitrag aus [PR #28](https://github.com/mentihome/Quartier-drive/pull/28) auf den Stand 5e9929b. Der Missions- und Speicherstand bleibt kompatibel. Beide Aufnahmen stammen aus der gemeinsamen Welt mit dem öffentlichen Kader. [Quellen der Geodaten](GEODATEN.md)

| Vorher · f5fd767 | Nachher · 525f637 |
|---|---|
| ![Garage und bisheriges Auto](review/kombi-050/vorher.png) | ![Garage und Kombi](review/kombi-050/nachher.png) |
| ![Halbe Wäsche auf dem alten Fahrzeug](review/kombi-050/vorher-halb.jpg) | ![Gleicher Spielstand auf dem neuen Fahrzeug](review/kombi-050/nachher-halb.jpg) |

## Ein unterbrochener Auftrag über den Modellwechsel hinweg

1. Im bisherigen Spiel die erste Wäsche vom Schild aus starten und acht Felder per Touch reinigen. Bei 100 QF und der Maske 255 speichern und beenden.
2. In zwei Kopien desselben isolierten Testprofils mit dem bisherigen und dem neuen Fahrzeug weiterspielen. Am Sprührohr ist jeweils die obere Reihe noch schmutzig. Acht Felder mit der Maus reinigen und den Auftrag abgeben. Das Spiel prüft vor der Auszahlung auch einen blockierten Schreibversuch.
3. Beide Läufe enden bei 112 QF, der Maske 65535 und dem bestätigten Auftrag. Ein binärer Vergleich von `summer_v2.json` und der zugehörigen `.bak` ergab für beide Dateien identische Inhalte.
4. Mit dem Kombi neu laden und den Folgeauftrag am nächsten Tag mit der zweiten Figur erledigen. Nach einem weiteren Neustart haben genau die ersten beiden Figuren je 112 QF. Erneutes Laden bringt kein zusätzliches Geld.

Für die Wiederholung die bestehenden Phasen `first` und `finish` aus [wash_walk.gd](../game/tests/wash_walk.gd) mit 15 festen Bildern pro Sekunde und einem leeren Testprofil wie in [check_game.sh](../tools/check_game.sh) verwenden. Vor `finish` das Profil kopieren. Die Nachher-Serie setzt mit `check`, `second` und `restore` fort. [estate_shots.gd](../tools/estate_shots.gd) liefert die Waschbilder mit `WASH_FRAMES`. [forecourt_views.gd](../tools/forecourt_views.gd) liefert die Garagenbilder mit `CAR_VIEWS`. Die beiden Variablen erwarten absolute Ausgabeordner.

## Geometrie und Pakete

- 26 096 Dreiecke am Fahrzeug, davon 2444 für die abwaschbaren Flächen. Alle 384 Teststrahlen lieferten dieselben Treffer oder Fehlschüsse wie der direkte Dreieckstest, innerhalb von 0,1 mm. Alle 16 Waschfelder waren erreichbar.
- Vier Türgelenke und vier Radnaben geprüft. Der Fahrtest umfasste 501 Positionen, vier Kollisionen, den Zugang zur zweiten Garage, den Figurenwechsel und N03. Die Türgruppen sind für Animationen vorbereitet. Im Spiel bleiben die Türen geschlossen.
- 29 Python-Tests, Godot-Import und Start, Speicherintegrität, Derby mit C04 und M07 und Weltprüfung bestanden. Der Linux-Editor prüfte zusätzlich die Geometrie in allen drei Exportpaketen. Die Android-Debug-APK hat gültige v2- und v3-Signaturen.

Den Test der eingebetteten Spieldaten im Projektverzeichnis mit Godot 4.8 und Python 3 starten. Der Parameter `--estate` prüft die Fahrzeuggeometrie im Export. Ein Start auf dem Zielgerät ist separat erforderlich.

```bash
python3 tools/wing-proof/pack.py --estate "$PAKET" 525f637a25fe6a41b7b05703dae0ccb244617a1d
```

## Aufwand am Waschplatz

Gleiche Kamera, 18 Uhr im Spiel, 960 × 540, Linux, Godot 4.8, OpenGL auf Mesa llvmpipe. Gezählt wurde die ganze Garagenansicht.

| Profil | Zeichenaufrufe vorher → nachher | Primitive vorher → nachher |
|---|---:|---:|
| Stufe 0 | 218 → 240 | 103 113 → 124 461 |
| Stufe 2 | 447 → 489 | 561 923 → 591 999 |

Der Kombi erhöht den Aufwand für die Darstellung. Besonders im Mobilprofil sind zusammengefasste Zierteile und vereinfachte entfernte Fahrzeuge weiterhin sinnvoll. Die Seitenfenster sind dunkel. Bei geöffneter Tür müsste der Trefferindex aktualisiert oder das Waschen gesperrt werden. Bildrate auf einer PC-Grafikkarte und einem physischen Android-Gerät sowie das private Update bleiben offen. Der [Aufnahmebericht aus #10](https://github.com/mentihome/Quartier-drive/blob/265b1c0f581534b741f5d0c6bf848155d1f2e370/docs/review/estate/README.md) zeigt den ursprünglichen Fahrzeugbeitrag vor dem gemeinsamen Integrationstest.
