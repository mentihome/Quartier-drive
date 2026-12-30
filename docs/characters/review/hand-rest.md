# Handform beim Blender-Export · #9

![Godot-Aufnahme der beiden Hände des fiktiven Testprofils 42 in drei Detailstufen](hand-rest.jpg)

Je Paar steht links der Generator aus df833a4 und rechts die Korrektur aus 2b5fc3b. Das erste Paar zeigt die linke Hand der Figur, das zweite die rechte. Die Zeilen zeigen von oben nach unten die hohe, mittlere und reduzierte Stufe. Beide Durchläufe verwenden das unveränderte fiktive Profil 42, Blender 4.3.2 und die Spielerbibliothek des bestehenden Projekts unter Godot 4.8 mit dem Kompatibilitätsrenderer. Die Prüfkamera blickt von schräg aussen auf das Handgelenk. Abstände, Licht und Zeitpunkt im Ruhezyklus (0,52 s) sind gleich.

Die alte Höhenmaske wechselte mitten in den Fingerkuppen zwischen dem skalierten und dem ursprünglichen Netz. Jetzt hält die seitliche Position der ausgestreckten Hand die Finger auch unterhalb eines Meters im selben Bezugssystem wie die Handwurzel. Die maximale Längenabweichung einer Handkante gegenüber dem unverformten Rig-Netz fiel vor der Unterteilung beim Profil 42 von 59,0 auf 0,39 mm. Die Maske verändert keine Animationen.

Für die Prüfung mit vorbereiteten MakeHuman-Daten und fiktiven Profilen im Atelier den folgenden Befehl aus dem Projektstamm starten.

```bash
blender -b -t 2 --disable-autoexec --python-exit-code 1 -P tools/characters/check_hands.py -- "$atelier" 42
```

Der Vergleich umfasst 1 708 Vierecke pro Hand. Alle zwölf fiktiven Profile 41 bis 52 blieben nach der Änderung unter 1 mm. Der Test in `review.sh after` prüft die drei dort erzeugten Profile 41 bis 43 mit einer Toleranz von 2 mm. Die Kantenprüfung deckt weder Ärmel noch Fingerkontakte in Bewegung ab. Beim langen Ärmel reicht die Stofffarbe noch auf den Handrücken. Das mitgelieferte Spielpaket wurde für diesen Generatortest nicht neu gebündelt.
