# NEIGHBORS – Der Sommer, der alles verändert
Kreativkonzept für den öffentlichen Entwicklungsstand: fiktive Rollen adult0–5 / child0–5; persönliche Profile und konkrete Familienzuordnungen bleiben privat. #7 hat das tatsächliche Missionsregister und STORY.md; diese Ergänzung definiert Inhalt und geplante Konsequenzen, **nicht eine zweite Laufzeit oder neue Save-IDs**. [Dialogpaket](dot.de-CH.json) ist mit dem #7-Loader kompatibel und kann offline als user://dot.json getestet werden. 47 Steps + N03; bestehende Schlüssel sind unverändert. Die folgenden Erweiterungen sind Planungsinhalt, bis Codex sie einzeln implementiert und getestet hat.

**Aktuelle verbindliche kreative Langfassung:** [Kampagne und Film-Drehbuch](CAMPAIGN.md): 27 Hauptmissionen, sechs Nachtmissionen, sechs Charakter-Nebenhandlungen, 17 Cinematics, Festkassenkrimi, Fussballkontakte/Preisgeld, Karaoke-Setlist. Diese Übersicht bleibt Referenz; bei neueren Handlungsdetails gilt die Langfassung.

## Acht Kapitel
| Kapitel | IDs | Handlung und Einsatz | Konsequenzziel |
|---|---|---|---|
| 1 Der Brief unter dem Baum | M01–03 | Brief, Kontakte, Ball/Trikotkiste, Verein, Rasen und Tore. Der Handwerker will gleich ein Stadion; Familiencoach bremst. | Teamwahl, Wappen/Farbe, Zusammenarbeit/Handwerk. |
| 2 Der grosse Quartier-Cup | M04–07 | Training, Geschicklichkeitsrennen, erstes Derby, der ausgeliehene Pokal ist verschwunden. | Sieg oder Niederlage; Revanche möglich; Cliffhanger Stoffpfeil. |
| 3 Operation Pokal | M08–11 | Wäschewimpel, Hinweise der NPCs, falscher Blumentopf im Schopf, fiktive Rivalin stellt eine Schatzsuche. | Versöhnen/Rätselduell/Gegenstreich, danach Grillabend, keine Sackgasse. |
| 4 Wir bauen unsere eigene Bühne | M12–15 | Klein geplante Bühne wächst zum Festprojekt. Organisation und Kreativprofi balancieren Budget, Deko, Bandprobe und Karaoke. | Kleine/grosse Bühne, Ausstattung, Ressourceneinsatz. |
| 5 Das Fest nimmt Fahrt auf | M16–19 | Buffet, Glace, Tanz, virtuelle Farbshow, simulierter Notfall mit Hilfe der Spiel-Feuerwehr. | Stimmung, sichere Hilfe, reparierbare Weltzustände; keine Belohnung für Schäden. |
| 6 Wieder aufstehen | M20–22 | Morgen nach dem Fest, Rat am Baum, Aufräumen, letztes Trainingsmatch. | Arbeitseinsatz/Benefizfest/Entschuldigung, Freundschaften und Trainingshilfe. |
| 7 Grümpelturnier Trubschachen | M23–26 | Team aufstellen, Gruppenphase, Finale oder Platzierungsspiel, Heimkehr. | Pokal oder Erinnerungsmedaille; alle Ergebnisse führen zum Ende. |
| 8 United by the Fence | M27 | gemeinsames Fest und Abschluss; Erinnerungsalbum, Welt bleibt offen. | neuer Endlosmodus und wiederholbare Aktivitäten. |

**Nachtmissionen** (ab Kapitel 2, optional, nur virtuelle Effekte):
- N01 Bellen in der Nacht: Licht-/Geräusch-Warnaktion und friedlicher Tierdienst, keine verletzenden Aktionen.
- N02 Wache am Baum: Helfer einteilen und Hinweise prüfen.
- N03 Schatten bei den Garagen: fiktive entwendete Clubtasche melden; 0.4/PR #7 Meldevariante bereits vorhanden, Verfolgung und stilisierte Fangaktion geplant.
- N04 Quartierdetektiv: bestätigte Hinweise sammeln, falsche Vermutung → neuer Hinweis, ohne Unschuldige zu bestrafen.
- N05 Überraschungsfalle: abstraktes virtuelles ungefährliches Fangmodul, reine Spielanimation; Polizei übernimmt, keine nachbaubare reale Falle.
- N06 Ruhige Nacht: Aufklärung und Clubhilfe, einmalige Belohnung. Wiederkehrende Varianten mit getrennten Ereignis-IDs geplant.

## Persönlichkeitsgeschichten (geplant, kein neuer Runtime-ID-Vertrag)
- S01 Grillmeister: Camping und Grillabend, zuerst will er nur Fleisch/Grill organisieren, dann lernt er Aufgaben zu teilen. Wahl kleiner Ausflug vs gemeinsames Camp, Sammelkarte.
- S02 Haushaltsprofi: Wäscheberg und Wimpel, Termine priorisieren und delegieren; farb-/zahlenbasiertes Kartenspiel als Ruhepause.
- S03 Handwerker: kleiner Glacestand wird Grossprojekt; Budget oder Zusatzauftrag wählen, sichtbarer Ausbau.
- S04 Organisation: Einladungen, Musik und Deko abstimmen; zu viele Aufgaben → Team ansprechen statt alles allein.
- S05 Familiencoach: Spiel mit Kindern, betreuter Parcours, Teamtraining; ruhiger Humor als Konfliktlöser.
- S06 Kreativprofi: Torte, Kartoffelsalat, Laub und Deko, Aufgaben kombinieren; gemeinsames Buffet.
Kinder-NPCs wirken aktiv, altersgerecht und zugänglich mit; keine Gefahren-, Erwachsenen- oder Alkoholaufgaben.

