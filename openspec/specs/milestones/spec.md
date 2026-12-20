# milestones

## Purpose

Termine wie Releases, Messen oder Audits am PI erfassen und auf dem Program Board über den Iterationen zeigen.

## Requirements

### Requirement: Milestone erfassen

Das System SHALL am PI einen Milestone mit Name (Pflicht, getrimmt, höchstens 100 Zeichen) und einem Datum im Zeitraum des PI erfassen und andere Angaben mit einer verständlichen Meldung ablehnen.

#### Scenario: Milestone ausserhalb des PI wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **WHEN** ich im PI "PI 27.1" den Milestone "Release 4.0" am "2027-04-01" erfasse
- **THEN** wird das Erfassen mit der Meldung "Das Datum muss im Zeitraum des PI liegen." abgelehnt

#### Scenario: Milestone ohne Namen wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **WHEN** ich im PI "PI 27.1" den Milestone " " am "2027-02-10" erfasse
- **THEN** wird das Erfassen mit der Meldung "Der Name darf nicht leer sein." abgelehnt

### Requirement: Milestone auf dem Board anzeigen

Das Board SHALL jeden Milestone als Marker mit Name und Datum (TT.MM.) über der Iteration zeigen, in die sein Datum fällt.

#### Scenario: Milestone wird erfasst und über der passenden Iteration angezeigt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **WHEN** ich im PI "PI 27.1" den Milestone "Release 4.0" am "2027-02-10" erfasse
- **THEN** liegt der Milestone "Release 4.0" auf dem Board über "Iteration 3"

### Requirement: Milestone ändern und löschen

Das System SHALL einen Milestone auf der Detailseite des PI ändern und nach einer Bestätigung löschen; ein unbekannter Milestone ergibt 404.

#### Scenario: Milestone wird verschoben

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** im PI "PI 27.1" der Milestone "Release 4.0" am "2027-02-10"
- **WHEN** ich beim Milestone "Release 4.0" das Datum auf "2027-01-05" setze
- **THEN** liegt der Milestone "Release 4.0" auf dem Board über "Iteration 1"

#### Scenario: Milestone wird gelöscht

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** im PI "PI 27.1" der Milestone "Release 4.0" am "2027-02-10"
- **WHEN** ich den Milestone "Release 4.0" lösche
- **THEN** hat das Board von "PI 27.1" keine Milestones

#### Scenario: Unbekannter Milestone wird nicht gefunden

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **WHEN** ich im PI "PI 27.1" einen unbekannten Milestone lösche
- **THEN** antwortet der Server mit 404 und der Meldung "Den Milestone gibt es nicht."
