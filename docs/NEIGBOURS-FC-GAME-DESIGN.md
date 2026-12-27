# NEIGBOURS FC — UNITED BY THE FENCE

## Vision
Eigenständiges, filmisch inszeniertes 3D-Open-World-/Life-Sim-Spiel für Android. Schauplatz: ein Schweizer Quartier in Bärau, mit realen Strassen- und Geländedaten als geografischer Ausgangspunkt. Genre-Inspiration: frei begehbare Welt, wechselbare Charaktere, Missionen und zusammenhängende Geschichte. Keine Reproduktion bestehender Games, Karten, Assets, Figuren, Musik, UI oder Story.

## Identität und Optik
- Verbindlicher Spielname: **NEIGBOURS FC** (Schreibweise absichtlich wie im gelieferten Clublogo); Claim: **UNITED BY THE FENCE**.
- Filmische, leicht stilisierte Emmental-Landschaft: Schweizer Häuser, Gärten, Holz, Naturstein, grüne Hänge, goldene Abendsonne, dezenter Country-Touch (keine Western-Kostümwelt).
- Originale Designs; Fotos und Kartenscreenshots nur als interne Referenzen. Keine privaten Originalbilder, ungefragten Personenabbilder, Hausnummern oder privaten Details im öffentlichen GitHub. Beim Einsatz realer Personen und Logos vor Veröffentlichung Zustimmung einholen. Kartenquellen und Attribution beibehalten.
- Das bisherige 500×500-m-Gebiet bleibt Kerngebiet. Fussballplatz und Ilfis bei Bedarf über separat bestätigte Karten-Erweiterung mit offenen Geodaten hinzufügen.

## Spielprinzip
Freie Erkundung → Nachbarn treffen → Aufträge annehmen → üben und Fähigkeiten steigern → Material/Team/Ruf verdienen → gemeinsame Projekte freischalten → neue Geschichten und Aktivitäten erleben.
Offline zuerst, ohne Server oder Mikrofonzwang. Charaktere, dauerhafte Fortschritte und Weltzustand lokal speichern.

## Charaktere und Lernen
- Charaktereditor: Name/Pseudonym, frei wählbare fiktive Optik, Kleidung, Rolle, Stärken und Schwächen. Mehrere benannte Spielcharaktere erstellen, auch nachträglich bearbeiten.
- Umschalten zwischen spielbaren Charakteren an sicheren Punkten; jeder hat eigenes Inventar, Erfahrung, Ziel und Beziehungen.
- Fähigkeiten auf nachvollziehbaren Skalen: Ausdauer, Fussballtechnik, Teamspiel, Handwerk, Musik/Rhythmus, Organisation, soziale Zusammenarbeit.
- XP pro nachgewiesener Aktivität; Fortschritt erfolgt durch Übungen und Missionen, nicht allein Wartezeit. Level erhöhen Fähigkeiten moderat. Beispiel: Passübung steigert Technik/Teamplay; Bühnenbau erhöht Handwerk; Musikprobe Rhythmus.
- NPCs: Tagesabläufe, Zustandsautomaten für Aktivitäten, Einladungen, Vorlieben und Freundschaft. Entscheidungen innerhalb der Simulation beeinflussen Training und Verhalten, keine Behauptung über echte Personen. Keine Cloud-KI nötig für den ersten Entwurf. Optional später lokale oder regelbasierte adaptierende Gegner.
- Lernkurve fair: Wiederholungen abnehmend belohnen, neue Übungen freischalten, Teamstärken berücksichtigen. Keine Mikrotransaktionen für XP. Kein permanenter Nachteil nur wegen Nichtspielen.

## Geschichte und Kapitel
1. **Der Neuanfang**: Quartier kennenlernen, ersten Charakter erstellen, Nachbarn besuchen, kleine Hilfeleistungen.
2. **Die Mannschaft**: Beziehungen stärken, Mitspieler gewinnen, Trainingsplatz organisieren und trainieren.
3. **Das Turnier**: Aufstellung wählen, Vorbereitung, mehrere Spiele gewinnen; Rivalitäten und Zusammenarbeit über neue Dialoge.
4. **Die Bühne**: Material sammeln, Aufgaben verteilen, Bühne in Bauphasen errichten, Band gründen, proben und Auftritt vorbereiten.
5. **Das Quartierfest**: Grillstand vorbereiten, Gäste einladen, Bühnenauftritt und Turnierfinale; nach Ausgang weitere Missionen.
6. **Ausflug an die Ilfis**: Route, Picknick organisieren, Natur erkunden; nur im Spiel passende, sichere Pfade/Orte darstellen.
Kapitel sollen verzweigen können; Entscheidungen haben nachvollziehbare Konsequenzen, ohne den Spielstand zu blockieren.

