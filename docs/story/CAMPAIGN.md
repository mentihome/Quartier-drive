# NEIGHBORS – UNITED BY THE FENCE
## Der Sommer, der alles verändert – vollständiges Kampagnen- und Film-Drehbuch

**Creative Direction, 27.12.2026.** Eine eigenständige Schweizer Open-World-Lebenssimulation mit einer fortlaufenden Krimigeschichte, Humor, Fussball, Arbeit, Musik und einem Quartier, das sich sichtbar verändert. Filmische Inszenierung und frei steuerbares Spiel wechseln sich ab. Die Handlung ist fiktiv; die öffentlichen Charaktere sind ausschliesslich generische Rollen adult0–adult5 und child0–child5. Persönliche Zuordnung, Referenzmaterial, Hausnummern und erkennbare Modelle bleiben lokal/private Assets. Keine fremden Spielassets; Musik nur aus lokal autorisierten Frescoflow-Aufnahmen. Dies ist der kreative und technische Umsetzungsauftrag, **kein Nachweis bereits fertig implementierter Filme oder Missionen**.

## 1. Kernkonflikt und Motivation

Das Quartier bekommt eine Einladung zum Grümpelturnier. Die sechs Erwachsenen gründen einen FC, trainieren, machen kleine Arbeiten und verdienen QF (Quartierfranken). Ein Fussballmatch bringt nicht nur Punkte, sondern neue Kontakte: eine fiktive gegnerische Mannschaft, Materialhelfer, ein Gastmusiker, ein Sponsor. Zusammen wollen sie das beste Quartierfest des Sommers auf die Beine stellen. Die zunächst bescheidene Idee wächst zur Bühne, zum Grill- und Glacestand, zur Disco und zu einem richtigen Konzert. Das alles ist sichtbarer, erspielter Fortschritt.

Der Spieler entscheidet, ob er Geld in den Club, das Training, mehr Ausrüstung, Nachbarschaftshilfe oder eine grosse Party investiert. Durch Karaoke und Bandproben werden Songs freigeschaltet. Ohne genug vorbereitete Songs ist das Fest klein; mit einer langen Setlist und guten Beziehungen kommen mehr Besucher. Ein kleines Fest bleibt eine gleichwertige Möglichkeit, die Kampagne zu beenden.

Ein erster verschwundener Wanderpokal ist eine harmlose Schatzsuche: sie führt Hinweise und Rätsel ein. Beim grossen Fest verschwindet dann tatsächlich die virtuelle Festkasse. Die Stimmung kippt. Eine rivalisierende Figur steht zunächst unter Verdacht, doch sie ist unschuldig. Der Spieler nutzt dieselben Kontakte, die er durch Sport und Hilfe gewonnen hat, zur Spurensuche und zum Wiederaufbau. Die fiktive Polizei übernimmt die Aufklärung. Geld zurück, Wiederaufbau oder ein kleineres Benefizfest sind gleichwertige Storyausgänge; niemand wird mit einem kaputten Spielstand zurückgelassen. Das entscheidende Grümpelturnier und das Abschlusskonzert bringen die Handlung zum Ende – und die begehbare Welt bleibt als Endlosmodus erhalten.

### Charakterensemble und Humor

| Figur-ID | Rolle im Spiel | Dramatischer Bogen |
|---|---|---|
| adult0 | Grillmeister / Campingleiter | Vom Essen als einzigem Plan zum Teamversorger; organisiert Grillabend und Ausflug. |
| adult1 | Haushalts- und Organisationsprofi | Behält beim Wäscheberg, Terminplan und bei der Spurensuche den Überblick; lernt Aufgaben zu delegieren. |
| adult2 | Handwerker und Glacestand | Aus „nur schnell mähen“ wird ein riesiges Projekt; lernt Budget, Massstab und Zusammenarbeit. |
| adult3 | Fest- und Dekorationsorganisatorin | Aus vielen Einladungen wird ein gemeinsames Festival; lernt die Gäste und Helfer sinnvoll einzuteilen. |
| adult4 | Ruhiger Familiencoach | Vermittelt bei Streit, trainiert den FC und findet den richtigen Moment für ein entspanntes Spiel. |
| adult5 | Kreativprofi / Buffet und Garten | Immer neue Ideen; verbindet Torte, Kartoffelsalat, Laubblasen, Deko und den Erfolg aller. |

