# dependencies

## Purpose

Abhängigkeiten zwischen Features eines PI erfassen, als Linie auf dem Board zeigen und Konflikte melden. Feature A braucht Feature B: B ist die Lieferung, A der Bedarf. Der Zeitpunkt ergibt sich aus der Einplanung beider Features.

## Requirements

### Requirement: Abhängigkeit erfassen und entfernen

Das System SHALL festhalten, dass ein Feature ein anderes Feature desselben PI braucht, die Abhängigkeit beim Feature in beide Richtungen zeigen («braucht» und «wird gebraucht von») und sie wieder entfernen.

#### Scenario: Abhängigkeit wird erfasst

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **WHEN** ich festhalte, dass "Portal" das Feature "Login" braucht
- **THEN** braucht "Portal" das Feature "Login"
- **AND** wird "Login" von "Portal" gebraucht

#### Scenario: Abhängigkeit wird entfernt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **AND** "Portal" braucht "Login"
- **WHEN** ich die Abhängigkeit von "Portal" zu "Login" entferne
- **THEN** braucht "Portal" kein Feature

### Requirement: Ungültige Abhängigkeiten ablehnen

Das System SHALL eine Abhängigkeit von sich selbst, eine doppelte, eine direkt umgekehrte und eine über PIs hinweg mit einer verständlichen Meldung ablehnen. Längere Zyklen erkennt es nicht.

#### Scenario: Feature, das sich selbst braucht, wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **WHEN** ich festhalte, dass "Portal" das Feature "Portal" braucht
- **THEN** wird das Erfassen mit der Meldung "Ein Feature kann nicht von sich selbst abhängen." abgelehnt

#### Scenario: Doppelte Abhängigkeit wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **AND** "Portal" braucht "Login"
- **WHEN** ich festhalte, dass "Portal" das Feature "Login" braucht
- **THEN** wird das Erfassen mit der Meldung "Diese Abhängigkeit gibt es schon." abgelehnt

#### Scenario: Umgekehrte Abhängigkeit wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **AND** "Portal" braucht "Login"
- **WHEN** ich festhalte, dass "Login" das Feature "Portal" braucht
- **THEN** wird das Erfassen mit der Meldung "Die beiden Features hängen schon umgekehrt voneinander ab." abgelehnt

#### Scenario: Abhängigkeit zu einem Feature aus einem anderen PI wird abgelehnt

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** das PI "PI 27.2" vom "2027-04-05" bis "2027-06-25"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.2" das Feature "Login" ohne WSJF-Rang
- **WHEN** ich festhalte, dass "Portal" das Feature "Login" braucht
- **THEN** wird das Erfassen mit der Meldung "Beide Features müssen zum selben PI gehören." abgelehnt

### Requirement: Gelöschtes Feature nimmt Abhängigkeiten mit

Das System SHALL beim Löschen eines Features alle seine Abhängigkeiten in beiden Richtungen entfernen.

#### Scenario: Gelöschtes Feature nimmt seine Abhängigkeiten mit

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **AND** "Portal" braucht "Login"
- **WHEN** ich das Feature "Login" lösche
- **THEN** braucht "Portal" kein Feature

#### Scenario: Gelöschtes brauchendes Feature nimmt seine Abhängigkeiten mit

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26"
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **AND** "Portal" braucht "Login"
- **WHEN** ich das Feature "Portal" lösche
- **THEN** wird "Login" von keinem Feature gebraucht

### Requirement: Auswahl und Meldungen im Backlog

Die Auswahl SHALL nur Features anbieten, mit denen das Feature in keiner Richtung verbunden ist; ohne Wahl zeigt sie «Feature wählen …», und «Abhängigkeit hinzufügen» ist nicht aktiv. Lehnt der Server ab oder scheitert das Entfernen, steht die Meldung als Alarm in der Zeile des betroffenen Features und verschwindet mit der nächsten Aktion an Abhängigkeiten.

#### Scenario: Auswahl bietet nur noch nicht verbundene Features an

- **GIVEN** das Feature "Shop", das "Login" braucht, und das Feature "Suche"
- **WHEN** ich bei "Shop" die Auswahl "Braucht Feature" öffne
- **THEN** steht dort "Suche", aber weder "Login" noch "Shop"
- **AND** ohne Wahl zeigt sie "Feature wählen …" und "Abhängigkeit hinzufügen" ist nicht aktiv

#### Scenario: Abgelehnte Abhängigkeit meldet sich beim Feature

- **GIVEN** das Backlog mit den Features "Shop" und "Suche"
- **WHEN** der Server die Abhängigkeit von "Shop" zu "Suche" ablehnt
- **THEN** steht seine Meldung in der Zeile von "Shop" und nicht über der Liste
- **AND** sie verschwindet, sobald ich die nächste Abhängigkeit erfasse oder entferne

### Requirement: Abhängigkeiten als Linie zeigen

Das Board SHALL eine Linie mit Pfeil von der liefernden zur brauchenden Karte zeigen, wenn beide Features eingeplant sind. Liegt eines im Backlog, gibt es keine Linie, und beide Karten zeigen die Anzahl ihrer Abhängigkeiten ohne Linie. Die Linien folgen dem Einplanen ohne Neuladen.

#### Scenario: Board liefert die Abhängigkeiten

