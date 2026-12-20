# PIckel

Werkzeug für das **PI Planning** (SAFe) — aktuell ein Walking Skeleton: Program Increments anlegen und auflisten,
durch alle Schichten von Angular bis PostgreSQL.

Quarkus 3.40 + Angular 22 in einem deploybaren JAR (Quinoa). Die SPA liegt unter `src/main/webapp`.

## Voraussetzungen

Entwickelt wird direkt auf dem eigenen Rechner:

- Java 25, Node aus `.nvmrc` (z. B. über nvm), npm 11
- Podman oder Docker (Dev Services starten PostgreSQL)
- `jq` (Claude-Hooks), `gitleaks` (pre-commit) und `gh` (Issues und PRs)

## Entwicklung

Einmal nach dem Klonen:

```bash
brew install jq gitleaks gh
git config core.hooksPath .githooks    # pre-commit: Gitleaks, Prettier, Spotless
nvm install                            # Node-Version aus .nvmrc
(cd src/main/webapp && npm ci)
```

Danach:

```bash
nvm use
./mvnw quarkus:dev                     # http://localhost:8080 (Hot-Reload für Java und Angular)
```

Swagger UI: http://localhost:8080/q/swagger-ui

## Tests

```bash
./mvnw test -B      # JUnit + Vitest
./mvnw verify -B    # + CucumberIT und SmokeIT gegen Dev-Services-PostgreSQL
```

## Produktion

```bash
./mvnw package
QUARKUS_DATASOURCE_JDBC_URL=jdbc:postgresql://host:5432/pickel \
QUARKUS_DATASOURCE_USERNAME=pickel QUARKUS_DATASOURCE_PASSWORD=… \
java -jar target/quarkus-app/quarkus-run.jar
```

## Mit Claude Code arbeiten

Siehe [`CLAUDE.md`](CLAUDE.md) (Architektur, Konventionen, Ablauf mit OpenSpec). Das CLI einmal installieren, mit der
Node-Version aus `.nvmrc`: `npm install -g @fission-ai/openspec@2.4.1`.