child0 ist ein selbstständig handelnder, zugänglicher Rollstuhl-NPC und bringt taktische Ideen und Hinweise ein. Child1–5 spielen, zeichnen, helfen altersgerecht oder sind begleitet. Kein Kind wird zur wählbaren Hauptfigur, zur Wache oder in eine Gefahrenlage gemacht. Die lokale Familienbesetzung kann Aussehen und Namen personalisieren; öffentliche Tests verwenden diese Rollen, keine realen Zuordnungen.

## 2. Film-Spiel-Grammatik

**One world, one player.** Kein separater Film-Modus mit einer zweiten Spiellogik. Kurze Zwischensequenzen mit den tatsächlichen Godot-Modellen, Licht, Gesten, Blickachsen, Umgebung und Ton. Sie führen in ein Ziel, zeigen die Konsequenz oder beenden einen Spannungsbogen. Als Filmvorschau kann die Engine dieselbe Szene aufnehmen; lokale persönliche Modelle niemals in öffentliche Artefakte. Eine vorberechnete Sequenz ist optional, darf die Spielhandlung aber nicht vom Offline-Spielstand entkoppeln.

- Intro 25–35 s, Kapitelübergänge 8–18 s, Höhepunkt 20–30 s, Abspann 20–30 s. Optional abkürzen oder überspringen (Dialog-/Aktionsinformation bleibt im Tagebuch). Nicht bei jeder kleinen Interaktion Film starten.
- Kamera: 3–4 klare Einstellungen (Totale, Bewegung, Halbnah, Reaktion), sanfter Schnitt; keine unkontrollierte Kamerafahrt durch Gebäude. Kamerawechsel endet an der exakten Spielerposition mit stabiler Blickrichtung. NPCs haben echte Blickkontakte, Hand- und Fusskontakte. Alle Steuerungssperren werden bei Ende/Skip/Abbruch zurückgesetzt. Untertitel Schweizerdeutsch, stumm vollständig verständlich.
- Cutscene-Trigger bekommen stabile IDs, Abschluss/Skip genau einmal; keine direkten Belohnungen allein durch Wiedergabe. Wiederaufnahme/Neustart: abgeschlossene Sequenz bleibt abgeschlossen, laufende kann sicher übersprungen oder neu gestartet werden, Missionsziel und Gegenstände bleiben gültig.
- Lokal autorisierter Titelsong „Neighbors“ darf für Intro/Abspann verwendet werden, wenn die Datei bereitgestellt ist. Keine Rekonstruktion oder Streaming-Quelle. Ohne Musik nur Quartiergeräusche und Untertitel; niemals den Spielabschluss blockieren. Physische Steuerung und Gameplay haben Vorrang vor Filmeffekten.

## 3. Intro – C00 „Ein Morgen im Quartier“ (30 s)

**00–06 s | Totale:** Sonnenlicht über dem Hügel. Die Kamera folgt der schmalen Quartierstrasse vom Garagenhof zum Baum. Vogelgezwitscher. Wenn vorhanden, autorisierter Titelsong leise. Titel erscheint: NEIGHBORS – UNITED BY THE FENCE.

**06–13 s | Handlung:** adult2 mäht die Wiese, adult5 bläst Laub, adult0 blickt zum Grill. Ein Ball rollt durch das Bild, Kinder-NPCs spielen in ihrem Bereich. Adult2: «I ha nume chli wöue mähe.» Adult5: «De muesch aber zersch ds Loub wäg näh!»

**13–21 s | Nahaufnahme:** adult4 hebt den Ball auf und wechselt einen Blick mit child0. Adult1 entdeckt den Turnierbrief am Baum. Adult3: «Wenn mir scho mitmache, denn mache mir ou es Fescht!»

**21–30 s | Übergabe:** Der Brief füllt kurz das Bild: Turnier, eine Woche, Wanderpokal. Kamera landet hinter dem vom Spieler gewählten Erwachsenen. Titelblendung weg. Zielmarkierung: „Lies den Brief am Baum“. Ab hier volle Steuerung, Ducking von Hintergrundton, kein Lade-Unterbruch soweit technisch möglich.

## 4. Kampagne – M01 bis M27

Die ursprünglichen 47 Runtime-Schritte aus #7 bleiben auf der 0.5-Basis unverändert. Die folgenden Ziele beschreiben das vollständige geplante Spielerlebnis; zusätzliche Aufgaben und neue Eventtypen benötigen abgesprochene Daten-/Save-Migration. Belohnungswerte sind Designvorschläge, nicht zusätzliche harte Buchungen neben dem vorhandenen Ledger. Ein Misslingen muss immer eine verständliche Wiederholung, einen Alternativpfad oder einen gleichwertigen Abschluss erlauben.

