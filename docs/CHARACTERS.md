# NEIGHBORS – Character Engine

Die Werkstatt läuft im Godot-Desktopeditor. Sie benötigt Godot 4.8 Stable
und für neue Exporte Blender 4.3.2 mit NumPy und dem glTF-Exporter. Die
Modelle laufen nach dem Export ohne Blender. Alle Arbeitsschritte verwenden
lokale Dateien. Weitere Hinweise zu [Werkzeugen, Lizenzen und Grafikprofilen](PHASE3.md).

## Eine Person über die Werkstatt hinzufügen

1. `game/project.godot` in Godot öffnen und F5 drücken. **Werkstatt** wählen.
   Alternativ `godot --path game res://studio/editor.tscn` aufrufen.
2. **+ Neu** legt eine freie numerische Kennung fest. Unter **Person** Name,
   Alter in Jahren, Körpergrösse in Metern, Grundform, Körperfülle und
   Bewegung wählen. Unter 18 Jahren wird die Figur als NPC exportiert.
   `wheel` steht für den Rollstuhl, `crawl` für Krabbeln. Unter zwei Jahren
   ist Krabbeln die Voreinstellung, sofern kein Rollstuhl gewählt wurde.
3. Mit **Gesicht**, **Profil** und **Ganzkörper** jeweils ein Bild derselben
   Person importieren. Geeignet sind frontal ausgerichtete, scharfe Aufnahmen
   mit gleichmässigem Licht und ruhigem Hintergrund. Für Gesicht und Profil
   vom Haaransatz bis unter das Kinn zuschneiden. Für den ganzen Körper
   müssen Kopf und Füsse im Bild sein. Gruppenfotos vorher pro Person
   zuschneiden. Die Werkstatt liest PNG, JPEG und WebP.
4. **Bildwerte übernehmen** für den ersten Entwurf aktivieren. Unter **Kopf**
   und **Stil** Frisur, Bart, Schnitt, Materialfarben und Zubehör wählen.
   **Alltag** und **Dialog** bestimmen Haus, Tageszeiten, Persönlichkeit,
   Beziehungen, Fähigkeiten, Hobbys, Reaktion, Antworten und Auftrag.
   Bei Aktivität `auto` werden deutsche Stichwörter aus Hobbys und Fähigkeiten
   ausgewertet. Ein explizit gewählter Eintrag hat Vorrang.
5. Unten den ausführbaren Blender-Pfad eintragen, falls `blender` nicht im
   Suchpfad liegt. Alternativ die Umgebungsvariable `BLENDER` setzen.
   **Blender → Godot** speichert das Profil, startet Blender im Hintergrund,
   erstellt Rig, Kleidung, Clips, Textur und zwei GLBs und lädt die Vorschau.
   **Speichern** allein schreibt nur das Profil. Während des Exports warten,
   bis sich die Vorschau aktualisiert. Ein erneuter Export ersetzt die
   Ausgaben dieser Kennung. Handbearbeitete Blender-Dateien separat sichern.
6. Figur ziehen, **Gesicht** zum Vergrössern wählen und mehrere Clips prüfen.
   Bei Abweichungen Bildautomatik ausschalten, Schätzwerte korrigieren und
   erneut exportieren. **Testhof** öffnet die aktualisierte Spielauswahl.
   Für weitere Personen dieselben Schritte ausführen. Codeänderungen sind
   nicht erforderlich.

### Wie die Bildauswertung arbeitet

Der lokale Schätzer nutzt Farbstichproben und Silhouettenbreiten. Frontal
werden Haut-, Haar- und Irisfarbe, Augenabstand, Gesichtsbreite und Kiefer angenähert,
seitlich die Nasenprojektion und aus dem Ganzkörperbild die Körperfülle und
zwei Kleidungsfarben. Brillen, Schatten, Hintergründe und ein abweichender
Bildausschnitt können das Ergebnis verfälschen. Es handelt sich um einen
parametrischen Entwurf. Detaillierte Gesichtsgeometrie, Frisuren und Schnitte
erfordern eine Sichtprüfung. Der Export protokolliert fehlende Ansichten in
`missing` und Voreinstellungen in `assumptions`. Eigene Annahmen gehören in
das Feld **Annahmen**. Es werden keine Alters- oder Persönlichkeitsmerkmale
aus Gesichtern abgeleitet.

