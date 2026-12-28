# Figurenprüfung im gemeinsamen Quartier

**Neue Prüfung** · [Gesichter, Gelenkmessungen, Schulterkamera und Grillfilm](portraits.md)

## Frühere Durchläufe bis 83a8c3c

Die Aufnahmen stammen aus Godot 4.8 Stable, Szene `res://world/main.tscn`. Zwei fiktive Erwachsene und eine fiktive jugendliche Rollstuhlrolle verwenden die öffentliche Blender-Pipeline mit CC0-Basisdaten. Die private Bildvorlage dient ausschliesslich als Qualitätsmassstab. Kein Foto, Video oder Blender-Standbild ist Teil der Spielwelt.

[Vorher · Film und PNGs](https://github.com/mentihome/Quartier-drive/actions/runs/52167507183/artifacts/17999755165) · [Nachher · Film und PNGs](https://github.com/mentihome/Quartier-drive/actions/runs/52170450733/artifacts/18000935157) · [Testprotokoll zum Spielcode 24a5d70](https://github.com/mentihome/Quartier-drive/actions/runs/52170450733)

## Vergleich

| Ausgang aus #17 | Aktueller Stand |
| --- | --- |
| ![Ausgang](before.jpg) | ![Aktuell](after.jpg) |
| ![Bewegung vor der Korrektur](action-before.jpg) | ![Bewegung mit Drehung zum Gespräch](action.jpg) |

Die Bewegungsbilder zeigen Richtungswechsel, Gespräch, Griff und Tragen. Beim Dialog ist rechts die spätere Phase der Drehung zu sehen. Die Porträts sind zum direkten Vergleich aufgenommen.

<details>
<summary>Zwischenstände der Material- und LOD-Arbeit</summary>

| Erste Korrektur | Zweite Korrektur |
| --- | --- |
| ![Lid und Material](first.jpg) | ![Zweite Fassung](second.jpg) |

</details>

Die Bildtafeln zeigen verkleinerte, vollständige 16:9-Kamerabilder. Die Videos sind zwei nach demselben Zeitplan gesteuerte Durchläufe. Die Testkamera und die Position der Begegnung sind vorgegeben. Ab dem ersten Videoframe gibt es keine Schnitte und keine Versetzung der Spielfigur. Aufnahme und Vergleich verwenden dieselben Modellprofile, Perspektiven, Distanzen und das Tageslicht der gemeinsamen Szene. Nebenfiguren im Hintergrund folgen teilweise der Systemzeit.

- **Ausgang** · Generator und Shader aus `15ec046`. Der Test verwendet den gemeinsamen aktuellen Controller. Es handelt sich um einen Modell- und Materialvergleich, keinen vollständigen historischen Build.
- **Erste Korrektur** · [Lauf 1](https://github.com/mentihome/Quartier-drive/actions/runs/52166075218) trennt Oberflächen im Shader, verdichtet Lidkanten und ergänzt Falten und Schatten in der Geometrie. In der Nahaufnahme gingen die Augen des NPCs bei starker Vereinfachung verloren. Die Stoffstruktur dominierte die Kleidung. Beim NPC war A noch im Hintergrund zu sehen.
- **Zweite Korrektur** · [Lauf 2](https://github.com/mentihome/Quartier-drive/actions/runs/52167507183) schützt die Augenpartie, ergänzt ein geripptes Halsbündchen und schwächt die Glanzspitzen ab. Die mittlere Geometrie wird vom unveränderten Bindemesh abgeleitet. Die Aufnahme stellt A für das NPC-Porträt ausser Sicht.

- **Dritte Korrektur** · [Lauf 3](https://github.com/mentihome/Quartier-drive/actions/runs/52168374901) bindet den zuvor gezackten Kragen an die Stoffoberfläche. Beim Sprechen wendet sich der Rollstuhl dem Gegenüber zu. Die beiden Radnaben drehen beim Wenden gegensinnig. Lauf 2 und 3 meldeten beim Beenden noch belegte Ressourcen. Das ausführliche Log identifizierte die Ogg-Wiedergabe des Umgebungstons.
- **Vierte Korrektur** · Der stumme Aufnahmetest gibt die Audiostreams gleich nach dem Start frei. Im eigentlichen Spiel bleibt die Audiokonfiguration unverändert. Die Knopfleiste des ersten Erwachsenen folgt über interpolierte Gewichte dem fertigen Stoffmesh. [Lauf 5](https://github.com/mentihome/Quartier-drive/actions/runs/52169493900) prüft den korrigierten Export aus Blender. C00 und C03 steuern bei sichtbaren GLBs die bestehenden Clips für Gespräch, Gestik und Gartenarbeit. Die Filmkamera verwendet die gleichen Figuren wie das Spiel.

- **Gespräch am Platz** · Das erste Bild aus C00 zeigte eine alte Ersatzfigur neben der Rollstuhlrolle. Für die aktuelle Aufnahme bindet der Test die zweite fiktive Figur an den von C00 und C03 verwendeten Slot `adult4` statt `adult1`. Das passiert ausschliesslich im temporären Testverzeichnis nach dem normalen Wechseltest. Die realen Rollenzuordnungen bleiben gleich. Beim Fangen folgen beide Handflächen der Position des gemeinsamen Trainingsballs.

![C00 und C03](film.jpg)

## Ausführung

In einem sauberen temporären Checkout mit Blender 4.3.2, Godot 4.8, Python 3, FFmpeg und Git im Suchpfad `xvfb-run -a bash tools/characters/review.sh` starten. Zur Einrichtung lädt das Skript den in der Werkstattanleitung genannten MakeHuman-Datenstand. Das Spiel selbst benötigt keine Netzverbindung. Der Vergleich schreibt in ein neues Verzeichnis `review/`. Die Dateien im Benutzerverzeichnis des Spiels werden durch ein frisches XDG-Verzeichnis isoliert. Nur die erzeugten PNGs und MP4s gehören zum Nachweis. Die CI-Artefakte enthalten keinen Spielcode und laufen nach 14 Tagen ab.

Die Vorher-Aufnahme verwendet die erste Rollenbelegung. Die Kameraaufnahmen für C00 und C03 sind zusätzliche Standbilder nach dem Clip. Die beiden 20-s-Clips laufen mit 20 festen Simulationsschritten pro Sekunde. Die reale Renderzeit wird zwischen den Frame-Enden ohne Speichern der Bilder gemessen. Der virtuelle Runner verwendet GL Compatibility und llvmpipe bei 960 × 540. Die Werte umfassen die ganze Welt. Sie sind keine Messung auf einem PC mit dedizierter GPU oder auf Android.


| Aufnahme | Median in ms | P95 in ms | P95 Draw Calls | P95 Primitive |
| --- | ---: | ---: | ---: | ---: |
| Ausgang | 157,53 | 178,41 | 475 | 627 262 |
| Aktuell | 215,05 | 229,09 | 494 | 681 903 |

Die zweite Messung ist langsamer. Verschiedene virtuelle Runner und die geänderte Testbesetzung erlauben keine eindeutige Zuordnung der Differenz zu den Figuren. Für die nächste Budgetprüfung dieselbe physische GPU verwenden und die mittlere NPC-Stufe nur in Kameranähe testen. Beide Läufe verfehlen 30 und 60 FPS im Software-Rendering. VSync liess sich auf dem Runner nicht umstellen.

Zehn Python-Tests, Import, Start, alle 14 Suiten aus `tools/check_game.sh` und `cast_quality.gd --fixtures` bestanden. Die Filme enthalten je 400 Bilder. In der zusätzlichen C00-Stichprobe lagen beide IK-Handflächen weniger als einen Millimeter vom jeweiligen Zielpunkt entfernt. Das misst die Lösung des Rigs am Fangmoment, keine durchgehende Haut- oder Fingerkollision. C03 zeigt die Totale. Die aktuelle Szene wird für die beiden Filmstichproben über die Story-Steuerung gestartet und zeitlich angesprungen.

| Profil | Voll | Mittel | Reduziert |
| --- | ---: | ---: | ---: |
| A | 118 767 | 51 078 | 11 543 |
| B | 112 659 | 48 472 | 10 885 |
| Rollstuhl | 113 103 | 49 544 | 14 256 |

Anzahl Dreiecke pro GLB aus den Indexdaten inklusive ausgeblendeter Ausrüstung. Die mittlere Stufe behält die vollständige Clipliste. Auf dem PC greifen NPCs mit lokalen Dateien auf diese Stufe zu, auf Mobilgeräten die gesteuerte Figur. Ältere Modelle ohne mittlere Stufe bleiben nutzbar. Der separate eingebettete Export enthält weiterhin die bisherigen zwei Stufen.

## Visueller Vergleich mit dem Ziel

| Bereich | Sichtbarer Stand und offene Korrektur |
| --- | --- |
| Proportionen | Die Grössen und Körperformen unterscheiden sich. Oberkörper, Schulterübergang und Hals wirken noch steifer als die entspannten Referenzposen. |
| Gesicht und Blick | Lidkante und Pupillen bleiben bei der Rollstuhlfigur lesbar. Gesichtszüge, Mundwinkel und Lippensynchronität brauchen individuellere Formen. |
| Haut und Haare | Weniger grelle Stellen in der Sonne. Die Haut ist noch glatt, der Bart fleckig, der Dutt und die Haaransätze bleiben kompakt. |
| Stoff und Schuhe | Feinere Webstruktur und eine echte Knopfleiste. Der Stoff liegt weiter zu eng am Körper. Saum, Hosenfalten und Schuhmaterial sind noch nicht auf Vorlagenniveau. |
| Bewegung und Kontakt | Lauf, Richtungswechsel, Griff, Ablegen und Gespräch werden im Spiel ausgelöst. Die sichtbare Drehung richtet den Rollstuhl zum Gegenüber aus. Einzelne Finger, Rutschfreiheit an Treppen und die Übergabe an die Greifringe sind nicht durchgehend verifiziert. |
| Skalierung | Weitere neun Rollen, Abendlicht, echte GPU- und Android-Messungen sind offen. Keine visuelle Gesamtfreigabe. |