### Kapitel 1 – Der Brief unter dem Baum (M01–03)
**M01 · Guten Morgen, Nachbarn.** Der Brief kündigt das Grümpelturnier an. Spreche mit zwei unterschiedlichen Erwachsenen, hole den Ball von der Strasse und die Trikotkiste aus der Garage. Trage und platziere beides beim Baum. Dialoge unterscheiden sich: adult0 denkt ans Grillieren, adult2 ans Stadion, adult1 weiss, wo die Trikots sind. Wiederholtes Gespräch zählt nicht doppelt. Tür öffnen, hinein gehen, Objekt nehmen, draussen ablegen. Ein verlorenes/abgelegtes Item bleibt lokal auffindbar. Abschluss: erste Kontakte, Hilfeleistung, Clubvision. **C01 10 s:** zwei Rollen probieren das zu grosse Trikot, einer lacht, Bildschirm zeigt frühestes Clubziel.

**M02 · Elf Freunde? Wir fangen zu dritt an.** Child0 hat eine eigene Spielidee: «Mir spiele über d Syte. I zeige öich d freie Rüüm.» Erwachsenen-Charakter wechseln, drei unterschiedliche Erwachsene einladen. Trikotfarbe und Wappen bestimmen. Kontakte werden im Clubbuch eingetragen. Wählen andere Helfer erst später, lässt sich die Mission weiterführen. Ende: Name/Wappen und erste Mannschaft werden am Platz sichtbar. **C02 12 s:** das Wappen wird aufgezogen, kurze Team-Totalen, Ziel M03.

**M03 · Der Platz muss frei werden.** adult2 und adult5 streiten freundlich, ob zuerst gemäht oder dekoriert wird. Wahl gemeinsam / alleine. Gemeinsam stärkt Zusammenhalt und weitere NPCs helfen; alleine übst du Handwerk. Mäher-/Laub-Prototyp, vier Bahnen, sichtbare Wiese, Tore aufstellen. Bonus einmal pro tatsächlich abgeschlossenem Tagesauftrag, nicht pro Neuladen. Ende: Trainingsfläche und neue Aktivitäten sichtbar. **C03 10 s:** Kamera bewegt sich vom gemähten Streifen zu einem Tor. Adult4: «So. Itz chöi mir ändlech tschutte.»

### Kapitel 2 – Der grosse Quartier-Cup (M04–07)
**M04 · Schiesst nicht alle gleichzeitig.** Drei Übungen: Pässe, Dribbling, Schuss. Der Familiencoach motiviert. Child0 kommentiert freie Räume. Erwachsene verbessern Technik, Ausdauer und Teamspiel. Bei Fehlern Hilfslinie, vereinfachte Übung oder Wiederholen. Ergebnis: erste Technikpunkte, neue Kontakte in der Trainingsgruppe. Im finalen Game kein blosser Timing-Balken: Ballbewegung und reale Steuerung pro Übung.

**M05 · Garage-Cup.** Ein betreuter Spielparcours bei der Wiese, nicht im realen Verkehr. Virtuelles Trottinett-/Roll-Geschicklichkeitsrennen, Checkpoints, Zeit, Fairplay. Kinder-NPCs spielen in gesondertem Bereich, Erwachsene steuern. Eine Niederlage motiviert neue Bestzeit, kein Story-Stop. Belohnung: Ruf und kleine QF-Prämie für abgeschlossenen Wettbewerb (nicht unbegrenzt wiederholen). Sichtbar: Zeitentafel.

**M06 · Unser erstes Derby.** Fiktives Team „Tal-Kicker“ fordert uns heraus. Spielaufbau, Pässe, Ballphysik, künftig 3v3. Ausgang Sieg / Remis / Niederlage. Sieg bringt QF-Prämie und Ruf; Teilnahme eröffnet unabhängig vom Ergebnis eine neue Bekanntschaft, Revanche möglich. Rivalität verändert Kommentare, aber keine Spielerfigur wird als Gegner markiert. **C04 12 s:** kurzer Matchausgang, Handshake, Kapitänin: «Itz wüsse mir, wo mir dran si. Am Grümpeli gseh mir üs wieder.»

**M07 · Der Wanderpokal.** Abend unter dem Baum. Der vorübergehend ausgestellte Wanderpokal fehlt, blauer Stoffpfeil am Sockel. Der Spieler untersucht den Hinweis. **C05 14 s:** Kamera fährt am leeren Sockel entlang, adult1: «Vorhär isch er no do gsi!» Adult5: «Das isch sicher nid nume dr Wind.» Geräusche im Quartier; Cut zurück, Spurensuche beginnt. Noch kein echter Diebstahl, sondern Einleitung der Rätselmechanik.

