# Figurenauswahl, Einstieg und Derby in 0.5.0

Gemeinsamer Spielstand [8d2c530](https://github.com/mentihome/Quartier-drive/commit/8d2c530355d841a9b056119ecbcc4620efcdb4f4) mit #19 bis e18acb2 und #20 bis 2a4171e. Alle Aufnahmen zeigen die Godot-Hauptszene und ausschliesslich öffentliche fiktive Figuren. Engine 4.8 Stable unter Linux mit GL Compatibility und Mesa llvmpipe.

[Video vorher](before.mp4) · [Video nachher](after.mp4) · [Kampagnenprotokoll](campaign.log) · [PC-Test](../../PC_TEST.md)

| Situation | Vorher | 8d2c530 |
|---|---|---|
| Auswahl | ![Alte Auswahl](before-0006.jpg) | ![Grillmeister im Quartier](after-0006.jpg) |
| Wechsel | ![Alte zweite Rolle](before-0030.jpg) | ![Zweite Rolle im Porträt](after-0030.jpg) |
| C00 | ![Alte Einfahrt](before-C00-0.72.jpg) | ![Blick ins Quartier](after-C00-0.72.jpg) |
| C04 | ![Bisheriger Handschlag](before-C04-4.10.jpg) | ![Handschlag mit neuem Kader](after-C04-4.10.jpg) |

Der Vorher-Clip und die ersten beiden Vorher-Bilder stammen vom Arbeitsstand 87dd6de mit bereits geänderter Stoffrauheit aus #19 und den damaligen Figuren. Die beiden älteren Filmstandbilder stammen von 87dd6de. Beide Videos zeigen dieselben 136 Bilder des Ablaufs mit Figurenwechsel, Rückwechsel und Einstieg über die Menüschaltfläche. Die Editor-Werkstatt ist im Export ausgeblendet. Die separaten Filmstandbilder sind gezielt angesteuerte Zeitpunkte mit Testdaten. Der Spielstand auf der Tafel in diesem C04-Bild ist daher beispielhaft. Der durchgängige Kampagnentest hat drei Tore erzielt.

## Laufzeit und Grenzen

* Der neue Kader wird einmal aus öffentlichen Blender-Profilen kompiliert. Der lokale Vergleich der 15 gespeicherten Szenen mit den frisch erzeugten GLB-Dateien prüfte 2 181 357 Schlüsselwerte. Nach Zusammenfassen der exakt konstanten Spuren bleiben 250 351 Schlüssel. Die Standphasen- und Gesichtstests der ersten drei Rollen bestanden für alle drei Detailstufen.
* Im Headless-Vergleich mit der vorherigen Fassung sank die von Godot gemeldete statische Speicherbelegung beim Anpfiff von 275,3 auf 158,9 MB, nach sechs Wechseln lag die bis dahin gemessene Spitze bei 159,5 statt 325,0 MB. Je ein Lauf mit vier Bildern nach dem Anpfiff und drei Bildern zwischen den Wechseln. Es handelt sich um Engine-Zähler. Grafiktreiber, gesamter Prozess und Mobilgerät sind separat zu messen.
* Lokal bestanden 11 Python-Tests und die 20 Testreihen in `tools/check_game.sh`. Der erweiterte Test durchlief denselben Spielcode über Eingaben von M01 bis M27. Nach dem Laden in der Garage, bei M11, nach dem Bühnenbau, nach jeder Turnierrunde und im freien Spiel blieben die Ziele erhalten. Im letzten Spielstand war jede der 27 Missionsprämien genau einmal verbucht. Das ist ein getesteter Lösungsweg bei 15 Physikschritten je Sekunde. Der Test spielt zusätzlich N03 über das Auftragsbuch bis zum Morgen und prüft nach dem Laden die einmalige Gutschrift von 45 QF. Der Derbytest startet bei M06 mit jeder der sechs Rollen und prüft Wechsel, Abbruch, Sieg und Wiederaufnahme bei M07. Andere Nachtmissionen und alternative Ausgänge sind offen. Die PC-Teststrecke startet separat mit vorbereitetem M06 und endet nach drei Schüssen und C04 bei M07. Das Linux-Paket startete 120 Bilder ohne Grafik und durchlief diese Strecke im Headless-Modus.
* Ein temporärer 0.4.0-Checkout von c507e74 erzeugte den Teststand mit Figur 3, Schritt 6 und 137 QF. Zweimaliges Laden und Speichern mit der gemeinsamen 0.5.0 erhielt den Fortschritt. Der installierbare Build ist ARM64. Der gesonderte GitHub-Emulatortest verwendet zwei temporäre x86-64-Builds mit demselben Debugschlüssel. Die ältere Testkopie erhält zusätzlich das aktuelle App-Symbol, das im Projekt von 0.4.0 fehlt. Beide Testpakete bestanden lokal den Vergleich von Signatur, Paketname und Versionswechsel 4 auf 5. Der Windows-Export im [CI-Lauf](https://github.com/mentihome/Quartier-drive/actions/runs/52260764987/job/161615493711) durchlief die Spielstrecke bis M07 ohne Grafik. Die CI-Protokolle zu #21 weisen den tatsächlichen Ausgang je Lauf aus. Ein privates Update ist damit nicht freigegeben.
* Nahaufnahmen zeigen noch vereinfachte Haut, Haare, Kleidung und Handkontakte. Die neue Pilotfigur aus #9, der Qualitätsvergleich mit privaten Vorlagen sowie Tests auf echter Android- und PC-Hardware stehen aus. Die Aufnahmen sind stumm. Es wurde keine Musik beigelegt.

Zum Wiederholen nach dem Import im öffentlichen Checkout `xvfb-run -a bash tools/record_derby.sh /tmp/neighbors-new` ausführen. Der Zielordner muss neu sein. Die Aufnahmen laufen mit 15 festen Bildern pro Sekunde und 960 × 540 Pixeln. Für Leistungsmessungen die gesonderte PC-Strecke ohne Bildauslesen verwenden.
