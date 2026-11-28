# Análisis de CI y reportes de prueba

Capacidad transversal: interpretar fallos de automatización sin abrir reportes
a mano. Stack de referencia: **GitHub Actions** + **Allure** y/o
**Playwright JSON / HTML reports**.

## Entradas que el agente acepta

- URL de un workflow run / job de GitHub Actions.
- Artefacto descargado: `allure-results/`, `allure-report/`, `test-results/`,
  `playwright-report/`, o `results.json` (Playwright JSON reporter).
- Comentario de PR con link a checks fallidos.

## 1. GitHub Actions

Con `gh` autenticado (o logs pegados por el usuario):

```bash
gh run list --repo <owner>/<repo> --limit 10
gh run view <run-id> --repo <owner>/<repo> --log-failed
gh run download <run-id> --repo <owner>/<repo> --name playwright-report
```

Extraer: job fallido, nombre del test (`test.describe` / título), assertion,
stack, y si el fallo es de producto, flaky o infra (timeout de red, fixture).

## 2. Playwright JSON report

Reporter típico en `playwright.config.ts`:

```ts
reporter: [
  ['list'],
  ['json', { outputFile: 'test-results/results.json' }],
  ['html', { open: 'never' }],
]
```

Análisis:

1. Parsear `suites` → `specs` → `tests` → `results`.
2. Filtrar `status === 'failed' | 'timedOut'`.
3. Para cada fallo: `title` completo, `error.message`, `error.stack`, proyecto
   (browser), retry count.
4. Cruzar con attachments (`screenshot`, `video`, `trace`) bajo `test-results/`.

Salida esperada al usuario: escenario, paso/aserción, causa probable, y si
conviene re-run, bug nuevo o ajuste de test.

## 3. Allure

Si el pipeline publica Allure:

1. Preferir `allure-results` (JSON crudo) sobre el HTML renderizado.
2. Indexar `result` files por `status` (`failed` / `broken`).
3. Leer `statusDetails.message` / `trace`, labels (`epic`, `story`, `tag`,
   `AS_ID` / key Xray si existe), y attachments.
4. Mapear `AS_ID` o tag `@PROJ-123` al Test / Execution en Xray cuando exista.

## 4. Publicación de evidencia en Jira/Xray

Tras confirmar un retest o una Execution:

1. Actualizar Test Execution / test runs vía **Xray MCP** (HITL).
2. Comentar en el bug/historia (Atlassian MCP, HITL) con:
   - resumen pass/fail,
   - link al workflow run de GitHub Actions,
   - link o path al Allure / Playwright report si está versionado o hosted.

No depender de buckets S3 ad-hoc ni parsers de Cucumber HTML embebido: el
formato canónico de este template es Playwright JSON + Allure.

## 5. Comentario de verificación (plantilla)

```
Retest <ISSUE-KEY> — PASS|FAIL
- Workflow: <url gh actions>
- Report: Allure|Playwright HTML <url o artifact>
- Casos: N passed / M failed
- Notas: <flaky / datos / regresión>
```