### Kapitel 3 – Operation Pokal (M08–11)
**M08 · Wer hat was gesehen?** adult1 sortiert Wäsche und findet Festwimpel. Child1 erkennt Farbe, child0 erinnert sich an Pfeilrichtung; toddler-NPCs können kleine Impulse liefern, Erwachsene untersuchen. Hinweise im Tagebuch sammeln, richtige Korrelation auswählen. Falsche Vermutung: Zusatzdialog statt Schuld oder Verlust. Belohnung: Detektivfähigkeit, neuer Hinweis.

**M09 · Der falsche Schopf.** Anklopfen, erlaubten Zugang erhalten, begrenzte fiktive Innenräume erkunden und Gegenstand betrachten. Es ist ein alter Blumentopf, kein Pokal. Adult2: «Für das hani itz dr halbi Schopf usgruumt?» Neuer Hinweis führt zum Baum hinter der Bühne.

**M10 · Der Fund.** Die rivalisierende fiktive Kapitänin erklärt: Schatzsuche als Scherz, Pokal unbeschädigt. Wahl Versöhnen, Rätselduell oder harmloser Gegenstreich. Beziehung verändert Dialoge und spätere Hilfen; alle Pfade bringen das Ziel weiter. **C06 15 s:** Pokal kommt ins Bild, Spannung löst sich in Lachen, Kamera zeigt die Wahloption und Spieler darf reagieren.

**M11 · Frieden am Grill.** Grill- und Buffet-Mission mit beiden Mannschaften. Zutaten erwirtschaften oder aus Budget kaufen, Timing und Qualität, Portionen verkaufen. Neue Bekanntschaft bietet später Unterstützung. Clubkonto wächst; bei kleinerem Budget simpler Grillabend. Ende: Einladung der Rivalen zum Fest und Vertrauensbasis. Der Spieler weiss nun, wie man Hinweise prüft, ohne vorschnell zu beschuldigen.

### Kapitel 4 – Wir bauen unsere eigene Bühne (M12–15)
**M12 · Nur schnell etwas bauen.** adult3 plant Feier, adult2 zeigt einen viel zu grossen Bühnenentwurf. Adult4: «Mir hei nid es Openair bstellt!» Wahl kleine oder grosse Bühne; Material- und Budgetaufgaben passen sich an. Wiederverwendbare virtuelle Module sammeln/platzieren (abstrakte Spielbauweise), ausgewählter Ausbau bleibt sichtbar. Weitere Arbeit, Fussball oder Hilfsauftrag verdienen die fehlenden QF. Kein Realbauleitfaden. **C07 15 s:** kleine Spielbühne wächst in kurzer Zeitraffer-Sequenz; Ende mit der tatsächlich erspielten Variante.

**M13 · Licht aus, Disco an.** adult3 dekoriert; Discokugel, Farblicht, Sitzgelegenheiten und Lautsprecher als gekaufte oder geliehene Spielobjekte. Aufbauplan, zulässige Plätze, anfassen, tragen, aufstellen. Erwachsene entscheiden Farbe und Feststil. Erfolg beeinflusst Stimmung, ohne Nutzbarkeit zu blockieren. Wettervariante bietet einen alternativen Plan.

**M14 · Die Quartierband.** Rollen verteilen, Musikbibliothek und lokale autorisierte Songs prüfen. Bandprobe und ein Anfangsslot; Rhythmusaufgaben, Team-Bonus, ein neues Lied pro erstmals abgeschlossener geforderter Probe. Setlist übersichtlich und persistent. Ohne Musikdatei stumme visuelle Timing-Übung mit generischem Slot, kein fremder Song. Abschluss: Startprogramm.

**M15 · Karaoke-Duell.** Fiktive Bühne, Erwachsenencharaktere wechseln, Spieler singt optional mit Musikdatei oder spielt Rhythmustasten; Mikrofon ist nie nötig. Trefferquote/Teamleistung schalten neue Song-Slots frei. 3/6/10 Songs für kleines/grosses/volles Fest (Balancing-Vorschlag). Überspringen von Cinematics schaltet keine Musik frei; jede gewertete Probe eindeutig. Weitere Übung oder Teamhilfe statt Sackgasse. **C08 14 s:** kurze Probe, gelungene Lichtreflexe, NPCs klatschen; Einblendung „Setlist bereit: x/y“. Nur wirklich freigeschaltete lokale Songs erklingen oder stummes Bild.

