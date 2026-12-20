# Anweisungen für Coding-Agenten in der Sandbox

Ergänzt `CLAUDE.md`. Die Regeln dort gelten weiterhin.

## Ablauf

- Lege immer zuerst einen Branch `feat/<id>` an. Arbeite nie direkt auf `main`
- Lies vor der Umsetzung den Change unter `openspec/changes/<name>/` (`proposal.md`, `specs/`, `design.md`, `tasks.md`)
  und hake erledigte Aufgaben in `tasks.md` ab. Was das System heute tut, steht in `openspec/specs/`
- Führe am Schluss die Tests aus und committe. **Nicht pushen**: Die Commits werden auf dem Host geholt und geprüft

## Nicht ändern

- `.devcontainer/`, `.vscode/`, `.idea/`
- `.github/workflows/`
- Build-Wrapper: `mvnw`, `mvnw.cmd`, `.mvn/wrapper/`

## Build und Tests

- Abhängigkeiten Frontend (einmal nach dem Klonen): `cd src/main/webapp && npm ci`
- Backend-Tests: `./mvnw test -B -DskipFrontendTests=true`, eine Klasse mit `-Dtest='<Klasse>'`
- Frontend-Tests: `cd src/main/webapp && npm test`
- Formatieren: `./mvnw -B -q spotless:apply` und `cd src/main/webapp && npm run format`
- Vor dem Commit: `scripts/gate.sh --fast`
- Mit Integrationstests (braucht Docker): `scripts/gate.sh`
