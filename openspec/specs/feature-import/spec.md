# feature-import

## Purpose

Features aus einer CSV-Datei ins Backlog eines PI importieren, damit niemand sie aus dem Issue-Tracker abtippen muss.

## Requirements

### Requirement: CSV importieren

Das System SHALL eine CSV-Datei in UTF-8 mit Kopfzeile ins Backlog eines PI importieren; jede Datenzeile wird ein neues Feature, ohne Abgleich mit bestehenden. Trennzeichen (Semikolon oder Komma) erkennt es an der Kopfzeile, und Felder in Anführungszeichen dürfen Trennzeichen und Zeilenumbrüche enthalten.

#### Scenario: CSV mit Semikolon wird importiert

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich ins PI "PI 27.1" diese CSV importiere:
  ```csv
  Titel;WSJF-Rang;Owner;Schätzung
  Portal;1;Anna;21
  Suche;2;Beat;13
  ```
- **THEN** wurden 2 Features importiert
- **AND** zeigt das Backlog von "PI 27.1" die Features "Portal", "Suche" in dieser Reihenfolge

#### Scenario: CSV mit Komma und Anführungszeichen wird importiert

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich ins PI "PI 27.1" diese CSV importiere:
  ```csv
  Titel,Beschreibung
  "Export, CSV","Für den Issue-Tracker"
  ```
- **THEN** wurde 1 Feature importiert
- **AND** erscheint "Export, CSV" im Backlog von "PI 27.1"

### Requirement: Spalten der CSV

Das System SHALL die Spalten `Titel`, `Beschreibung`, `WSJF-Rang`, `Owner` und `Schätzung` in beliebiger Reihenfolge lesen. Nur `Titel` muss vorkommen; unbekannte Spalten ignoriert es, leere Zeilen überspringt es.

#### Scenario: CSV ohne Spalte Titel wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich ins PI "PI 27.1" diese CSV importiere:
  ```csv
  Name;Owner
  Portal;Anna
  ```
- **THEN** wird der Import mit der Meldung "Die Kopfzeile braucht die Spalte «Titel»." abgelehnt

### Requirement: Alles oder nichts

Das System SHALL nichts importieren, wenn eine Zeile die Regeln für Features verletzt, und in der Meldung die Zeile und den Grund nennen.

#### Scenario: Ungültige Zeile verhindert den ganzen Import

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich ins PI "PI 27.1" diese CSV importiere:
  ```csv
  Titel;WSJF-Rang
  Portal;1
  Suche;null
  ```
- **THEN** wird der Import mit der Meldung "Zeile 3: Der WSJF-Rang muss eine ganze Zahl ab 1 sein." abgelehnt
- **AND** ist das Backlog von "PI 27.1" leer

### Requirement: Grenzen des Imports

Das System SHALL Dateien über 1 MB oder mit mehr als 1000 Datenzeilen ablehnen und dann nichts importieren.

#### Scenario: CSV mit mehr als 1000 Datenzeilen wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich ins PI "PI 27.1" eine CSV mit 1001 Datenzeilen importiere
- **THEN** wird der Import mit der Meldung "Die Datei darf höchstens 1000 Datenzeilen haben." abgelehnt
- **AND** ist das Backlog von "PI 27.1" leer

#### Scenario: CSV über 1 MB wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich ins PI "PI 27.1" eine CSV mit 1000001 Bytes importiere
- **THEN** wird der Import mit der Meldung "Die Datei darf höchstens 1 MB gross sein." abgelehnt
- **AND** ist das Backlog von "PI 27.1" leer

### Requirement: Import in ein unbekanntes PI

Das System SHALL den Import in ein unbekanntes PI mit 404 und einer Meldung ablehnen.

#### Scenario: Import in ein unbekanntes PI wird abgelehnt

- **WHEN** ich in ein unbekanntes PI diese CSV importiere:
  ```csv
  Titel
  Portal
  ```
- **THEN** wird der Import mit dem Status 404 und der Meldung "Das PI gibt es nicht." abgelehnt

### Requirement: Import in der Oberfläche

Die Oberfläche SHALL beim Import die Spalten nennen, eine Beispieldatei zum Herunterladen bieten und danach die Anzahl der importierten Features melden.

#### Scenario: Oberfläche meldet die Anzahl der importierten Features

- **GIVEN** das Backlog eines PI
- **WHEN** ich eine CSV-Datei mit 2 Features zum Import wähle
- **THEN** meldet die Oberfläche "2 Features importiert."
- **AND** zeigt das Backlog die importierten Features

#### Scenario: Oberfläche nennt das CSV-Format und bietet eine Beispieldatei

- **GIVEN** das Backlog eines PI
- **WHEN** ich den Import ansehe
- **THEN** nennt die Oberfläche die Spalten "Titel", "Beschreibung", "WSJF-Rang", "Owner" und "Schätzung"
- **AND** eine Beispieldatei mit dieser Kopfzeile lässt sich herunterladen
