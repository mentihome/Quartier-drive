# An der grossen Bühne

[Vorher und nachher in Godot 4.8](vergleich.mp4) · [Prüfskript](../../../tools/stage_edge.gd)

![M15. Links geraten zwei Figuren in die Bühne. Rechts bleibt der Weg neben dem Bühnenflügel frei.](vergleich.jpg)

## Was sich ändert

Im M15-Rundgang war die östliche Aussenwand der grossen Bühne sichtbar, aber durchlässig. Beim Sprint geriet der Mittelpunkt der Figur 2,62 m in den Flügel. Auch der Rundweg von child1 verlief durch die Bretter. Nun stoppt der Spieler mit 40 cm Abstand vom Mittelpunkt zur Wand. Das entspricht dem Radius der Spielfigur. Das Kind geht neben der Bühne vorbei. Sein Weg ist ab Spielbeginn frei, auch wenn die grosse Bühne in M12 erst später entsteht.

Links läuft `0e23e2869441dd4f3fa3b1bfc6d53418c8fe6b23`. Rechts läuft der Spielcode von `eca9746e177c34dd6108dd1be8633e570504101a`. Beide Läufe verwenden dieselbe Seitenkamera, dieselbe Sprinttaste und öffentliche Figuren. Je Seite 45 Bilder mit 960 × 540 und GL Compatibility, vierfache Zeitlupe ohne Ton. Die Kamera wird nur für den Vergleich eingerichtet. Die sichtbaren Modelle und das Licht stimmen in beiden Aufnahmen überein.

## Abgleich mit #10

Die beiden seitlichen Kollisionskörper kommen aus [a44fa52](https://github.com/mentihome/Quartier-drive/commit/a44fa5234b6efefb847374f0c679f755507e29ff). Nur die entsprechende Änderung in `summer.gd` wurde für die gemeinsame Bühne übernommen. Die neuen Instrumente, Netze, Bäume und die Abendbeleuchtung in [#28](https://github.com/mentihome/Quartier-drive/pull/28) bleiben separat.

Am gemeinsamen Stand mit dem isolierten Grafikdelta von bbd5b79 bis 634add9 liessen sich alle drei Fehler aus #28 nachstellen. Die Anläufe auf die grosse Bühne begannen in den neuen Flügeln. Zwischen Trampolin und Bühne reichen 1,62 m für die Spielfigur und 1,15 m Anlauf. Die Startposition wird jetzt nach dem Einschwingen kontrolliert. Tempo, Kontakt, Abstand und Abweichung vom erwarteten Weg haben unveränderte Grenzwerte.

| Prüfung | Ergebnis |
|---|---|
| Grosse Bühne und übrige Hindernisse | 46 von 46 Anläufen mit Tastatur und Touch bestanden. Die Halbbreite der grossen Bühne beträgt 5,5 m. |
| Kleine Bühne | Zwei zusätzliche Anläufe auf die ursprünglichen Seiten bei 2,5 m bestanden. |
| Wege der zwölf Figuren | Je 96 Punkte der Rundwege auf Abstand zu den festen Hindernissen und der grossen Bühne geprüft. |
| Alte Position im linken und rechten Flügel | Laden auf der begehbaren Fläche, je 2,43 m mit Touch vorwärts. Figur, Guthaben, Missionsstand, Originaldatei und Sicherung erhalten. |
| Treppe und Rampe | Sechs Rollen auf der Treppe. Rollstuhlroute mit Hinweg, Wende und Rückweg bei beiden Bühnengrössen bestanden. |
| Kampagne | M01–M27 mit Turniersieg und Platzierung bestanden. Je 27 einzelne Auszahlungen. |

## Wiederholen

Mit einem leeren Testprofil und `GODOT` als Pfad zu Godot 4.8 unter Linux ausführen. Für den alten Stand das Aufnahmeskript ausserhalb des Projektordners bereitstellen und zusätzlich `--before` nach dem Trenner übergeben. Für jede Aufnahme ein leeres Bildverzeichnis wählen.

```bash
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 30 -s tests/obstacles.gd --quit-after 3200 -- --tour-play --festival-zone
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 30 -s tests/stage_saves.gd --quit-after 610
XDG_DATA_HOME="$(mktemp -d)" NEIGHBORS_OBSTACLES="$(mktemp -d)" "$GODOT" --path game -s "$PWD/tools/stage_edge.gd" --resolution 960x540 --rendering-method gl_compatibility --display-driver x11 --audio-driver Dummy --fixed-fps 30 --disable-vsync --quit-after 170 -- --tour-play --festival-zone
```

Die Tests verwenden synthetische Profile und automatisierte Eingaben. Der Gerätevergleich und das private Android-Upgrade bleiben offen. Für die spätere Übernahme der Instrumente den alten Speicherpunkt am Schlagzeug erneut prüfen. Im separaten Grafiktest konnte die Figur nach hinten und zu beiden Seiten weggehen. Die Physik versetzte sie beim Laden an die Bühnenkante.
