# frameworks/_template.md

Plantilla para documentar un framework de automatización. Archivo destino:
`frameworks/<nombre-del-repo>.md`. Actualizar este archivo al aprender
convenciones nuevas — no crear archivos sueltos por dato.

## Repo

- **Nombre:** `<nombre-del-repo>`
- **Path local:** `~/automation/<nombre-del-repo>`
- **Remote:** `git@github.com:your-org/<nombre-del-repo>.git`
- **Proyecto(s) Jira:** (ver `docs/projects-mapping.md`)
- **Stack:** Playwright + TypeScript · GitHub Actions · Allure / Playwright JSON

## Estructura

- Tests: `tests/**/*.spec.ts` (o path real)
- Fixtures / POM: `tests/fixtures/`, `pages/`
- Config: `playwright.config.ts`
- CI: `.github/workflows/*.yml`
- Reportes: `playwright-report/`, `allure-results/`, `test-results/results.json`

## Convenciones

- Naming de tests / tags (`@smoke`, `@PROJ-XXXX`, anotaciones Allure)
- Fixtures reutilizables y helpers de auth/datos
- Variables de entorno (solo nombres): `BASE_URL`, …
- Estrategia de waits / retries / isolation

## Gotchas

- (comportamientos del entorno QA, datos, feature flags)

## Comandos

```bash
npx playwright test
npx playwright test --grep @smoke
npx playwright show-report
```

## Historial

- YYYY-MM-DD: (aprendizaje)
