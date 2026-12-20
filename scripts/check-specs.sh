#!/usr/bin/env bash
# Prüft alle Specs und offenen Changes unter openspec/ gegen das OpenSpec-Format. Läuft in scripts/gate.sh und in CI.
# Geprüft wird die Form, nicht ob der Code die Specs erfüllt: Das belegen die Tests.
# Die Version ist fixiert; bei einem Upgrade README.md mitziehen und im Projekt openspec update ausführen.
set -euo pipefail
cd "$(dirname "$0")/.."
OPENSPEC_TELEMETRY=0 npx --yes @fission-ai/openspec@2.4.1 validate --all --strict --no-interactive
