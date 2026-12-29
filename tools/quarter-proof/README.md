# Hörprobe im gemeinsamen Spiel

Der Treiber überspringt C00 und benutzt die Bewegung, Gesprächsschaltflächen
und Fussballaktionen des Spiels. Start an der Garage, Brief am Festbaum, ein
erstes M01-Gespräch mit Spielerwahl und Antwort, freies 3 gegen 3 am Heimtor.
Er prüft den gespeicherten ersten Kontakt. Das ist ein Teil von M01.

Nur in einem sauberen Checkout ohne private Dateien oder Titelmusik ausführen.
Für jede Prüfung ein leeres Testprofil verwenden. Beispiel unter Linux mit
laufendem PulseAudio und einem eigenen Ausgabegerät für Godot.

```bash
export XDG_DATA_HOME=$(mktemp -d)
export WALK_FOLDER=$(mktemp -d)
godot --path game --display-driver x11 --audio-driver PulseAudio \
  --audio-output-latency 80 --disable-vsync --resolution 576x324 \
  --rendering-method gl_compatibility -s "$PWD/tools/quarter-proof/walk.gd"
```

Ein externer Recorder zeichnet ab der Markierung `$WALK_FOLDER/started` nur den
Monitor des Godot-Ausgabegeräts in Stereo auf. Die fortlaufenden JPEGs gehören zu
den Millisekunden in `ticks`. Bilddauern aus den Zeitdifferenzen bilden und mit
dem unveränderten Live-Ton zusammenführen. Die Ausgabebildrate einer Videodatei
ist kein FPS-Messwert. Keine vorproduzierte Tonspur benutzen. Eine Aufnahme mit
Dummy oder `--fixed-fps` zählt hier nur als Ablaufprüfung.

Das Log führt die ersten Geräuschereignisse, alle Ballkontakte und die
Gesamtzahlen auf. Ein Ereignis allein belegt keine Hörbarkeit. Ohne freigegebene
lokale Sprachdateien zeigt M01 die Untertitel. Der Test enthält weder Aufnahmen
noch Stimmen. Die Prüfung mit Kopfhörern und Android-Lautsprecher bleibt separat.
