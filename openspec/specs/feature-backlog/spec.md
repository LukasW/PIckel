# feature-backlog

## Purpose

Features eines PI erfassen, priorisieren, bearbeiten und löschen, damit das Planning mit einer aktuellen, nach WSJF-Rang geordneten Liste startet.

## Requirements

### Requirement: Feature erfassen

Das System SHALL ein Feature im Backlog eines PI erfassen; es gehört zu diesem PI und ist noch nicht eingeplant. Nur der Titel ist Pflicht. Ein unbekanntes PI beantwortet das System mit 404.

#### Scenario: Feature wird erfasst und erscheint im Backlog

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature "Self-Service-Portal" mit WSJF-Rang 1, Owner "Anna" und Schätzung 21 erfasse
- **THEN** erscheint "Self-Service-Portal" im Backlog von "PI 27.1"
- **AND** ist "Self-Service-Portal" nicht eingeplant

#### Scenario: Feature nur mit Titel wird erfasst

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature "Login" ohne weitere Angaben erfasse
- **THEN** erscheint "Login" im Backlog von "PI 27.1"

#### Scenario: Feature in einem unbekannten PI wird abgelehnt

- **WHEN** ich in einem unbekannten PI das Feature "Login" erfasse
- **THEN** antwortet der Server mit 404 und der Meldung "Das PI gibt es nicht."

### Requirement: Angaben des Features prüfen

Das System SHALL Angaben ausserhalb dieser Regeln mit 400 und einer Meldung ablehnen: Titel getrimmt und höchstens 200 Zeichen, Beschreibung höchstens 5000 Zeichen, WSJF-Rang ganze Zahl ab 1, Owner höchstens 100 Zeichen, Schätzung ganze Zahl ab 0 in Story Points.

#### Scenario: Feature ohne Titel wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature " " erfasse
- **THEN** wird das Erfassen mit der Meldung "Der Titel darf nicht leer sein." abgelehnt

#### Scenario: WSJF-Rang 0 wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature "Login" mit WSJF-Rang 0 erfasse
- **THEN** wird das Erfassen mit der Meldung "Der WSJF-Rang muss eine ganze Zahl ab 1 sein." abgelehnt

#### Scenario: Negative Schätzung wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature "Login" mit Schätzung -1 erfasse
- **THEN** wird das Erfassen mit der Meldung "Die Schätzung muss eine ganze Zahl ab 0 sein." abgelehnt

### Requirement: Formular meldet Fehler am Feld

Das Formular SHALL fehlende oder ungültige Angaben am betroffenen Feld anzeigen und dann nichts anlegen.

#### Scenario: Formular zeigt ungültige Angaben am Feld und legt nichts an

- **GIVEN** das Backlog eines PI
- **WHEN** ich das Formular mit leerem Titel, WSJF-Rang 0 oder Schätzung -1 absende
- **THEN** steht die Meldung am betroffenen Feld
- **AND** es wird nichts angelegt

### Requirement: Backlog sortiert anzeigen

Das System SHALL die Features eines PI mit Titel, WSJF-Rang, Owner und Schätzung aufsteigend nach WSJF-Rang auflisten, Features ohne Rang am Ende und bei gleichem Rang nach Titel ohne Rücksicht auf Gross- und Kleinschreibung.

#### Scenario: Backlog ist nach WSJF-Rang und Titel sortiert

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature "Suche" ohne weitere Angaben erfasse
- **AND** ich im PI "PI 27.1" das Feature "archiv" ohne weitere Angaben erfasse
- **AND** ich im PI "PI 27.1" das Feature "Bericht" mit WSJF-Rang 10 erfasse
- **AND** ich im PI "PI 27.1" das Feature "Zahlung" mit WSJF-Rang 2 erfasse
- **AND** ich im PI "PI 27.1" das Feature "login" mit WSJF-Rang 2 erfasse
- **AND** ich im PI "PI 27.1" das Feature "Export" mit WSJF-Rang 1 erfasse
- **THEN** zeigt das Backlog von "PI 27.1" die Features "Export, login, Zahlung, Bericht, archiv, Suche"

#### Scenario: Backlog ist nach WSJF-Rang sortiert, ohne Rang am Ende

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **AND** im PI "PI 27.1" das Feature "Suche" mit WSJF-Rang 2
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **THEN** zeigt das Backlog von "PI 27.1" die Features "Portal", "Suche", "Login" in dieser Reihenfolge

