---
# Schalter für die Hooks unter .claude/flow/scripts/
spelling: swiss
guard-env: true
test-guard: true
base-branch: main
---

# Ablauf für PIckel

Schalter für die Hooks (Kopf) und Build-Befehle. Der Ablauf ist OpenSpec: `CLAUDE.md` → «Arbeitsablauf mit Claude».

## Build

Ein Maven-Modul mit Backend und Frontend (Quinoa). Ausgabe immer in eine Datei, z. B.
`> "${TMPDIR:-/tmp}/pickel-build.log" 2>&1; echo "exit $?"` — sonst füllt das Maven-Log den Kontext.

**Voraussetzung Frontend:** Node aus `.nvmrc` und npm 11 (`packageManager` in `package.json`). Nach einem frischen
Klon einmal `cd src/main/webapp && npm ci`.

- **Formatieren:** `./mvnw -B -q spotless:apply` und `cd src/main/webapp && npm run format`
- **Im Loop** (Backend): `./mvnw test -B -DskipFrontendTests=true`, eine Klasse mit `-Dtest='<Klasse>'`;
  (Frontend): `cd src/main/webapp && npm test`
- **Schnell** (wie der Unit-Job in CI): `scripts/gate.sh --fast` — Prettier, Spotless, JUnit inkl. ArchUnit, Vitest,
  PIT
- **Integration:** `./mvnw verify -B -DskipFrontendTests=true` — `CucumberIT` und `SmokeIT` gegen
  Dev-Services-PostgreSQL. Braucht Podman oder Docker
- **Abschluss ohne Fail-Fast:** `scripts/gate.sh` — alles oben in einer Kette samt Image-Build; muss vor jedem Push
  grün sein
- **Mutation allein:** `./mvnw test-compile -B -Pmutation`, Bericht unter `target/pit-reports/index.html`.
  Überlebende Mutanten heissen: Ein Test fehlt, nicht die Schwelle senken
- **Ausgabe auswerten:**
  `grep -E '\[ERROR\]|FAIL|Tests run:.*(Failures|Errors): [1-9]|Test Files|below threshold|Violation|BUILD' "${TMPDIR:-/tmp}/pickel-build.log" | head -60`

