# program-increments

## Purpose

Program Increments (PIs) mit Name, Zeitraum und Iterationen anlegen, auflisten und ansehen. Sie sind der Rahmen, in dem Teams, Features und das Program Board geplant werden.

## Requirements

### Requirement: PI anlegen

Das System SHALL ein PI mit Name, Start- und Enddatum anlegen und ihm eine ID geben. `POST /api/v1/program-increments` antwortet mit 201, dem neuen PI und dessen Adresse im Header `Location`.

#### Scenario: PI wird angelegt und erscheint in der Liste

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" anlege
- **THEN** wird das PI mit einer ID angelegt
- **AND** verweist die Antwort im Header `Location` auf das neue PI
- **AND** erscheint "PI 27.1" in der Liste der PIs

### Requirement: Angaben des PI prüfen

Das System SHALL ein PI nur mit gültigen Angaben anlegen: Der Name ist Pflicht, wird getrimmt und hat höchstens 100 Zeichen; Start- und Enddatum sind Pflicht, und das Enddatum liegt nach dem Startdatum. Sonst antwortet es mit 400 und einer verständlichen Meldung in `{ "message": … }`.

#### Scenario: Enddatum vor Startdatum wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI "PI 27.2" vom "2027-03-26" bis "2027-01-04" anlege
- **THEN** wird das Anlegen mit der Meldung "Das Enddatum muss nach dem Startdatum liegen." abgelehnt

#### Scenario: Enddatum gleich Startdatum wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-01-04" anlege
- **THEN** wird das Anlegen mit der Meldung "Das Enddatum muss nach dem Startdatum liegen." abgelehnt

#### Scenario: Leerer Name wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI " " vom "2027-01-04" bis "2027-03-26" anlege
- **THEN** wird das Anlegen mit der Meldung "Der Name darf nicht leer sein." abgelehnt

#### Scenario: Fehlendes Datum wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI "PI 27.1" ohne Enddatum anlege
- **THEN** wird das Anlegen mit der Meldung "Start- und Enddatum sind Pflicht." abgelehnt

### Requirement: Unlesbare Anfragen ablehnen

Das System SHALL eine Anfrage ohne Inhalt, ohne gültiges JSON oder mit einem unpassenden Wert mit 400 und einer verständlichen Meldung in `{ "message": … }` ablehnen.

#### Scenario: Ungültiges Datum wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-13-45" anlege
- **THEN** wird das Anlegen mit der Meldung "Die Anfrage enthält einen ungültigen Wert." abgelehnt

#### Scenario: Anfrage ohne gültiges JSON wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich ein PI mit dem Inhalt "{ kein JSON" anlege
- **THEN** wird das Anlegen mit der Meldung "Die Anfrage ist kein gültiges JSON." abgelehnt

#### Scenario: Anfrage ohne Inhalt wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich ein PI ohne Inhalt anlege
- **THEN** wird das Anlegen mit der Meldung "Die Anfrage ist unvollständig." abgelehnt

### Requirement: PIs auflisten

Das System SHALL alle PIs aufsteigend nach Startdatum auflisten, Daten im Format TT.MM.JJJJ zeigen und ohne PIs einen Leerzustand anzeigen.

#### Scenario: Liste ist aufsteigend nach Startdatum sortiert

- **GIVEN** eine leere Liste der PIs
- **AND** das PI "PI 27.2" vom "2027-04-05" bis "2027-06-25"
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **THEN** zeigt die Liste der PIs zuerst "PI 27.1" und dann "PI 27.2"

#### Scenario: Daten erscheinen im Schweizer Format

- **GIVEN** eine leere Liste der PIs
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich die Seite der PIs öffne
- **THEN** sehe ich "04.01.2027 – 26.03.2027"

#### Scenario: Ohne PIs zeigt die Seite einen Leerzustand

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich die Seite der PIs öffne
- **THEN** sehe ich "Noch keine PIs"

### Requirement: Formular meldet Fehler am Feld

Das Formular SHALL fehlende oder zu lange Angaben am betroffenen Feld anzeigen und dann nichts anlegen.

#### Scenario: Formular zeigt fehlende Angaben am Feld an

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das Formular ohne Angaben absende
- **THEN** sehe ich am Namen "Der Name ist Pflicht."
- **AND** es wird kein PI angelegt

