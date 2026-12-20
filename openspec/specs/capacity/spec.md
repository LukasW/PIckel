# capacity

## Purpose

Verfügbare Kapazität jedes Teams pro Iteration eines PI in Story Points erfassen, damit die Planung dagegen geprüft werden kann (ADR 0006).

## Requirements

### Requirement: Kapazität erfassen

Das System SHALL auf der Detailseite eines PI für jedes Team und jede Iteration ausser der IP-Iteration eine Kapazität in Story Points erfassen. Ohne Eintrag gilt 0.

#### Scenario: Kapazität wird erfasst

- **GIVEN** eine leere Liste der PIs
- **AND** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Rakete"
- **WHEN** ich für "Rakete" in "Iteration 1" von "PI 27.1" die Kapazität 40 erfasse
- **THEN** hat "Rakete" in "Iteration 1" von "PI 27.1" die Kapazität 40

#### Scenario: Ohne Eintrag ist die Kapazität 0

- **GIVEN** eine leere Liste der PIs
- **AND** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Rakete"
- **THEN** hat "Rakete" in "Iteration 2" von "PI 27.1" die Kapazität 0

### Requirement: Kapazität prüfen

Das System SHALL nur ganze Zahlen ab 0 annehmen und eine Kapazität für die IP-Iteration ablehnen, jeweils mit einer verständlichen Meldung.

#### Scenario: Negative Kapazität wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **AND** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Rakete"
- **WHEN** ich für "Rakete" in "Iteration 1" von "PI 27.1" die Kapazität -5 erfasse
- **THEN** wird das Erfassen mit der Meldung "Die Kapazität muss eine ganze Zahl ab 0 sein." abgelehnt

#### Scenario: Kapazität mit Nachkommastellen wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **AND** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Rakete"
- **WHEN** ich für "Rakete" in "Iteration 1" von "PI 27.1" die Kapazität 1.5 erfasse
- **THEN** wird das Erfassen mit der Meldung "Die Anfrage enthält einen ungültigen Wert." abgelehnt

#### Scenario: Kapazität für die IP-Iteration wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **AND** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das Team "Rakete"
- **WHEN** ich für "Rakete" in "IP" von "PI 27.1" die Kapazität 10 erfasse
- **THEN** wird das Erfassen mit der Meldung "In der IP-Iteration wird keine Kapazität geplant." abgelehnt

### Requirement: Kapazität gilt pro PI

Das System SHALL die Kapazität eines Teams pro PI getrennt führen; ein Eintrag in einem PI ändert kein anderes PI.

#### Scenario: Kapazität ist pro PI getrennt

- **GIVEN** eine leere Liste der PIs
- **AND** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** das PI "PI 27.2" vom "2027-04-05" bis "2027-06-25" mit Iterationen zu 2 Wochen
- **AND** das Team "Rakete"
- **WHEN** ich für "Rakete" in "Iteration 1" von "PI 27.1" die Kapazität 40 erfasse
- **THEN** hat "Rakete" in "Iteration 1" von "PI 27.2" die Kapazität 0

### Requirement: Unbekanntes Team oder PI

Das System SHALL eine Kapazität für ein unbekanntes Team oder PI mit 404 und einer Meldung ablehnen.

#### Scenario: Kapazität für ein unbekanntes Team wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **AND** eine leere Teamliste
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **WHEN** ich für ein unbekanntes Team in "Iteration 1" von "PI 27.1" die Kapazität 40 erfasse
- **THEN** wird die Änderung mit dem Status 404 und der Meldung "Das Team gibt es nicht." abgelehnt

#### Scenario: Kapazität in einem unbekannten PI wird abgelehnt

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **WHEN** ich für "Rakete" in der ersten Iteration eines unbekannten PI die Kapazität 40 erfasse
- **THEN** wird die Änderung mit dem Status 404 und der Meldung "Das PI gibt es nicht." abgelehnt

### Requirement: Hinweis ohne Teams

Die Detailseite SHALL ohne Teams statt der Tabelle einen Hinweis mit Link zur Teamseite zeigen.

#### Scenario: Ohne Teams zeigt die Tabelle einen Hinweis

- **GIVEN** ein PI ohne Teams
- **WHEN** ich die Detailseite öffne
- **THEN** sehe ich einen Hinweis mit Link zur Teamseite
