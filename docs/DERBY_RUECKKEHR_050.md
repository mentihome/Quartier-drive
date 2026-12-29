# Vom Handschlag zurück zu M07

[Spielcode f5fd767](https://github.com/mentihome/Quartier-drive/commit/f5fd767ba854b151234a3b2f78bf8d4620a5bce7) · [Vorheriger Spieltest mit Videos](PASSZIEL_050.md)

Beide Bilder zeigen den **ersten gerenderten Blick aus der Spielkamera** nach drei Toren und der ungekürzten Filmszene C04. Das Spiel verwendet denselben öffentlichen Kader, dieselbe Kamera und denselben M06-Testpunkt. Die beiden Aufnahmen stammen aus Godot 4.8 unter Linux mit OpenGL und 960 × 540 Bildpunkten. [Quellen der Geodaten](GEODATEN.md).

| Vorher · b43ebff | Nachher · f5fd767 |
|---|---|
| ![Blaues Spieltrikot, Schuss, Pass und Wechsel](review/rueckkehr-050/vorher-b43ebff.jpg) | ![Alltagskleidung, neuer Auftrag M07, Karte und Benutzen](review/rueckkehr-050/nachher-f5fd767.jpg) |

## Was sich ändert

Im Derby-Replay mit 15 Physikschritten und 30 Bildern pro Sekunde zeigten die ersten beiden Bilder nach dem Handschlag noch die Fussballtasten. Das konnte einen Schuss anbieten, obwohl die Aktion bereits den Fussballplatz öffnete. Auch das blaue Shirt blieb kurz sichtbar. Erst im dritten Bild erschien «M07 · Untersuche den leeren Pokalsockel».

Der Film pausiert die Weltphysik. Beim Zurückschalten aktualisiert das Spiel deshalb sofort die Kleidung, die Ortsanzeige, die Tasten und den aktuellen Auftrag. Es wartet damit nicht mehr auf den nächsten Physikschritt. Die Uhr, Aktivitäten und Belohnungen werden dabei nicht erneut ausgelöst. Der Rückweg aus dem freien Freundschaftsspiel verwendet dieselbe Logik.

## Prüfungen an diesem Spielcode

- In den vier gerenderten Bildern nach C04 steht ab Bild eins «Benutzen». M07 und die Karte sind sichtbar, Pass und Wechsel verschwunden. Der Spieler trägt wieder sein eigenes Shirt. Für die Einzelbildprüfung wurde die Bildausgabe auf dem Weg zum Platz und bis kurz vor Filmende ausgesetzt. Aktionen, Tore, Spielfortschritt und Filmdauer stammen aus dem Spiel.
- Der Test in [derby_reel.gd](../game/tests/derby_reel.gd) prüft die Rückkehr vor dem nächsten Warten auf die Physik. Bei 15, 30 und 60 simulierten Bildern pro Sekunde gelangen das 3 zu 0, die Rückkehr zum Ausgangsort und der anschliessende Weg ins Quartier. Die gespeicherte Geschichte steht auf Schritt 21. Das Konto der ersten Figur hat 125 QF.
- [friendly_result.gd](../game/tests/friendly_result.gd) prüft die sechs steuerbaren Rollen mit Siegen, Niederlagen, Pause, Rückkehr per Schaltfläche, Escape oder E und unverändertem Speicherstand nach dem Schliessen der Anzeige. Der Test in der gemeinsamen Szene bestand mit 15 simulierten Bildern pro Sekunde.
- 29 Python-Tests, Import, Start, C00 mit Abbruch, Passvorschau und Flügelspiel bis M07 bestanden. Der lokale Linux-Export bestand die Route bis M07 und die Proberunde über C08 bis M16 mit drei Pässen und drei Toren. Die drei Exporte tragen die Kennung f5fd767. Die Android-Debugversion hat Versionscode 5, das gleiche Testzertifikat wie e30799a und gültige Signaturen v2 und v3.

## Prüfung wiederholen

Im Repository mit Godot 4.8 und je einem leeren Testprofil ausführen.

```bash
set -eu
for rate in 15 30 60
do
  XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --fixed-fps "$rate" -s tests/derby_reel.gd --quit-after 3900 > "return-$rate.log" 2>&1
  grep 'DERBY REEL PASS' "return-$rate.log"
  if grep -E 'ERROR:|Assertion failed' "return-$rate.log"
  then exit 1
  fi
done
bash tools/check_game.sh
```

## Grenzen

Die Bildfolge illustriert einen Übergang. Sie belegt weder die Bildrate auf einem Spielgerät noch das angestrebte Figuren- und Grafikniveau. Die [Plattformtests](https://github.com/mentihome/Quartier-drive/actions/runs/52446587523) und [Grafiktests](https://github.com/mentihome/Quartier-drive/actions/runs/52446587520) für **b43ebff** bestanden 10 von 10 Jobs einschliesslich zweier Kaltstarts nach dem Android-Update im Emulator. Der erneute Lauf für den neuen Stand ist über [PR #21](https://github.com/mentihome/Quartier-drive/pull/21) getrennt zu prüfen. Die private Installation und physische Geräte bleiben offen.