### Kapitel 5 – Das Fest nimmt Fahrt auf (M16–19)
**M16 · Flügeli, Kartoffelsalat und Glace.** Erwachsenenrollen organisieren verschiedene Stände; Spieler hilft durch Rollenwechsel und individuelle Aufgaben. Gäste bestellen, virtuelle Portionen und Zutaten, Einnahmen minus Warenkosten steigen. Setlist und bisherige Kontakte bringen Besucher; kleinere Feste bleiben gut spielbar. Die virtuelle Festkasse wird als klarer Spielgegenstand/Verbuchungsstatus dargestellt. Ende: Quartierfest bereit.

**M17 · Das beste Fest.** Eröffnungskonzert, Karaoke, Tanz, Discolicht, Fussballparcours und Buffet. Freigeschaltete Setlist spielt in der Welt, Gäste kommen abhängig von Ruf/Einladungen. Spieler jongliert zwischen Festaufträgen, kann Aufgaben delegieren. **C09 18 s:** Baum im Abendlicht, Band auf Bühne, Kameraschnitt zu Tanzfläche, Grill, Publikum; nur autorisierte lokale Aufnahme. Kamera endet hinter Spielerfigur, freie Steuerung.

**M18 · Lichter über dem Tal.** Virtuelle, rein visuelle Lichtshow und frei wählbare Farben, keine reale Anleitung für Feuerwerk. Mitten im Jubel entsteht Unordnung: plötzlich fehlt die virtuelle Festkasse. Eine rivalisierende Figur war zuletzt in der Nähe, aber das allein ist kein Beweis. **C10 20 s:** Musik wird leiser, der Kassentisch ist leer, adult1 fragt nach der Kasse, adult4 hält die aufgeregte Gruppe zurück: «Halt mau. Mir beschuldige niemer ohni Beweis.» Die Kamera zeigt den Spieler am Treffpunkt.

**M19 · Die Nacht, in der alles kippt.** In der virtuellen Welt wird ein abstrahierter Rettungseinsatz ausgelöst (Rauch/Gefahrenbereich oder abgesagte Show). Erwachsene rufen Spiel-Feuerwehr, halten Sammelplatz frei, Kinder bleiben begleitet in sicherer Zone. Parallel oder danach meldet die Spiel-Polizei den Diebstahl. Die Festkasse ist nicht durch den Spieler selbst entstanden und keine Belohnung für Schäden. Ungewisse Situation, Wahl: ruhiges Hilfeholen und Hinweise sichern, frühere Kontakte ansprechen. **C11 20–25 s:** Feuerwehrfahrzeug/Polizei kommen in stilisierter Sequenz, keine realen Opfer oder Einsatzanleitung, Abschluss mit leerer Bühne und Frage „Wie rette ich unser Fest?“. Fortschritt und sichere NPC-Zustände werden gespeichert.

### Kapitel 6 – Wieder aufstehen (M20–22)
**M20 · Alle an einen Tisch.** Drei bestätigte Spiel-Hinweise (Zeuge, eindeutig markierter Gegenstand, wiedererkanntes fiktives Symbol) entlasten die Rivalin. Fiktiver externer Täter wird durch abstrakte Verfolgungs-/Meldeaktion der virtuellen Polizei übergeben; keine baubaren Fangmethoden. Falls Hinweise fehlen, führt ein Freund zu einem neuen Hinweis oder Polizei übernimmt. Wahl arbeiten, Benefizfest, Entschuldigung. Vorige Beziehungen beeinflussen verfügbare Helfer. **C12 12 s:** rivalisierende Kapitänin bringt den Pokal zurück, sagt «Mir si Gegner uf em Platz, aber nid hie.» Das Quartier begreift die Sache und beschliesst zusammen weiterzumachen.

**M21 · Das schaffen wir zusammen.** Aufräumen, virtuelle Bühnenmodule und Dekoration wiederherstellen. Festgeld zurückgewonnen oder durch Spendeneinnahmen/Clubhilfe oder ein kleineres Fest ersetzen; keine massive Kontolöschung. Entweder Begegnung mit wiedergewonnener Kasse oder alternative Rettung: die freigeschalteten Songs machen ein Benefizkonzert möglich, das fehlende Mittel einbringt. Sichtbare Weltveränderung und gespeicherter Zustand.

