# checkout-service-automation

Ficha de ejemplo (reemplazar paths/remotes por los de tu org).

## Repo

- **Nombre:** `checkout-service-automation`
- **Path local:** `~/automation/checkout-service-automation`
- **Remote:** `git@github.com:your-org/checkout-service-automation.git`
- **Proyecto(s) Jira:** PROJ / CHK — ver `docs/projects-mapping.md`
- **Stack:** Playwright + TypeScript · GitHub Actions · Allure + Playwright JSON

## Estructura

- Specs API/E2E: `tests/**/*.spec.ts`
- Fixtures: `tests/fixtures/`
- Page / API objects: `src/pages/`, `src/api/`
- Config: `playwright.config.ts` (projects por browser/env)
- CI: `.github/workflows/playwright.yml`
- Artefactos: `test-results/results.json`, `allure-results/`, `playwright-report/`

## Convenciones

- Tags en título o anotaciones: `@smoke`, `@checkout`, `@PROJ-XXXX` (trazabilidad Xray).
- Allure: `allure.id` / label `AS_ID` alineado a key de Test cuando exista.
- Auth vía fixture `authenticatedApi` / storageState — no hardcodear tokens en specs.
- Env vars (nombres): `BASE_URL`, `CHECKOUT_API_URL`, `PAYMENT_METHODS_URL`.
- Datos de prueba con prefijo `auto_` y cleanup en `afterAll` / fixture teardown.

## Gotchas

- Un payment method sin `provider_code` no aparece en `GET /methods`.
- Cadena típica: Payment Method → Provider Zone → Circuit `ImmediateCheckout`
  (no `HomeDelivery`) linkeando `method_id` + `zone_id`.
- Index/search puede ser eventually consistent: preferir polling helper con timeout
  acotado antes de fallar la aserción.

## Comandos

```bash
npx playwright test
npx playwright test --grep @PROJ-123
npx playwright test --reporter=json
npx playwright show-report
```

## CI

Workflow de referencia: job `test` → upload artifacts `playwright-report` y
`allure-results` → optional publish Allure pages. Análisis de fallos:
`docs/test-reports-analysis.md`.

## Historial

- 2026-03-28: Ficha migrada a stack Playwright + GitHub Actions + Allure/JSON
  (template modernization). Completar con hallazgos reales del repo destino.