## Speicher und Datenschutz

Die Standardwerkstatt verwendet `user://atelier/`. In Godot über
**Projekt → Benutzerdatenordner öffnen** erreichbar. Im privaten Prüfarchiv
aktiviert `review/local_bundle=true` das Verzeichnis neben `game/`.
Diese Option gilt nur im Desktopeditor. Echte Profildaten, Bildimporte,
Modelle und Aufnahmen immer ausserhalb des Git-Checkouts halten.
Nur vertrauenswürdige lokale Profile und GLBs verwenden.

| Unterordner | Inhalt |
| --- | --- |
| data | Unveränderte CC0-Grunddaten und Lizenz |
| profiles | Editierbare Profile, etwa 13.json |
| references/13 | Optionale front.png, side.png und body.png |
| build/13 | Temporäre Blender-Ausgaben |
| source | Bearbeitbares Rig mit Aktionen, 13.blend |
| runtime | 13.glb, 13_lod.glb und aufgelöstes Profil 13.json |

Die Spielauswahl erkennt numerische Dateinamen dynamisch. Die Werkstatt
verwendet zwei bis sechs Ziffern. Das alte Modellpaket ohne Profildateien
bleibt kompatibel. Ohne Modelle startet die bisherige Spielfigur.

## Basisdaten und Stapelverarbeitung

