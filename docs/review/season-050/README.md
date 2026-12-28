# NEIGHBORS 0.5.0 · Turnier und Quartierfest

[Neuer Integrationsstand mit C09/C10, sechs Spielständen, Festivalstufen und erweitertem Musikformat](../../FESTIVAL_050.md). Die folgenden Aufnahmen dokumentieren den früheren Turnierstand.

[Integration #21](https://github.com/mentihome/Quartier-drive/pull/21) auf `integration/0.5.0` ab `c507e74`. Die folgenden Prüfschritte laufen im Spiel unter `game/`. Die öffentliche Fassung enthält ausschliesslich fiktive Figuren. Ein Testexport ist keine Freigabe für den Store.

## Was sich spielen lässt

- Am Bus in M24 beginnen drei Gruppenspiele mit jeweils sechs Figuren. Beim Anstoss hat man bis zu 2,5 Sekunden Zeit. Der erste Schritt startet die Partie sofort. Zwei Siege führen ins Finale. Bei weniger Siegen bleibt das Platzierungsspiel. Die Tal-Kicker attackieren früh, die Dorf-Elf sichert die Flügel und die Emmental-Freunde warten tiefer am Tor. Die Laufrichtung beeinflusst die Passauswahl. Bei einem frühen Pass aus bis zu 1,65 m läuft die Figur höchstens 0,26 Sekunden zum Ball. Ein Wechsel oder ein Ballverlust bricht diesen Schritt ab. Mit Q oder Pass wechselt die Kontrolle bei erfolgreicher Annahme. Mit Tab kann man manuell wechseln. Mit E oder Schuss schiesst die aktive Figur mit dem gelben Ring.
- Ein abgeschlossener Spielplan speichert die Ergebnisse, die Kontakte und eine einmalige Zahlung an den Club. Der erste Balanceversuch gibt 120 QF für den Titel, 50 QF für einen Sieg im Platzierungsspiel und 25 QF bei einer Niederlage im letzten Spiel. Die bestehenden Missionsprämien bleiben getrennt. Eine abgebrochene Partie beginnt wieder am Bus. Das alte freie Einzelturnier bleibt erhalten.
- Der Quartierladen bietet die tragbare Grillschale und Laufschuhe an. Die Schuhe kosten 45 QF pro erwachsener Figur. Im Inventar lassen sie sich an- und ausziehen. Der Sprint steigt draussen von 5,5 auf 6,1 m/s. Im Match und in Gebäuden gilt das normale Tempo. Die Schuhe verändern bisher die Bewegung, das Schuhmodell bleibt gleich.
- Ab M14 und M15 geben acht optische Einsätze pro Probe die Tasten A und D oder die beiden Touchflächen vor. Sechs Treffer genügen. Eine Wiederholung verbessert den Bestwert. Sie zählt keinen zweiten Platz und zahlt den Rufbonus kein zweites Mal aus. C08 verwendet nach M15 die beiden Mikrofone der gebauten Bühne und kehrt zur Steuerung bei M16 zurück. Die Geschichte lässt sich auch ohne Audiodateien abschliessen.
- In M17 folgt der dritte Platz. Auf der Tanzfläche lassen sich weitere Plätze bis zehn erspielen. Drei, sechs und zehn stehen für das kleine, grosse und volle Programm. Bei M27 beginnt die lokale Wiedergabe der freigeschalteten, verfügbaren Aufnahmen. Beim Verlassen der Bühne, Wechsel ins Menü oder Start einer anderen Aktivität endet sie. Eine grössere Besucherzahl und die Synchronisation zu individuellen Musikaufnahmen stehen noch aus.

## Lokale Musik

Ausschliesslich eigene autorisierte Frescoflow-Aufnahmen verwenden. Die optionale Zuordnung liegt im Godot-Benutzerdatenordner unter `user://frescoflow/index.json`. Die Pfade im folgenden Strukturbeispiel nennen neutrale lokale Dateinamen.

```json
{
  "artist": "Frescoflow",
  "authorized": true,
  "slots": {
    "1": "01.ogg",
    "2": "02.mp3"
  }
}
```

Die Freigabe erklärt der Rechteinhaber. Das Spiel kann die Rechte nicht selbst überprüfen. Der Import lässt nur einfache Dateinamen im selben Ordner, OGG oder MP3 bis je 32 MiB und die Plätze 1 bis 10 zu. Es gibt keine Netzsuche. Eine neue Datei schaltet keinen Platz frei. Im Spielstand stehen nur die Probenwerte. Die vorhandene lokale Titelmusik bleibt separat. Im Benchmark werden lokale Musikdateien übergangen.

## Reproduktion

Im sauberen öffentlichen Checkout mit Godot 4.8 und isoliertem Profil ausführen.

```bash
python3 -m unittest discover -s tests -v
bash tools/check_game.sh
bash tools/check_route.sh
xvfb-run -a bash tools/record_derby.sh "$(mktemp -d)/festival" Festival
```

`campaign_walk.gd` startet mit einem leeren Profil. Die zweite Ausführung mit `-- --placement` wählt andere Vereinsentscheidungen und lässt die gegnerische KI das Derby und alle Gruppenspiele gewinnen. Beide Routen prüfen M01–M27, den Neustart nach jeder Turnierrunde, jede der 27 Missionsbuchungen genau einmal und Nachtwache N03. Die automatischen Eingaben ersetzen keine manuelle Spielabnahme.

`cup_60.gd` spielt mit 60 Physikschritten pro Sekunde. Beim früheren Anstoss konnte die KI einen Pass nach nur 0,1 Sekunden Zögern abfangen. Der Wiederholungstest wartet 0,1, 0,75 und 2 Sekunden, spielt neun Pässe, schiesst neun Tore und lässt die KI die zweite Gruppenpartie gewinnen. Jeder frühe Pass muss bis auf 41 cm horizontalen Abstand zwischen Spielfigur und Ball warten. Nach jedem der vier Spiele wird der Spielstand geladen. Die Simulation mit festem Zeitschritt ist keine Bildratenmessung.

`cup_recovery.gd` beginnt an M24, wechselt zunächst während des Anlaufs die Figur und prüft, dass der Ball liegen bleibt. Der Test speichert danach nach einem echten Pass und prüft Abbruch, falsche Ergebnisse, Finalniederlage und einen wiederholten Abschluss. `equipment.gd` prüft zwei Konten, fehlendes Guthaben und Laufgeschwindigkeiten. `setlist.gd` prüft Fehlversuch, Abbruch, Überspringen von C08, Wiederholungen und die zehn Plätze. Die Videos beginnen mit einem künstlichen Vorzustand vor dem Anpfiff in M25 beziehungsweise vor der Probe in M15. Die Trefferserien, Tore und Übergänge entstehen anschliessend über die Spielsteuerung. Godot schreibt 15 Bilder pro Spielsekunde. Die Aufnahmegeschwindigkeit sagt nichts über die Bildrate des Geräts aus.

## Lokale Ergebnisse und Grenzen

- Der Durchlauf ab `ad89419` bestätigte beide Kampagnenwege einschliesslich +120 und +50 QF und die separate Niederlagenprüfung mit +25 QF. Der Kamerawechsel während der Übung kam in `b515a64` hinzu. Die [CI des Zwischenstands](https://github.com/mentihome/Quartier-drive/actions/runs/52272017544) erfasst Derby, Turnier und Bühne getrennt.
- Der Import aus #9 (`8af3589`) korrigiert Rig-Zeit und Schrittlänge. Alle 36 GLBs des neu erzeugten **synthetischen** Kaders bestanden die lokalen Gesichtsprüfungen vor dem Packen. 60 Standphasenprüfungen an zehn gehenden Rollen ergaben maximal 0,71 mm beim Gehen und 6,15 mm beim Rennen gegenüber dem erwarteten Knöchelweg. Gemessen wurde geradeaus auf ebener Fläche. Für Hänge, Richtungswechsel und die tatsächliche Sohle am Ball lässt sich daraus keine Zusage ableiten. Der optionale, separat nachgebaute Pilot des Erwachsenen 0 erreichte im gemeinsamen Spiel M27 und N03. Er ist in den öffentlichen Exporten nicht enthalten.
- `2f70664` verwendet im niedrigen Profil trilineare Blattfilterung. Auf Mesa llvmpipe bei 640 × 360 mit unveränderter Geometrie, ohne VSync, Aufnahme oder feste Framerate zeigten zwei kurze Reihen je Einstellung unterschiedliche Resultate. Die Mediane am Weg betrugen 299,0 und 281,3 ms zuvor, danach 242,0 und 281,5 ms. Am Feld waren es 104,4 und 122,5 ms zuvor, danach 110,0 und 120,9 ms. Je 14 gemessene Bilder nach fünf Aufwärmbildern in der Reihenfolge vorher, nachher, nachher, vorher. Kein belastbarer allgemeiner Leistungsgewinn. Der Standardrenderer bleibt unverändert.
- Bei einer zusätzlichen lokalen Messung am ersten Gruppenanstoss liefen alle sechs Startrollen 48 Physikschritte bei 60 Hz nach vorn und passten mit Q. Der Abstand vom näheren Knöchel zur Ballmitte bei der Freigabe sank von 91–105 cm auf rund 43 cm. Die Messung verwendet die Knochenposition und den Abspielort vor dem ersten Flugschritt. Sie belegt keinen exakten Kontakt zwischen Schuh und Ball.
- Die Dateifreigabe, Warteschlange und Menüunterbrechung wurden mit stummen OGG- und MP3-Dateien in einem isolierten Profil geprüft. Es wurden keine Songs geliefert oder aufgezeichnet. Für eine musikalische und visuelle Endabnahme fehlen die freigegebenen Aufnahmen und die endgültigen Figuren. Die fünf weiteren Nachtmissionen, der Ausbau der Ermittlung und die individuelle Überarbeitung sämtlicher übrigen Aktivitäten bleiben offen.
- Die [PC-Vergleichsstrecke und die Messung am Gerät](../../PC_TEST.md) haben verschiedene Zwecke. 60 FPS am PC und 30 FPS auf ARM64 bleiben Ziele. Ein x86-64-Emulator bestätigt weder die Installation auf dem konkreten Telefon noch dessen Leistung. Niemals eine bestehende Installation zur Umgehung einer Signaturabweichung löschen.