#### Scenario: Gleicher Rang wird nach Titel sortiert

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Suche" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Export" mit WSJF-Rang 1
- **THEN** zeigt das Backlog von "PI 27.1" die Features "Export", "Suche" in dieser Reihenfolge

### Requirement: Leerzustand des Backlogs

Das Backlog SHALL ohne Features darauf hinweisen, das erste Feature zu erfassen oder eine CSV-Datei zu importieren.

#### Scenario: Leerzustand ohne Features

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich das Backlog von "PI 27.1" öffne
- **THEN** sehe ich den Hinweis "Noch keine Features. Erfasse das erste Feature oder importiere eine CSV-Datei."

### Requirement: Feature bearbeiten

Das System SHALL ein Feature mit denselben Regeln wie beim Erfassen ändern. Bearbeitet wird es in seiner Zeile, höchstens eines zugleich; das Formular zum Erfassen bleibt dabei leer.

#### Scenario: Feature wird bearbeitet

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **WHEN** ich beim Feature "Login" den WSJF-Rang auf 3 und die Schätzung auf 8 setze
- **THEN** hat "Login" den WSJF-Rang 3 und die Schätzung 8

#### Scenario: Bearbeiten mit leerem Titel wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **WHEN** ich beim Feature "Login" den Titel auf " " setze
- **THEN** wird das Bearbeiten mit der Meldung "Der Titel darf nicht leer sein." abgelehnt

#### Scenario: Feature wird in seiner Zeile bearbeitet

- **GIVEN** das Backlog mit den Features "Login" und "Shop"
- **WHEN** ich bei "Shop" "Bearbeiten" wähle
- **THEN** wird die Zeile von "Shop" zum Formular mit seinen Angaben
- **AND** das Formular zum Erfassen bleibt leer
- **AND** nach "Speichern" zeigt die Zeile die neuen Angaben

### Requirement: Feature löschen

Das System SHALL ein Feature nach einer Bestätigung in der Oberfläche löschen.

#### Scenario: Feature wird gelöscht

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **WHEN** ich das Feature "Login" lösche
- **THEN** ist das Backlog von "PI 27.1" leer

#### Scenario: Löschen verlangt eine Bestätigung

- **GIVEN** das Backlog eines PI mit dem Feature "Login"
- **WHEN** ich beim Feature "Login" auf «Löschen» klicke
- **THEN** wird noch nichts gelöscht, erst «Wirklich löschen» löscht das Feature; «Abbrechen» behält es

### Requirement: Nur Features des eigenen PI ändern

Das System SHALL das Bearbeiten und Löschen eines unbekannten Features oder eines Features aus einem anderen PI mit 404 und einer Meldung ablehnen.

#### Scenario: Unbekanntes Feature lässt sich nicht bearbeiten

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature mit der ID `<id>` bearbeite
- **THEN** antwortet der Server mit 404 und der Meldung "Das Feature gibt es nicht."
- **AND** das gilt für jeden Wert von `<id>`: `6f1c2b7e-0d4a-4c1e-9b7a-2f3e4d5c6b7a`, `keine-uuid`

#### Scenario: Unbekanntes Feature lässt sich nicht löschen

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich im PI "PI 27.1" das Feature mit der ID `<id>` lösche
- **THEN** antwortet der Server mit 404 und der Meldung "Das Feature gibt es nicht."
- **AND** das gilt für jeden Wert von `<id>`: `6f1c2b7e-0d4a-4c1e-9b7a-2f3e4d5c6b7a`, `keine-uuid`

#### Scenario: Feature eines anderen PI lässt sich dort nicht bearbeiten

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** das PI "PI 27.2" vom "2027-04-05" bis "2027-06-25"
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **WHEN** ich das Feature "Login" im PI "PI 27.2" bearbeite
- **THEN** antwortet der Server mit 404 und der Meldung "Das Feature gibt es nicht."
- **AND** erscheint "Login" weiterhin im Backlog von "PI 27.1"

#### Scenario: Feature eines anderen PI lässt sich dort nicht löschen

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** das PI "PI 27.2" vom "2027-04-05" bis "2027-06-25"
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **WHEN** ich das Feature "Login" im PI "PI 27.2" lösche
- **THEN** antwortet der Server mit 404 und der Meldung "Das Feature gibt es nicht."
- **AND** erscheint "Login" weiterhin im Backlog von "PI 27.1"
