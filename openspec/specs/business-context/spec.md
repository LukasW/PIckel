# business-context

## Purpose

Business-Kontext, PI Objectives des ART und Links am PI hinterlegen, damit alle Teams im Planning dieselbe Ausgangslage sehen.

## Requirements

### Requirement: Business-Kontext und PI Objectives pflegen

Das System SHALL am PI einen Business-Kontext und die PI Objectives des ART als unformatierten Text speichern, je höchstens 10 000 Zeichen. Leerer Text ist erlaubt, Zeilenumbrüche bleiben erhalten, und ein Speichern ersetzt beide Texte.

#### Scenario: Business-Kontext wird erfasst

- **GIVEN** eine leere Liste der PIs
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich für "PI 27.1" den Business-Kontext "Fokus auf Self-Service" erfasse
- **THEN** zeigt "PI 27.1" den Business-Kontext "Fokus auf Self-Service"

#### Scenario: Business-Kontext wird geändert

- **GIVEN** eine leere Liste der PIs
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** für "PI 27.1" ist der Business-Kontext "Fokus auf Self-Service" erfasst
- **WHEN** ich für "PI 27.1" den Business-Kontext "Fokus auf Onboarding" erfasse
- **THEN** zeigt "PI 27.1" den Business-Kontext "Fokus auf Onboarding"

#### Scenario: Zu langer Business-Kontext wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich für "PI 27.1" einen Business-Kontext mit 10 001 Zeichen erfasse
- **THEN** wird das Erfassen mit der Meldung "Der Text darf höchstens 10 000 Zeichen lang sein." abgelehnt

### Requirement: Links pflegen

Das System SHALL am PI Links in der Reihenfolge des Hinzufügens führen und wieder entfernen. Ein Link hat einen Titel (Pflicht, getrimmt, höchstens 100 Zeichen) und eine URL (Pflicht), die mit `http://` oder `https://` beginnt, ohne Rücksicht auf Gross- und Kleinschreibung.

#### Scenario: Link wird hinzugefügt

- **GIVEN** eine leere Liste der PIs
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich für "PI 27.1" den Link "Vision" mit der URL "https://wiki.example.ch/vision" hinzufüge
- **THEN** zeigt "PI 27.1" den Link "Vision"

#### Scenario: Link wird entfernt

- **GIVEN** eine leere Liste der PIs
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** für "PI 27.1" sind die Links "Vision" und "Roadmap" erfasst
- **WHEN** ich für "PI 27.1" den Link "Vision" entferne
- **THEN** zeigt "PI 27.1" nur noch den Link "Roadmap"

#### Scenario: Link ohne http oder https wird abgelehnt

- **GIVEN** eine leere Liste der PIs
- **AND** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **WHEN** ich für "PI 27.1" den Link "Vision" mit der URL "javascript:alert(1)" hinzufüge
- **THEN** wird das Hinzufügen mit der Meldung "Die URL muss mit http:// oder https:// beginnen." abgelehnt

### Requirement: Anzeigen und Bearbeiten auf der Detailseite

Die Detailseite SHALL die Texte mit Zeilenumbrüchen zeigen und Links in einem neuen Tab öffnen. Das Formular für die Texte öffnet sich über «Bearbeiten» (ohne Inhalt «Erfassen»), das für Links über «Link hinzufügen»; Speichern oder Abbrechen schliesst es, und Abbrechen verwirft die Eingabe.

#### Scenario: Business-Kontext wird über Bearbeiten geändert

- **GIVEN** ein PI mit dem Business-Kontext "Digitalisierung"
- **WHEN** ich die Detailseite öffne
- **THEN** steht "Digitalisierung" einmal auf der Seite und kein Eingabefeld dafür
- **WHEN** ich "Bearbeiten" wähle, den Text ändere und speichere
- **THEN** zeigt die Seite den neuen Text und das Formular ist wieder zu

### Requirement: Leerzustand ohne Inhalt

Die Detailseite SHALL ohne Inhalt darauf hinweisen, dass noch kein Business-Kontext erfasst ist.

#### Scenario: Detailseite ohne Business-Kontext

- **WHEN** ich die Detailseite eines PI ohne Business-Kontext, PI Objectives und Links öffne
- **THEN** sehe ich den Hinweis, dass noch kein Business-Kontext erfasst ist