Das private Archiv enthält die benötigten CC0-Dateien. Für einen frischen
Checkout die lokale [MakeHuman-Quelle](https://github.com/makehumancommunity/makehuman)
mit Stand `a8bc2d54ff0ac92e78ff71431b1023eda42bf482` bereitstellen.
Der folgende Aufruf kopiert nur die benötigten Assets und die Lizenz.
Die Pfade sind Beispiele. Als Ziel das oben beschriebene private
Werkstattverzeichnis wählen.

```sh
python tools/characters/prepare.py /pfad/zu/makehuman /privat/atelier
blender --factory-startup -b -t 2 --python-exit-code 1 -P tools/characters/build.py -- /privat/atelier 13
```

Für einen direkten Import genügt zum Beispiel folgendes Profil in
`profiles/13.json` zusammen mit den optionalen Bildern in `references/13/`.

```json
{
  "name": "Testfigur",
  "years": 28,
  "height": 1.74,
  "build": "mittel",
  "base": "feminine",
  "mobility": "walk",
  "personality": "sportlich",
  "clothing": "Karobluse, Jeans und Brille",
  "skills": "Handwerk",
  "favorites": "Tanzen",
  "home": "Hof A",
  "dialog": "Hilfst du mit?",
  "mission": "Repariere die Bank.",
  "goal": "Craft",
  "schedule": "0 Home, 7 Walk, 9 Hobby, 14 Social, 20 Home",
  "auto": true
}
```

Freitext wird mit einem begrenzten Wortschatz in `description.py` ausgewertet.
Die Werkstatt bietet die entsprechenden Parameter als Auswahlfelder an.
`base.py` passt das Grundmesh an. `build.py` baut Skelett, Skinning,
Gesichtsgelenke, Kleidung, Haare und Zubehör. `motions.py` definiert den
gemeinsamen Aktionsumfang, Zeiten, Gesichtsausdrücke und Bewegungsvarianten.
Die Routine `pose` in `build.py` überträgt sie auf das angepasste Rig.
Die kompatiblen Clips werden in jedes GLB eingebettet. Die Textur ist
128 × 128 Pixel gross und ergänzt die Vertexfarben. Der Export verwendet
maximal vier Gelenkeinflüsse pro Vertex.

## Spielen und NPCs

Das Repository startet in Bärau. **Testhof** und **Bärau** wechseln die
Szene. Für laufende Aufträge erneut dieselbe Spielfigur wählen. Das Prüfarchiv startet
direkt im Hof. Die Karte und ihre Quellen bleiben unverändert.

- WASD oder links ziehen bewegt die Figur. Umschalt verlangsamt die Bewegung.
  Rechts ziehen dreht die Kamera. Leertaste springt mit kompatiblem Rig.
- Im Hof mit E oder über die Aktionsfläche eine Kiste aufnehmen und abstellen,
  die Haustür bedienen, sitzen, reden oder am Grill arbeiten. Die Tür öffnet
  einen begehbaren Innenraum. E beendet laufende Gespräche und Sitzaktionen.
- F und G wählen eine Antwort oder im Sitzen Essen und Trinken. Über
  **Aktivität** sind Tanz, Ballspiel, Handwerk, Gartenarbeit und Mimik abrufbar.
- Tagespläne bestehen aus aufsteigenden Stunden und `Home`, `Walk`, `Hobby`
  oder `Social`. Eine Spielstunde dauert zwölf Sekunden. A* berücksichtigt
  Gebäudegrundrisse bzw. Hindernisse im Hof. Wohnorte sind gemeinsame
  Anlaufpunkte je Hauskennung, keine geokodierten Privatadressen.
  Beziehungen enthalten durch Kommas getrennte Profilnamen.
- Die Simulation ist an die geladene Szene gebunden. Stimmung und Uhrzeit
  beginnen je Szene neu. Bei Antworten und Abschlüssen sichert Godot
  Affinität, aktive und erledigte Aufträge pro Spielfigur in
  `user://progress-<ID>.json`. Die Zuordnung erfolgt über stabile
  Profilnummern. Diese daher nicht neu vergeben. Ein unbekanntes
  Speicherformat wird nicht überschrieben. Der Hof
  unterstützt einen aktiven Auftrag. Die Ziele `Lift`, `Deliver` (Kiste am
  Grill abstellen), `Grill`, `Jump`, `Dance`, `Football`, `Garden`, `Craft`
  und `Gesture` werden durch passende Ereignisse abgeschlossen.
- Die Hauptfigur verwendet das volle Mesh. NPCs laden ausser bei Ultra bevorzugt das LOD.
  Entfernte Figuren werden ab 48 m ausgeblendet. Das System verwendet zwei
  Detailstufen nach Rolle. Es lädt keine persönlichen Daten aus dem Netz.

## Tests

```sh
python -m pip install "numpy>=1.26,<3"
python -m unittest discover -s tests -v
godot --headless --path game --editor --import --quit
godot --headless --path game --quit-after 120
godot --headless --path game --fixed-fps 60 --quit-after 1600 --script ../tests/characters.gd
godot --headless --path game --fixed-fps 60 --quit-after 1600 --script ../tests/court.gd -- --no-progress
godot --headless --path game --fixed-fps 60 --quit-after 1600 --script ../tests/roster.gd
godot --headless --path game --fixed-fps 60 --quit-after 1600 --script ../tests/life.gd -- --no-progress
godot --headless --path game --script ../tests/progress.gd -- --test-progress
```

Die ersten beiden Godot-Skripte prüfen auch den Start ohne Modelle.
Die vollständigen Figuren-, Hof- und Verhaltenstests erwarten das private
Prüfprofil mit zwölf Figuren, mindestens sechs Erwachsenen und Rollstuhl.
Auf PASS und fehlende Skriptfehler achten. Der Roster-Test prüft Haupt- und
LOD-Modelle, mehrere Zeitpunkte pro Clip, Gesichtsgelenke und Dreieckszahlen.

## Android

Die veröffentlichbare Anwendung enthält keine persönlichen Modelle.
Für eine eigene debuggable Installation die gewünschten GLB-Paare samt
aufgelösten Profilen in den app-privaten Ordner `files/characters/`
übertragen. Fotos und Blender-Dateien bleiben auf dem Entwicklungsrechner.
Die Werkstatt braucht einen Desktop mit Blender. Bildrate, Speicherbedarf,
Dauer des synchronen GLB-Imports und Touchbedienung auf Android-Hardware
müssen noch gemessen werden.
