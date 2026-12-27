# Bärau – 500 × 500 m

Ein 500 × 500 m grosser Ausschnitt in Bärau, Schweiz. Die privaten Mittelpunktdaten bleiben ausserhalb des öffentlichen Repositorys.
Lokale Spielkoordinaten reichen von -250 bis +250 m.

## Quellen und Lizenz
- Amtliches Gebäudeadressverzeichnis / GeoAdmin SearchServer nur zur Verortung; keine Rohdaten aus dem Adressregister gespeichert.
- OpenStreetMap: heruntergeladen am 27.12.2026 über API 0.6, Bounding Box 7.8090,46.9289,7.8160,46.9337. © OpenStreetMap contributors, [ODbL 1.0](https://www.openstreetmap.org/copyright). Der abgeleitete OSM-Kartendatensatz ist unter ODbL weiterzugeben; bei öffentlicher Nutzung die entsprechenden Daten-/Hinweispflichten einhalten. Rohdatei enthält unnötige Metadaten und bleibt ausserhalb des Repos.
- swisstopo swissALTI3D 2025, 2 m Höhenmodell, Kacheln 2628-1197 und 2628-1198, STAC collection ch.swisstopo.swissalti3d. © swisstopo. Bedingungen: https://www.swisstopo.admin.ch/de/nutzungsbedingungen-kostenlose-geodaten-und-geodienste . Das Spiel nutzt ein auf 10 m gerastertes Höhenmodell, keine Fototexturen.
- Gebäudegrundrisse aus OSM; Höhen aus OSM falls angegeben, sonst geschätzt. Multipolygon-Relationen und Innenhöfe, Dachform, Brücken, Tunnel und separate Höhenlagen sind nicht vollständig ausgewertet. Keine realen Fassaden oder Adressbeschriftungen.

## Reproduktion
Benötigt GDAL samt Python-Bindings (Debian/Ubuntu: gdal-bin python3-gdal), curl. Python über /usr/bin/python3 ausführen, sofern GDAL dort installiert ist.

1. Download OSM XML: curl -fL 'https://api.openstreetmap.org/api/0.6/map?bbox=7.8090,46.9289,7.8160,46.9337' -o data/raw/osm.xml
2. STAC: https://data.geo.admin.ch/api/stac/v0.9/collections/ch.swisstopo.swissalti3d/items?bbox=7.8090,46.9289,7.8160,46.9337&limit=10 — wähle die beiden 2025-Kacheln im 2-m-TIF-Format.
3. gdalbuildvrt data/raw/terrain.vrt data/raw/swissalti3d*.tif
4. gdalwarp -overwrite -te EAST_MINUS_255 NORTH_MINUS_255 EAST_PLUS_255 NORTH_PLUS_255 -ts 51 51 -r bilinear data/raw/terrain.vrt data/raw/terrain-grid.tif
5. /usr/bin/python3 tools/import_quartier.py --osm data/raw/osm.xml --terrain data/raw/terrain-grid.tif --east EAST --north NORTH --name "Bärau - Bäregg"

Die Raster-Pixelmittelpunkte decken exakt -250 bis +250 m im 10-m-Abstand ab. Das resultierende JSON enthält lokale Koordinaten, das Höhenraster, Quellvermerke und einen Spawn auf einer Strasse. Rohdaten werden ignoriert. Für neue Quartiere Mittelpunkt und Grenzen berechnen, neue Downloads verwenden und vor Import bestätigen lassen.
