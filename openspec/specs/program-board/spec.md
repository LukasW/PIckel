# program-board

## Purpose

Das Program Board zeigt ein PI als Raster Teams × Iterationen, auf dem Features eingeplant werden und Überlast sichtbar ist. Es ersetzt die Klebezettel-Wand.

## Requirements

### Requirement: Raster und Backlog anzeigen

Das Board SHALL eine Zeile pro Team (alphabetisch) und eine Spalte pro Iteration (zeitlich) mit Name und Zeitraum (TT.MM.) zeigen, dazu eine Backlog-Spalte mit den nicht eingeplanten Features als Karten mit Titel, WSJF-Rang und Schätzung, sortiert wie das Backlog. Es ist von der Detailseite des PI aus erreichbar; ein unbekanntes PI ergibt 404.

#### Scenario: Board liefert Teams, Iterationen und Backlog

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Zebra"
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **WHEN** ich das Board von "PI 27.1" abrufe
- **THEN** hat das Board die Zeilen "Adler", "Zebra"
- **AND** hat das Board 6 Spalten, die letzte ist "IP"
- **AND** liegt "Portal" im Backlog des Boards

#### Scenario: Board eines unbekannten PI

- **GIVEN** eine leere Teamliste
- **WHEN** ich das Board eines unbekannten PI abrufe
- **THEN** antwortet der Server mit 404 und der Meldung "Das PI gibt es nicht."

### Requirement: Darstellung des Rasters

Das Board SHALL die IP-Iteration sichtbar absetzen, die Spalte der Teams mit «Team» überschreiben, die Kopfzeile mit einer Linie von der ersten Team-Zeile trennen und die Fensterbreite abzüglich des Seitenrands nutzen. Bei 1400 px stehen Backlog und ein PI mit drei Iterationen und einer IP-Iteration ohne waagrechtes Scrollen nebeneinander.

#### Scenario: IP-Iteration ist auf dem Board abgesetzt

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **WHEN** ich das Board von "PI 27.1" öffne
- **THEN** ist die Spalte "IP" als IP-Iteration markiert

#### Scenario: Board nutzt die volle Fensterbreite

- **GIVEN** eine leere Teamliste
- **AND** ein PI
- **WHEN** ich das Board des PI öffne
- **THEN** sind Kopfzeile und Inhalt nicht auf die Lesebreite der übrigen Seiten begrenzt
- **AND** auf der Liste der Program Increments sind sie es weiterhin

#### Scenario: Board zeigt die Überschrift der Team-Spalte

- **GIVEN** eine leere Teamliste
- **AND** das Board eines PI mit den Teams "Adler" und "Zebra"
- **WHEN** ich das Board öffne
- **THEN** trägt die erste Spalte die Überschrift "Team"

### Requirement: Hinweise ohne Teams oder Features

Das Board SHALL ohne Teams statt des Rasters einen Hinweis mit Link zur Teamseite zeigen. Ein leeres Backlog zeigt ohne Features im PI einen Link zu dessen Detailseite, sonst «Alle Features sind eingeplant.»

#### Scenario: Board ohne Teams zeigt einen Hinweis

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** eine leere Teamliste
- **WHEN** ich das Board von "PI 27.1" öffne
- **THEN** sehe ich den Hinweis "Noch keine Teams. Erfasse zuerst die Teams des ART."

#### Scenario: Leeres Backlog auf dem Board zeigt einen Hinweis

- **GIVEN** eine leere Teamliste
- **AND** das Board eines PI, dessen Features alle eingeplant sind
- **WHEN** ich das Board öffne
- **THEN** zeigt das Backlog "Alle Features sind eingeplant."

#### Scenario: Board ohne Features verweist auf die Detailseite

- **GIVEN** eine leere Teamliste
- **AND** das Board eines PI ohne Features
- **WHEN** ich das Board öffne
- **THEN** zeigt das Backlog "Noch keine Features." mit einem Link zur Detailseite des PI

### Requirement: Feature einplanen

Das System SHALL ein Feature in höchstens eine Zelle Team × Iteration einplanen, in eine andere Zelle verschieben und zurück ins Backlog nehmen, per Drag & Drop auf dem Board. Innerhalb einer Zelle gilt die Reihenfolge des Backlogs. Das Bearbeiten eines Features ändert seine Einplanung nicht.

#### Scenario: Feature wird in eine Zelle eingeplant

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **WHEN** ich "Portal" bei "Adler" in "Iteration 2" einplane
- **THEN** liegt "Portal" auf dem Board bei "Adler" in "Iteration 2"
- **AND** liegt "Portal" nicht mehr im Backlog des Boards

#### Scenario: Eingeplantes Feature wird verschoben

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** das Team "Zebra"
- **AND** im PI "PI 27.1" das Feature "Portal" bei "Adler" in "Iteration 2" eingeplant
- **WHEN** ich "Portal" bei "Zebra" in "Iteration 3" einplane
- **THEN** liegt "Portal" auf dem Board bei "Zebra" in "Iteration 3"