**M22 · Letzte Chance.** Das letzte Training mit den Tal-Kickern. Wer vorher fair war, erhält freiwillige Hilfe; nach Rivalität wird ein Wiederholungsmatch angeboten. Neue taktische Idee, Abschluss unabhängig vom Sieg. Preisgeld und Sponsorenhilfe nur nach echter Event-Auswertung. Ende: turnierbereite Mannschaft. **C13 10 s:** kurz nach Spielschluss, Team hält Hände zusammen; „Morn z Trubschache!“

### Kapitel 7 – Das Grümpelturnier in Trubschachen (M23–26)
**M23 · Abfahrt.** Teamaufstellung, Ausrüstung, Verpflegung, Trikots, Budget. Reisepunkt und stilisierter getrennter Turnierplatz, keine ungeprüfte echte Karte. Child0 trägt durch taktische und zugängliche Beteiligung bei. **C14 12 s:** kurzer Blick auf das Ankommen, Wechsel zur Spielerperspektive am Turnierplatz, keine zweite Spielgrundlage.

**M24 · Gruppenphase.** Drei unterschiedliche fiktive Mannschaften. Gewinnen durch Pässe, Positionierung, Schuss, künftig 3v3 und Team-KI; Score, Zeit, Auswechslungen und Kontaktgewinn. Niederlage führt zu Platzierungsrunde, Teilnahme schafft Erfahrung. Kein Sieg durch blossen Dialogknopf, echte Ballspielmechanik schrittweise umsetzen. Preisgeld nur einmal pro abgeschlossenem Wettbewerb und Ereignis-ID.

**M25 · Das Finale.** Aufstellung und letzte Entscheidungen, Finale oder Platzierungsspiel. Besucher und Teamstimmung reflektieren die vorherigen Beziehungen. Bei Sieg der Pokal und höherer Preis; bei Niederlage Fairplay-/Teilnahmeprämie und eine offene Revanche. Das Ziel ist das gemeinsame Fest, nicht nur Platz 1. **C15 15 s:** dynamische Sieges- oder respektvolle Niederlagen-Variante. Kein vorgerenderter Film, der dem tatsächlichen Spielergebnis widerspricht.

**M26 · Heimkehr.** Auszeichnung/Erinnerungsmedaille heimbringen, Ausrüstung oder Clubbudget mit dem Preisgeld verbessern, Restteam einladen, finalen Konzertplan bestätigen. Wenn das Fest nach Diebstahl kleiner wurde, gibt es mit guten Kontakten eine glaubwürdige Wiederaufbau-Variante. Alle früheren Entscheidungen wirken sichtbar, nicht nur als Zahl im HUD.

### Kapitel 8 – United by the Fence (M27)
**M27 · Eine Bühne für alle.** Das Abschlussfest: Bühne, Grill, Tanz, freigeschaltete Setlist und Team. Das Quartier schaut auf den Sommer zurück. Die erwachsenen Rollen machen eine kurze humorvolle Bemerkung, abhängig von Entscheidungen (klein/gross gebaut, Hilfe, Turnier, Festkasse). Die Kinder-NPCs spielen und feiern begleitet; child0 wirkt selbstverständlich mit. **C16 25–30 s:** Kamera führt an den erspielten Gegenständen und der Mannschaft vorbei, Detail auf Pokal oder Medaille, Abendlicht über dem Baum. Adult2: «Jetz wär no Platz für e zweiti Bühne…» Adult4: «Nei.» Alle lachen. Abspann mit autorisiertem Titel falls vorhanden; zurück in frei steuerbare Welt, Endlosmodus freigeschaltet.

## 5. Nachtwache und Nebenhandlungen