## Geheimnisse und Endlosmodus (geplant)
Versteckte fiktive Wimpel/Clubabzeichen als Sammelreihe; Hinweis erst nach passenden Gesprächen. Kein zufälliger Echtgeldgewinn. Wiederkehrende Garten-, Grill-, Kartenspiel- und Ausflugsaufträge wechseln nach Spieltag. Stolperer und verlorene Matches haben Wiederholung/Alternative. Freundschaft und Clubruf eröffnen neue Dialoge, kosmetische Gestaltung und gemeinsame Aufgaben, nie irreversible Sackgassen. Wirtschaft nutzt bestehendes Wallet/Ledger; neue Gegenstände (Grillschale, Kühlschrank, Discokugel, Trottinett, Bühne) nur bei echten Gameplay-Schnittstellen, keine Doppelvergütung.

## Entwicklungsregeln
Kapitel-/Side-/Night-Status und Abnahme in GitHub #11 verwalten. Die optionalen Texte dürfen nur vorhandene Felder überschreiben und keine Aktionen, Reihenfolge oder Rewards ändern; strukturelle Erweiterungen erst nach Save-Migration. Fiktive Dialoge auf Schweizerdeutsch, keine Aussagen über reale Personen; lokale Personalisierung nur privat. Keine fremden Gameassets, keine nicht autorisierte Musik.

## Kreativer Vorschlag: Die verschwundene Festkasse (27.12.)
Der rote Faden: Verdiene QF durch echte Tagesaufträge, verbessere den Club, gewinne Fussballkontakte und Preisgeld; investiere in das beste Quartierfest. Neue Kontakte bringen später konkrete Hilfe (Material, Training, Auftritt oder Hinweise). M07–M10 bleiben das erste harmlose Pokalrätsel. Am Höhepunkt M16–M19 verschwindet die virtuelle Festkasse – ein wirklicher Diebstahl in der fiktiven Welt statt einer zweiten Schatzsuche. Eine rivalisierende Spielfigur gerät zunächst in Verdacht, bestätigte Hinweise entlasten sie. Ein vollständig fiktiver externer Täter ist verantwortlich. Erwachsene ermitteln mit Spiel-Polizei; Verfolgung und Fangaktion bleiben abstrakte Spielhandlungen. Kinder-NPCs bleiben in sicheren Bereichen. Freundschaften ermöglichen Hinweise, Rückgewinnung oder Unterstützung zur Rettung des Fests. Falls die verlorene Kasse nicht zurückkommt, ermöglichen Spendeneinnahmen/Benefizfest oder ein kleineres Fest weitere Handlung; keine Sackgasse. M20–M22 verbinden Aufarbeitung, Wiederaufbau und Vorbereitung; M23–M27 Turnierpreisgeld, Konzertfinale und Endlosmodus. Vorschlag, noch keine implementierte Mission. M01–M27/N01–N06 und Save-Indizes erhalten; neue Events mit Codex 1/4/5 koordinieren, keine zweite Missionslogik.

## Karaoke als Voraussetzung fürs Fest (Creative Direction, 27.12.)
Karaoke ist ein Fortschrittssystem, kein isoliertes Minispiel: Die Band erhält zunächst einen freigegebenen Einstiegstitel aus der lokalen autorisierten Frescoflow-Bibliothek. M14–M15: Proben, Rhythmus-Timing und gemeinsame Karaoke-Runden erhöhen Musik/Teamspiel. Ein neuer Song-Slot wird erst durch eine erfolgreiche, noch nicht gewertete Probe freigeschaltet. Vorschlag zum Balancing: 3 Songs für kleines Fest, 6 für grosses Quartierfest, 10 für volle Konzert-Setlist. Zusätzliche Songs erlauben längere Auftritte, erhöhen Feststimmung und zusätzliche virtuelle Einnahmen; Gäste/Kontakte kommen je nach Programm. Wiederholungen verbessern Können, aber geben keine doppelte Freischaltung oder unendliches Geld; bei Scheitern frei wiederholen, Teamhilfe oder einfacher Rhythmusmodus ermöglichen Fortschritt. Im Menü sichtbar: freigegebene Songs, verfügbare autorisierte Dateien, nächste Probe, gewählte Setlist, benötigte Mindestzahl. Kein Echtgeldkauf. Beim Diebstahl kann das erspielte Konzert ein Benefizfest retten; bereits erworbene Songs bleiben erhalten.
Technisch gemeinsam mit #11/#12/#13: persistente Song-IDs, unlock state und best score im gemeinsamen Save, einmalige Abschluss-Event-ID. Keine fremden Songs, keine heruntergeladenen Spotify-Aufnahmen, keine aus dem Modell rekonstruierten Melodien oder Texte. Nur lokal bereitgestellte und autorisierte Frescoflow-Dateien; ohne Musikdatei stille visuelle Timing-Übung mit generischen Test-Slots, keine behauptete Audioverfügbarkeit und keine Story-Sackgasse. Mindestens drei deterministische Fixture-Slots für Tests; neues oder fehlendes lokales Audio ändert keine Unlock-ID. Abnahme: vorher gesperrte Slots, drei unterschiedliche erfolgreiche Übungen, Setlist und Mindestziel, Save/Restart, fehlende Dateien, erneute Probe ohne doppelte Freischaltung. Vollständiger Modus geplant, Basis hat nur vereinfachtes Rhythmus-Timing.