## Minispiele
### Fussball
- Zuerst lokales 3-gegen-3 mit KI, Original-Trikots, vereinfachter Ballphysik, Passen/Schuss/Sprint, Torwartlogik, Tore, Spielzeit, Neustart.
- Danach größeres Turnier, Teams, Auswechslungen, Spielplan, Training, Statistiken, Pokal. Charakterfähigkeiten wirken auf Spiel, ohne Können des Spielers zu ersetzen.
- Optional Couch-/Online-Multiplayer erst nach stabiler Offline-Version.

### Bühnenbau
- Bauplan aus vereinfachten Bauteilen, Materialsammlung, Ressourcen-Inventar, Fortschritt in klaren Bauphasen: Plattform, Träger, Beleuchtung, Tonanlage.
- Virtuelle, frei erfundene Konstruktion als Spielmechanik, keine Anleitung für reale statische oder elektrische Arbeiten.
- Abnahme als Mission, Bühne bleibt im Spielstand erhalten.
- Bandmanager: Rollen Gesang, Gitarre, Bass, Schlagzeug, Proben und eingängige originale Country-/Folk-Songs.
- Karaoke/Rhythmus: Textzeilen mit synchronen Markierungen und optionaler Tonhöhen-Erkennung. Standardmodus Tap-in-time ohne Mikrofon, optional lokale Mikrofonanalyse mit ausdrücklichem Opt-in, keine Speicherung echter Stimmen. Nur neue originale oder ausdrücklich lizenzierte Musik und Texte, keine nachgebauten bekannten Songs.

### Ilfis und Freizeit
- Tagesausflug, Wegpunkte, Picknick, Naturbeobachtung, Sammelaufträge, sanfte Sommer- und Abendstimmung; Erweiterungsgebiet geographisch prüfen.
- Quartierfest, Gartenarbeit, Grillaufgabe als virtuelle Timing-Minispiele, Gespräche und gemeinsame Vorbereitung.

## Technische Architektur
Godot 4.8 / GDScript / GL Compatibility. Android Querformat. Bestehende JSON-Karte und Geodatenpipeline beibehalten.
Entkoppelte Systeme: CharacterProfile, CharacterRoster, SkillProgression, MissionGraph, WorldState, SaveService (versionierte JSON-Savefiles in user://), NPCSchedule, DialogueSystem, ActivityController, FootballController, StageConstruction, BandManager, RhythmController.
Private Referenzen/echte Namen nicht als Beispiel in Git. Testdaten vollständig fiktiv.
Gameplay-Logik datengetrieben, Unit-/Integrationstests plus Android-Gerätetests. Framebudget Ziel 30 FPS auf mittleren Android-Geräten. Mesh-Batching, LOD, Instanzen, Streaming für Erweiterungsgebiet.
Stabile Testsignatur vor größeren Spielständen, App-ID der bestehenden Testapp vorläufig beibehalten, damit Updates möglich bleiben.

## Umsetzung – priorisierte Versionen
- **0.1.1**: bestehende APK verifizieren; Avatar statt Kapsel, Original-Startmenü, Charaktereditor, Roster, ein erster Auftrag, XP & Save/Load.
- **0.2**: Charakterwechsel, Gespräche, NPC-Zeitpläne, Fahrt/Fahrrad als Transport (eigene Modelle), mindestens drei zusammenhängende Missionen.
- **0.3**: 3v3-Fussball, Training, Turnier & Pokal, Fortschritt.
- **0.4**: Bau-/Ressourcensystem, Bühne, Bandrollen, erste originelle Musik-/Karaokeübung.
- **0.5**: Fest, Ilfis-Erweiterung nach Kartendatenprüfung, Geschichte, Tag/Nacht, mehr Missionen.
- **1.0**: Performance, Stabilität, Zugänglichkeit, Offline-Saves, Original-Audio, Veröffentlichung nur nach Freigabe.

## Akzeptanz für nächsten Codex-Task (0.1.1)
1. Auf Android startbar; Menü mit Neuer Charakter/Fortsetzen; Name und Optik wählbar.
2. Mindestens zwei fiktive Charaktere anlegen, wechseln, getrennte Skillwerte sehen.
3. Ein einfaches Tutorial mit Zielmarkierung abschließen; geeignete Fähigkeit erhält XP, doppelte Belohnung wird abgewiesen.
4. Nach App-Neustart bleiben Fortschritt, ausgewählter Charakter und Missionsstatus erhalten.
5. Bestehende map-Tests und neue Fortschritts-/Save-/Quest-Tests laufen; Godot headless start ohne Fehler; Android APK erfolgreich gebaut und signaturgeprüft. Echter Smartphone-Test separat.
