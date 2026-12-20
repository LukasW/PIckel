# ADR 0008: OpenSpec statt des eigenen Ablaufs

**Status:** Angenommen
**Datum:** 2026-12-20

## Kontext

Der Ablauf mit den Skills `/flow-*` war eine Eigenentwicklung: Stories unter `spec/user-stories/`, ein Change-Ordner mit
Delta je Issue, eigene Reviewer-Agenten, ein Drift-Skript und ein Nachtlauf. [OpenSpec](https://github.com/Fission-AI/OpenSpec)
löst dieselbe Aufgabe mit einem verbreiteten Format, das mehrere Agenten verstehen. Ziel ist, OpenSpec im Originalzustand
kennenzulernen, ohne eine Mischform zu pflegen.

## Entscheid

- OpenSpec 2.4.1 im Standard-Schema `spec-driven`, Skills im Projekt (`skillsScope: project`), Artefakte auf Deutsch
- `openspec/specs/` ist die Spezifikation, gegliedert nach Fachbereich. Die 15 Stories sind dorthin umgeschrieben, ihre
  Szenarien wörtlich aus den `.feature`-Dateien übernommen
- Die Cucumber-Szenarien bleiben als Tests, sind aber nicht mehr die Spezifikation
- Begriffe, MVP-Umfang und Releases stehen in `docs/produkt.md`, weil OpenSpec dafür keinen Ort hat
- Die alten Change-Ordner liegen unverändert unter `openspec/changes/archive/`, mit dem Datum ihrer Entstehung im Namen
- Entfernt: Skills `/flow-*`, Reviewer-Agenten, Story-Drift-Prüfung, Nachtlauf, Kostenauswertung
- Es bleiben das Gate und die Guards für Push, Labels und die Geheimnis-Datei: Sie schützen das Repository unabhängig vom
  Ablauf. Sie liegen weiter unter `.claude/flow/scripts/`, ihre Schalter im Kopf von `.claude/flow.md`

## Konsequenzen

- Ersetzt die Teile von ADR 0001, 0002, 0004 und 0007, die den Ablauf `/flow-*` beschreiben; Skill-Format, lokale
  Pflicht-Checks und Copilot-Hooks daraus gelten weiter
- Der Pflicht-Check «Spec-Drift» prüft nur noch die Form (`scripts/check-specs.sh`). Dass Code ohne Spec geändert wird
  oder Szenarien und `.feature`-Dateien auseinanderlaufen, fällt nicht mehr automatisch auf
- Feste Freigaben, unabhängige Tests aus der Spezifikation und Reviews in frischem Kontext erzwingt niemand mehr; wer
  sie will, stösst sie selbst an
- Das Suffix `(US-<nr>)` in älteren Tests und `.feature`-Dateien verweist auf das GitHub-Issue gleicher Nummer