#### Scenario: Eingeplantes Feature geht zurück ins Backlog

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" bei "Adler" in "Iteration 2" eingeplant
- **WHEN** ich "Portal" zurück ins Backlog nehme
- **THEN** liegt "Portal" im Backlog des Boards

#### Scenario: Bearbeiten eines eingeplanten Features lässt die Einplanung stehen

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" bei "Adler" in "Iteration 2" eingeplant
- **WHEN** ich "Portal" in "Portal neu" umbenenne
- **THEN** liegt "Portal neu" auf dem Board bei "Adler" in "Iteration 2"

### Requirement: Ungültiges Einplanen ablehnen

Das System SHALL das Einplanen in die IP-Iteration, in eine Iteration ausserhalb des PI und ohne Team oder Iteration mit einer verständlichen Meldung ablehnen; ein unbekanntes Team ergibt 404.

#### Scenario: Einplanen in die IP-Iteration wird abgelehnt

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **WHEN** ich "Portal" bei "Adler" in "IP" einplane
- **THEN** wird das Einplanen mit der Meldung "In der IP-Iteration wird keine Feature-Arbeit geplant." abgelehnt

#### Scenario: Einplanen in eine Iteration, die es im PI nicht gibt, wird abgelehnt

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **WHEN** ich "Portal" bei "Adler" in die Iteration Nummer 7 einplane
- **THEN** wird das Einplanen mit der Meldung "Die Iteration gehört nicht zu diesem PI." abgelehnt

#### Scenario: Einplanen ohne Team und Iteration wird abgelehnt

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **WHEN** ich "Portal" ohne Team und Iteration einplane
- **THEN** wird das Einplanen mit der Meldung "Team und Iteration sind Pflicht." abgelehnt

#### Scenario: Einplanen bei einem unbekannten Team wird abgelehnt

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **WHEN** ich "Portal" bei einem unbekannten Team in "Iteration 2" einplane
- **THEN** antwortet der Server mit 404 und der Meldung "Das Team gibt es nicht."

### Requirement: Einplanen ohne Maus

Jede Karte SHALL sich auch ohne Maus über die Aktion «Einplanen …» einplanen, verschieben und zurücknehmen lassen.

#### Scenario: Karte wird ohne Maus eingeplant und zurückgenommen

- **GIVEN** eine leere Teamliste
- **AND** das Feature "Portal" im Backlog des Boards
- **WHEN** ich bei "Portal" die Aktion "Einplanen …" öffne
- **AND** ich das Team "Adler" und "Iteration 2" wähle und "Einplanen" auslöse
- **THEN** wird "Portal" bei "Adler" in "Iteration 2" eingeplant
- **AND** die IP-Iteration steht nicht zur Auswahl
- **AND** bei "Portal" gibt es die Aktion "Zurück ins Backlog"

### Requirement: Karte bleibt bei Misserfolg am Ort

Das Board SHALL eine Karte an ihren bisherigen Ort zurücklegen, wenn das Speichern fehlschlägt, und dazu eine Meldung zeigen. Wird sie ausserhalb einer Ablage losgelassen, bleibt sie an ihrem Ort; über der IP-Iteration erscheint dazu die Meldung, dass dort keine Feature-Arbeit geplant wird.

#### Scenario: Gescheitertes Speichern nimmt die Karte zurück

- **GIVEN** eine leere Teamliste
- **AND** das Feature "Portal" bei "Adler" in "Iteration 2" eingeplant
- **WHEN** ich "Portal" bei "Zebra" in "Iteration 3" einplane und das Speichern fehlschlägt
- **THEN** liegt "Portal" wieder bei "Adler" in "Iteration 2"
- **AND** eine Meldung erscheint über dem Board

#### Scenario: Karte über der IP-Iteration losgelassen bleibt an ihrem Ort

- **GIVEN** eine leere Teamliste
- **AND** das Feature "Portal" bei "Adler" in "Iteration 2" eingeplant
- **WHEN** ich "Portal" über die Zellen von "Adler" ziehe und über "IP" loslasse
- **THEN** liegt "Portal" weiter bei "Adler" in "Iteration 2"
- **AND** über dem Board steht "In der IP-Iteration wird keine Feature-Arbeit geplant."

#### Scenario: Karte ausserhalb einer Ablage losgelassen bleibt an ihrem Ort

- **GIVEN** eine leere Teamliste
- **AND** das Feature "Portal" im Backlog des Boards
- **WHEN** ich "Portal" über die Zelle von "Adler" in "Iteration 1" ziehe und neben dem Raster loslasse
- **THEN** liegt "Portal" weiter im Backlog des Boards
- **AND** über dem Board steht keine Meldung

### Requirement: Entferntes Team gibt Features zurück