### Requirement: Navigation in der Kopfzeile

Die Kopfzeile SHALL auf jeder Seite die PI-Übersicht («Program Increments») und die Teams verlinken.

#### Scenario: Kopfzeile führt zur PI-Übersicht

- **GIVEN** eine leere Liste der PIs
- **AND** eine beliebige Seite von PIckel
- **WHEN** ich in der Kopfzeile "Program Increments" wähle
- **THEN** sehe ich die Liste der PIs

### Requirement: Iterationen aus der Iterationslänge ableiten

Das System SHALL den Zeitraum eines PI ab dem Startdatum lückenlos in Iterationen der gewählten Länge teilen: Jede endet am Tag vor dem Beginn der nächsten, die letzte am Enddatum des PI und ist bei einem Rest kürzer. Die letzte ist die IP-Iteration und heisst «IP», die übrigen heissen «Iteration 1», «Iteration 2» usw.

#### Scenario: Iterationen werden aus der Iterationslänge erzeugt

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen anlege
- **THEN** hat das PI 6 Iterationen
- **AND** beginnt "Iteration 1" am "2027-01-04" und endet am "2027-01-17"
- **AND** beginnt "IP" am "2027-03-15" und endet am "2027-03-26"

#### Scenario: Iterationen folgen der gewählten Länge

- **GIVEN** eine leere Liste der PIs
- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 3 Wochen anlege
- **THEN** hat das PI 4 Iterationen
- **AND** beginnt "IP" am "2027-03-08" und endet am "2027-03-26"

#### Scenario: Letzte Iteration ist bei einem Rest kürzer

- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-02-07" mit Iterationen zu 2 Wochen anlege
- **THEN** hat das PI 3 Iterationen
- **AND** beginnt "IP" am "2027-02-01" und endet am "2027-02-07"

### Requirement: Iterationslänge wählen

Das System SHALL beim Anlegen eine Iterationslänge von 1 bis 4 Wochen annehmen, ohne Angabe 2 Wochen verwenden und einen Zeitraum ablehnen, der weniger als zwei Iterationen ergibt.

#### Scenario: Ohne Iterationslänge gelten 2 Wochen

- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" ohne Iterationslänge anlege
- **THEN** hat das PI 6 Iterationen

#### Scenario: Iterationslänge ausserhalb von 1 bis 4 Wochen wird abgelehnt

- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 5 Wochen anlege
- **THEN** wird das Anlegen mit der Meldung "Die Iterationslänge muss zwischen 1 und 4 Wochen liegen." abgelehnt

#### Scenario: Zeitraum für weniger als zwei Iterationen wird abgelehnt

- **WHEN** ich das PI "PI 27.1" vom "2027-01-04" bis "2027-01-10" mit Iterationen zu 2 Wochen anlege
- **THEN** wird das Anlegen mit der Meldung "Der Zeitraum reicht nicht für mindestens zwei Iterationen." abgelehnt

### Requirement: PI ansehen

Die Detailseite eines PI SHALL seine Iterationen mit Name, Start- und Enddatum (TT.MM.JJJJ) zeigen und die IP-Iteration sichtbar markieren. Ein unbekanntes PI und eine ungültige ID beantwortet das System mit 404 und einer Meldung.

#### Scenario: Detailseite zeigt die Iterationen mit markierter IP-Iteration

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **WHEN** ich die Detailseite von "PI 27.1" öffne
- **THEN** sehe ich 6 Iterationen mit Start- und Enddatum im Format TT.MM.JJJJ
- **AND** ist "IP" als IP-Iteration markiert

#### Scenario: Unbekanntes PI wird nicht gefunden

- **WHEN** ich ein PI mit einer unbekannten ID abfrage
- **THEN** wird die Abfrage mit dem Status 404 und der Meldung "Das PI gibt es nicht." abgelehnt

#### Scenario: PI mit ungültiger ID wird nicht gefunden

- **WHEN** ich das PI mit der ID "keine-uuid" abfrage
- **THEN** wird die Abfrage mit dem Status 404 und der Meldung "Das PI gibt es nicht." abgelehnt