- **GIVEN** das PI "PI 27.1" vom "2027-01-04" bis "2027-03-26" mit Iterationen zu 2 Wochen
- **AND** im PI "PI 27.1" das Feature "Portal" mit WSJF-Rang 1
- **AND** im PI "PI 27.1" das Feature "Login" ohne WSJF-Rang
- **AND** "Portal" braucht "Login"
- **WHEN** ich das Board von "PI 27.1" abrufe
- **THEN** liefert das Board die Abhängigkeit "Portal" braucht "Login"

#### Scenario: Linie zwischen zwei eingeplanten Features

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 3" und "Login" bei "Zebra" in "Iteration 2"
- **AND** "Portal" braucht "Login"
- **WHEN** das Board die Linien berechnet
- **THEN** führt eine Linie von "Login" zu "Portal"

#### Scenario: Keine Linie, wenn ein Feature im Backlog liegt

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 3" und "Login" im Backlog
- **AND** "Portal" braucht "Login"
- **WHEN** das Board die Linien berechnet
- **THEN** gibt es keine Linie
- **AND** zeigt die Karte "Portal" 1 Abhängigkeit
- **AND** zeigt die Karte "Login" 1 Abhängigkeit

#### Scenario: Linie folgt dem Einplanen ohne Neuladen

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 3" und "Login" im Backlog
- **AND** "Portal" braucht "Login"
- **WHEN** ich "Login" bei "Zebra" in "Iteration 2" einplane
- **THEN** führt eine Linie von "Login" zu "Portal"
- **AND** zeigt keine Karte eine Anzahl Abhängigkeiten

### Requirement: Linien einer Karte hervorheben

Fokus oder Hover auf einer Karte SHALL deren Linien hervorheben und die übrigen abblenden.

#### Scenario: Hover hebt die Linien einer Karte hervor

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 3", "Login" bei "Zebra" in "Iteration 2" und "Suche" bei "Zebra" in "Iteration 1"
- **AND** "Portal" braucht "Login"
- **AND** "Suche" braucht "Login"
- **WHEN** ich mit der Maus auf "Suche" zeige
- **THEN** ist die Linie von "Login" zu "Suche" hervorgehoben
- **AND** ist die Linie von "Login" zu "Portal" abgeblendet

### Requirement: Konflikte melden

Das Board SHALL eine Abhängigkeit als Konflikt melden, wenn die Lieferung in einer späteren Iteration eingeplant ist als der Bedarf; dieselbe Iteration ist kein Konflikt. Die Linie eines Konflikts ist rot und gestrichelt, und eine Liste «Konflikte» nennt ihn im Klartext, ohne Befunde «Keine Konflikte».

#### Scenario: Lieferung nach dem Bedarf ist ein Konflikt

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 2" und "Login" bei "Zebra" in "Iteration 4"
- **AND** "Portal" braucht "Login"
- **WHEN** ich das Board ansehe
- **THEN** nennt die Liste «Konflikte» "Login wird in Iteration 4 geliefert, Portal braucht es in Iteration 2."
- **AND** ist die Linie von "Login" zu "Portal" als Konflikt markiert

#### Scenario: Lieferung in derselben Iteration ist kein Konflikt

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 2" und "Login" bei "Zebra" in "Iteration 2"
- **AND** "Portal" braucht "Login"
- **WHEN** ich das Board ansehe
- **THEN** zeigt die Liste «Konflikte» "Keine Konflikte"
- **AND** ist die Linie von "Login" zu "Portal" nicht als Konflikt markiert

### Requirement: Nicht eingeplante Lieferung melden

Das Board SHALL, wenn der Bedarf eingeplant ist und die Lieferung nicht, an der Karte des Bedarfs «Lieferung nicht eingeplant» zeigen und dies in der Liste «Konflikte» nennen. Ist der Bedarf nicht eingeplant, gibt es weder Konflikt noch Hinweis.

#### Scenario: Nicht eingeplante Lieferung wird gemeldet

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 2" und "Login" im Backlog
- **AND** "Portal" braucht "Login"
- **WHEN** ich das Board ansehe
- **THEN** nennt die Liste «Konflikte» "Login ist nicht eingeplant, Portal braucht es in Iteration 2."
- **AND** trägt die Karte "Portal" den Hinweis "Lieferung nicht eingeplant"

### Requirement: Konflikte folgen dem Einplanen

Konflikte und Hinweise SHALL nach dem Einplanen, Verschieben oder Zurücknehmen ohne Neuladen stimmen; scheitert das Speichern, gilt wieder der alte Stand.

#### Scenario: Verschieben löst den Konflikt

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 2" und "Login" bei "Zebra" in "Iteration 4"
- **AND** "Portal" braucht "Login"
- **WHEN** ich "Login" bei "Zebra" in "Iteration 1" einplane
- **THEN** zeigt die Liste «Konflikte» "Keine Konflikte"

#### Scenario: Gescheitertes Speichern stellt den Konflikt wieder her

- **GIVEN** ein Board mit "Portal" bei "Adler" in "Iteration 2" und "Login" bei "Zebra" in "Iteration 4"
- **AND** "Portal" braucht "Login"
- **AND** das Speichern scheitert
- **WHEN** ich "Login" bei "Zebra" in "Iteration 1" einplane
- **THEN** nennt die Liste «Konflikte» "Login wird in Iteration 4 geliefert, Portal braucht es in Iteration 2."
