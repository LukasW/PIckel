# teams

## Purpose

Teams des ART erfassen, umbenennen und entfernen. Teams gehören zum impliziten ART und stehen in jedem PI zur Verfügung (ADR 0005).

## Requirements

### Requirement: Team erfassen

Das System SHALL ein Team mit einem Namen erfassen. Der Name ist Pflicht, wird getrimmt, hat höchstens 50 Zeichen und ist ohne Rücksicht auf Gross- und Kleinschreibung eindeutig; sonst antwortet das System mit 400 und einer Meldung.

#### Scenario: Team wird erfasst und erscheint in der Liste

- **GIVEN** eine leere Teamliste
- **WHEN** ich das Team "Rakete" erfasse
- **THEN** erscheint "Rakete" in der Teamliste

#### Scenario: Leerer Teamname wird abgelehnt

- **WHEN** ich das Team " " erfasse
- **THEN** wird das Erfassen mit der Meldung "Der Teamname darf nicht leer sein." abgelehnt

#### Scenario: Zu langer Teamname wird abgelehnt

- **WHEN** ich ein Team mit 51 Zeichen im Namen erfasse
- **THEN** wird das Erfassen mit der Meldung "Der Teamname darf höchstens 50 Zeichen lang sein." abgelehnt

#### Scenario: Doppelter Teamname wird abgelehnt

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **WHEN** ich das Team "rakete" erfasse
- **THEN** wird das Erfassen mit der Meldung "Ein Team mit diesem Namen gibt es schon." abgelehnt

### Requirement: Teams auflisten

Das System SHALL die Teams alphabetisch nach Name auflisten und ohne Teams einen Leerzustand mit dem Hinweis zeigen, das erste Team zu erfassen.

#### Scenario: Teamliste ist alphabetisch sortiert

- **GIVEN** eine leere Teamliste
- **AND** das Team "Zebra"
- **AND** das Team "Adler"
- **THEN** zeigt die Teamliste zuerst "Adler" und dann "Zebra"

#### Scenario: Leerzustand ohne Teams

- **GIVEN** eine leere Teamliste
- **WHEN** ich die Teamseite öffne
- **THEN** sehe ich den Hinweis "Noch keine Teams. Erfasse das erste Team."

### Requirement: Team umbenennen

Das System SHALL ein Team mit denselben Regeln wie beim Erfassen umbenennen und mit 200 und dem Team antworten; ein unbekanntes Team oder eine ungültige ID beantwortet es mit 404.

#### Scenario: Team wird umbenannt

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **WHEN** ich das Team "Rakete" in "Komet" umbenenne
- **THEN** erscheint "Komet" in der Teamliste
- **AND** erscheint "Rakete" nicht mehr in der Teamliste

#### Scenario: Umbenennen lässt die anderen Teams unverändert

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **AND** das Team "Zebra"
- **WHEN** ich das Team "Rakete" in "Komet" umbenenne
- **THEN** zeigt die Teamliste zuerst "Komet" und dann "Zebra"

#### Scenario: Umbenennen antwortet mit dem umbenannten Team

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **WHEN** ich das Team "Rakete" in " Komet " umbenenne
- **THEN** antwortet das Umbenennen mit dem Team "Komet"

#### Scenario: Umbenennen auf den Namen eines anderen Teams wird abgelehnt

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **AND** das Team "Komet"
- **WHEN** ich das Team "Rakete" in "KOMET" umbenenne
- **THEN** wird die Änderung mit dem Status 400 und der Meldung "Ein Team mit diesem Namen gibt es schon." abgelehnt

#### Scenario: Unbekanntes Team lässt sich nicht umbenennen

- **WHEN** ich das Team mit der ID `<id>` in "Komet" umbenenne
- **THEN** wird die Änderung mit dem Status 404 und der Meldung "Das Team gibt es nicht." abgelehnt
- **AND** das gilt für jeden Wert von `<id>`: `6f1c2b7e-0d4a-4c1e-9b7a-2f3e4d5c6b7a`, `keine-uuid`

### Requirement: Team entfernen

Das System SHALL ein Team entfernen, sodass es in keinem PI mehr erscheint, und mit 204 ohne Inhalt antworten; ein unbekanntes Team oder eine ungültige ID beantwortet es mit 404.

#### Scenario: Team wird entfernt

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **WHEN** ich das Team "Rakete" entferne
- **THEN** ist die Teamliste leer

#### Scenario: Entfernen lässt die anderen Teams stehen

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **AND** das Team "Zebra"
- **WHEN** ich das Team "Rakete" entferne
- **THEN** erscheint "Zebra" in der Teamliste
- **AND** erscheint "Rakete" nicht mehr in der Teamliste

#### Scenario: Entfernen antwortet ohne Inhalt

- **GIVEN** eine leere Teamliste
- **AND** das Team "Rakete"
- **WHEN** ich das Team "Rakete" entferne
- **THEN** antwortet das Entfernen ohne Inhalt

#### Scenario: Unbekanntes Team lässt sich nicht entfernen

- **WHEN** ich das Team mit der ID `<id>` entferne
- **THEN** wird die Änderung mit dem Status 404 und der Meldung "Das Team gibt es nicht." abgelehnt
- **AND** das gilt für jeden Wert von `<id>`: `6f1c2b7e-0d4a-4c1e-9b7a-2f3e4d5c6b7a`, `keine-uuid`

### Requirement: Entfernen bestätigen

Die Oberfläche SHALL ein Team erst nach einer Bestätigung entfernen und darin darauf hinweisen, dass seine eingeplanten Features in allen PIs zurück ins Backlog gehen.

#### Scenario: Entfernen verlangt eine Bestätigung

- **GIVEN** das Team "Rakete"
- **WHEN** ich das Team "Rakete" entfernen will
- **THEN** bleibt "Rakete" in der Teamliste, bis ich das Entfernen bestätige

#### Scenario: Bestätigung beim Entfernen eines Teams weist auf zurückgehende Features hin

- **GIVEN** eine leere Teamliste
- **AND** das Team "Adler"
- **WHEN** ich das Team "Adler" entfernen will
- **THEN** weist die Bestätigung darauf hin, dass seine eingeplanten Features in allen PIs zurück ins Backlog gehen