Das System SHALL beim Entfernen eines Teams dessen eingeplante Features in allen PIs zurück ins Backlog legen.

#### Scenario: Entferntes Team gibt seine Features ins Backlog zurück

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" bei "Adler" in "Iteration 2" eingeplant
- **WHEN** ich das Team "Adler" entferne
- **THEN** liegt "Portal" im Backlog des Boards

#### Scenario: Entferntes Team gibt seine Features in allen PIs zurück

- **GIVEN** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das PI "PI 27.2" vom "2027-04-05" bis "2027-06-25" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler"
- **AND** im PI "PI 27.1" das Feature "Portal" bei "Adler" in "Iteration 2" eingeplant
- **AND** im PI "PI 27.2" das Feature "Suche" bei "Adler" in "Iteration 3" eingeplant
- **WHEN** ich das Team "Adler" entferne
- **THEN** liegt "Portal" im Backlog des Boards
- **AND** liegt "Suche" im Backlog des Boards

### Requirement: Kapazität pro Zelle anzeigen

Jede Zelle ausser in der IP-Iteration SHALL «geplant / verfügbar SP» zeigen. Geplant ist die Summe der Schätzungen der Features in der Zelle, wobei Features ohne Schätzung 0 zählen und den Hinweis «ohne Schätzung» tragen; verfügbar ist die erfasste Kapazität, ohne Eintrag 0.

#### Scenario: Board liefert die Kapazität pro Zelle

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Adler" mit der Kapazität 20 in "Iteration 1" von "PI 27.1"
- **WHEN** ich das Board von "PI 27.1" abrufe
- **THEN** liefert das Board für "Adler" in "Iteration 1" die Kapazität 20
- **AND** liefert das Board für "Adler" in "Iteration 2" die Kapazität 0
- **AND** liefert das Board für die IP-Iteration keine Kapazität

#### Scenario: Zelle zeigt geplant gegenüber verfügbar

- **GIVEN** das Team "Adler" mit der Kapazität 20 in "Iteration 1" auf dem Board
- **AND** das Feature "Portal" mit Schätzung 13 bei "Adler" in "Iteration 1"
- **WHEN** ich das Board öffne
- **THEN** zeigt die Zelle "Adler" × "Iteration 1" «13 / 20 SP»
- **AND** ist die Zelle "Adler" × "Iteration 1" nicht als Überlast markiert
- **AND** zeigt die IP-Iteration keine Kapazität

#### Scenario: Feature ohne Schätzung zählt 0

- **GIVEN** das Team "Adler" ohne Kapazität auf dem Board
- **AND** das Feature "Login" ohne Schätzung bei "Adler" in "Iteration 1"
- **WHEN** ich das Board öffne
- **THEN** zeigt die Zelle "Adler" × "Iteration 1" «0 / 0 SP»
- **AND** trägt die Karte "Login" den Hinweis «ohne Schätzung»

### Requirement: Überlast anzeigen

Das Board SHALL eine Zelle rot hervorheben und mit «Überlast» beschriften, wenn geplant grösser als verfügbar ist. Das Einplanen über die Kapazität bleibt erlaubt.

#### Scenario: Zelle über der Kapazität ist überlastet

- **GIVEN** das Team "Adler" mit der Kapazität 20 in "Iteration 1" auf dem Board
- **AND** die Features "Portal" mit Schätzung 13 und "Suche" mit Schätzung 8 bei "Adler" in "Iteration 1"
- **WHEN** ich das Board öffne
- **THEN** zeigt die Zelle "Adler" × "Iteration 1" «21 / 20 SP»
- **AND** ist die Zelle rot hervorgehoben und mit «Überlast» beschriftet

#### Scenario: Genau ausgelastete Zelle ist nicht überlastet

- **GIVEN** das Team "Adler" mit der Kapazität 13 in "Iteration 1" auf dem Board
- **AND** das Feature "Portal" mit Schätzung 13 bei "Adler" in "Iteration 1"
- **WHEN** ich das Board öffne
- **THEN** ist die Zelle "Adler" × "Iteration 1" nicht als Überlast markiert

### Requirement: Kapazität folgt dem Einplanen

Die Werte der Zellen SHALL nach dem Einplanen, Verschieben oder Zurücknehmen eines Features ohne Neuladen stimmen.

#### Scenario: Werte folgen dem Einplanen ohne Neuladen

- **GIVEN** das Team "Adler" mit der Kapazität 10 in "Iteration 1" und in "Iteration 2" auf dem Board
- **AND** das Feature "Portal" mit Schätzung 8 bei "Adler" in "Iteration 1"
- **WHEN** ich "Portal" nach "Adler" × "Iteration 2" verschiebe
- **THEN** zeigt die Zelle "Adler" × "Iteration 1" «0 / 10 SP» und die Zelle "Adler" × "Iteration 2" «8 / 10 SP»
- **AND** schlägt das Speichern fehl, zeigen beide Zellen wieder die Werte von vorher