N01 **Bellen:** dynamisches fiktives Hundeereignis, virtuelle Geräusch-/Lichtablenkung oder Tierdienst; kein Verletzen, Wiederholung mit eigenem Event-ID.
N02 **Nachtwache:** freiwilliger erwachsener Wachdienst, Beobachtung, Warnmarker und Nachbarschaftshilfe. [Zwei Wege in #21](../../STORY.md#n02--wache-am-baum) mit dem bestehenden Zeitwechsel ab dem Ende von M03.
N03 **Schatten bei den Garagen:** die vorhandene Clubtaschen-Meldevariante aus 0.4 beibehalten; später alternative abstrakte Verfolgung/Polizei-Handover. Eigenständiger Event ausserhalb des Festkassen-Krimis.
N04 **Quartierdetektiv:** Beweismarker und NPC-Hinweise, falscher Verdacht öffnet weiteren Dialog. Nur eindeutig fiktiver Täter.
N05 **Überraschungsfalle:** spielerisches, nicht real nachbaubares Fangmodul als temporärer Cartoon-Effekt; Polizei übernimmt. Keine Verletzung, Kinder und Tiere lösen es nicht aus.
N06 **Ruhige Nacht:** Auswertung, einmalige Belohnung, optionaler neuer Nacht-Ereignissenzyklus, freiwillig schlafen/überspringen. Keine Auszahlung für selbst erzeugte Notfälle.

Charakter-Nebenaufgaben (S01–S06) laufen neben der Hauptgeschichte: Grill/Camping; Haushalt/Wäsche/Wimpel/Karten; Rasen/Handwerk/Glace/Umbau; Einladungen/Karaoke/Disco; Familienparcours/Fussballtraining; Torte/Kartoffelsalat/Laub/Dekoration. Sammelobjekte: fiktive Clubabzeichen, Festwimpel und Erinnerungsbilder im Spiel, Tausch und neue Gestaltung. Die tatsächlichen Familienprofile, Altersangaben und Namen bleiben in lokaler privater Zuordnung; eine rein generische Öffentlichkeit ist testbar.

## 6. Ökonomie, Sport, Kontakte und Songprogression

Ein gemeinsames Wallet/Ledger. Startwerte der Basis: 100 QF pro Erwachsenen, 250 QF Clubkonto. Keine Kinder-Wallets, keine Echtgeldtransaktionen. Balance-Entwurf: Gartenarbeit 25–45 QF, Hilfe 10–30, Grill-/Glacestand Nettogewinn 30–100 je Festabschnitt, Nachtwache 30–60 bei unabhängig ausgelöster erfolgreicher Hilfe, Match-Teilnahme kleine Prämie, Sieg 30 QF Clubkonto, Turnierpodest 100–300. Nicht als feste Zahlen ins bestehende Save schreiben, bis Codex 1/5 abgleicht. Einkauf: Grillschale 80/160 QF, Kühlschrank 220, Discokugel 120, Trottinett 200, Bühnenausbau 400. Sachen spürbar benutzen, Kühlschrank lagert Zutaten, grössere Schale mehr Portionen, Bühne mehr Gäste, Trottinett neue Rennen. Kontakte werden durch faire Matches/Hilfe gewonnen, nicht nur ein anonymes XP-System: Kontakt kann Material, neue Trainingsaufgabe, Einladung oder Hinweis freischalten. Matchverlieren verhindert nicht den Storyfortschritt.

Karaoke zählt echte erfolgreiche Proben pro eindeutigem Song-Slot. Startslot + neue Slots; 3, 6, 10 als Varianten für Setlist. Status „verfügbar“ (lokales autorisiertes Audio vorhanden) getrennt von „freigeschaltet“ (Spielerfortschritt); keine fremde oder rekonstruierte Musik. Ohne Audio stiller, visueller Rhythmustest, freischaltbare neutrale Slots ohne erfundene Songnamen. Gemeinsame Proben belohnen Teamplay, wiederholte Proben verbessern Bestleistung. Shop/Quest/Turnier/Song/Cutscene verwenden eindeutige Abschluss-ID; bei Laden, Überspringen, neuer Audiodatei oder erneuter Wiedergabe keine doppelte Auszahlung. Endlosmodus bietet freiwillige tägliche Aufträge, Turniere, neue Ausrüstung, Festveranstaltungen, Nachtvarianten und Ausflüge; kein Zwang zur Echtzeit und keine permanenten Verluste.

## 7. Grafik, Figuren und Bewegungsqualität – Film *und* Spiel sind dieselben Assets

Ziel: hochwertige, stilisierte realistische Menschen, nicht Plastikspielzeug oder Kapseln. Erst generisches Testensemble; persönliche Modelle lokal. Richtige Proportionen und Körperunterschiede, glaubwürdige Kleidung, Hautmaterial, Frisuren/Bärte, Mimik, natürlicher Blick; physische Darstellung und Lesbarkeit auf kleinen Displays. Fotonähe durch reale Engine-Visuals nachweisen, keine Konzeptbilder als Spielgrafik. Keine Versprechen eines automatischen Fotodigitalisierungsprozesses, solange er nicht nachgewiesen ist.

- Locomotion: Input-relative Kamerasteuerung PC/Touch, sanfte Beschleunigung/Abbremsung, Kameraorbit mit Kollisionsschutz, Walk/Run-Geschwindigkeitsblend, Drehbewegung, Treppen/Steigungen, Bodenkontakt ohne sichtbares Gleiten, animierte Handkontakte bei Item und Türe. Jeder erwachsene Charakter bleibt responsiv; Gewicht/Grösse beeinflusst Animation statt die Bedienung zu erschweren. Kinder-NPCs eigene altersgerechte Bewegungen und autonome Zustände, Rollstuhl-NPC artikulierte Rollbewegung, Wendekreis, zugängliche Routen und Gegenstands-/Dialogteilnahme.
- Dialoge und Cinematics: gleiche Rigs, Blickziel, Gesichts-/Lippenanimation (auch ohne Sprachaufnahme), Gestik, zweites Kameraziel pro sprechender Figur, natürliche Leerlaufbewegung. Animationsblending statt Teleportieren; Filmausgang stellt Player-Kontrolle wieder her. Kamera, Audio, NPCs und Weltzustand bleiben im gleichen Projekt.
- World Art: Schweizer Architektur, Wiese, Baum, Garagen und Licht der genehmigten Basis, detaillierte Materialien, Wetter/Sonnenlicht, glaubwürdige Vegetation, sichere Wege. LOD und Schattenprofile zur Android-Performance. Realistische Bewegungsprobe samt Tag/Nacht-Szene und Kurzfilm; mindestens 30 FPS Ziel auf definierter mittlerer Zielhardware, Messung separat. PC getrennt.
- Production pipeline: pro Figur ein gemessener Referenzlauf, dann Wiederverwendung derselben konfigurierbaren Pipeline; zwei generische Erwachsenenprofile ohne Codeänderung, sechs + sechs feste Rollen und Save/Restore. Privates Modell fehlt → generischer Fallback, nie Rollenwechsel. Kein separates Spiel/Export-Paket für die Filmszenen.

## 8. Priorisierte Codex-Produktion und Abnahme

1. **0.5:** P0 Save/CI und Zusammenführung #7/#14/#15/#16. Kein neuer Loader oder Paketname. Erster realer vertikaler Film-Spiel-Schnitt: C00 Intro, M01–03 aus bereits vorhandenen Systemen, C03 Ende als echte Rückgabe der Spielersteuerung. Kurzer generischer Godot-Gameplayclip aus der laufenden Engine; headless plus visuelle Tests; APK + PC, echtes Gerät getrennt. C00 nur bei neuem Spiel, Save/Skip ohne Doppelbelohnung. Erst danach weitere Cinematics.
2. **0.6:** realistischer Figuren- und Weltlook, Bewegungs-/Kameraqualität. Godot-Screenshots/10–20 s Gameplay- und Animationsclips mit generischen Assets. Figurenauswahl und Wechsel, Berührung von Gegenständen, Boden-/Rollstuhlkontakte, lokaler Asset-Fallback; keine preisgegebenen privaten Modelle.
3. **0.7–0.8:** datengetriebene Dialog-/Missionsgraph-Erweiterung, Fussballkontakte/Preisgeld, individuelle Aktivitäten, Shop, Song-Setlist, Nacht-/Festkassenereignisse. Neue Ereignisse nur nach Save-/Step-Migration mit Integrator, keine alten IDs umnummerieren.
4. **0.9:** vollständige Kampagne, zusätzliche Sequenzen ab C04, Musik/Quartiergeräusche, Endlosmodus, QA. Der Abspann entspricht dem tatsächlich erspielten Ende; Durchlauf für Sieg/Niederlage, kleines/grosses Fest, mit/ohne Audio, Kasse zurück/alternatives Benefizfest.
5. **1.0:** gemeinsamer Android-/PC-Release erst nach tatsächlicher Funktions/Qualitätsabnahme; keine automatische Veröffentlichung im Store.

**Verantwortung:** Codex 1 (#8) integriert Kamera/Input/Szene/Save/CI; Codex 2 (#9/#14) Rig/realistische Figuren und Animation; Codex 3 (#10/#15) glaubwürdige Welt, Licht und Pfade; Codex 4 (#11/#7) Storydaten/Dialog/Sequenztrigger und Alternativen; Codex 5 (#12) echte Spielaktionen, Fussball, Kontakt/Belohnung, Wirtschaft und Karaoke-Fortschritt; Codex 6 (#13) UI, Filmüberblendungen, Untertitel, Audio und Input-Anzeigen. Dot kreative Regie und zentrale Qualitätskontrolle. Keine doppelte Implementation derselben Schnittstelle. Status im zentralen Projektauftrag #5, Integrations-Draft #6.