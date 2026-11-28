# frameworks/_template.md

> Copiá este template para documentar un framework de automatización nuevo.
> Nombre de archivo sugerido: `frameworks/<nombre-del-repo>.md` (ej. `checkout-service-automation.md`).
> Actualizá este archivo directamente cuando aprendas algo nuevo sobre este framework —
> no crees archivos nuevos por cada dato suelto.

## Repo

- **Nombre:** `<nombre-del-repo>`
- **Path local:** `~/Documents/automation/<nombre-del-repo>`
- **Remote:** `<git@gitlab.com:your-org/...>`
- **Proyecto(s) Jira asociados:** (ver también `docs/projects-mapping.md`)
- **Stack:** (ej. Cucumber.js + TypeScript, Playwright, etc.)

## Estructura del repo

- Features: `<path>`
- Steps: `<path>`
- JSONs de request: `<path>`

## Convenciones aprendidas

- Naming de escenarios/tags: (ej. tags `@Regresion @Backend @PROJ`, `@PROJ-XXXX` por caso)
- Steps genéricos reutilizables: (listar los más importantes y qué hacen)
- Variables de entorno relevantes (solo nombres, nunca valores): (ej. `CHECKOUT_SERVICE_BASE_URL`)
- Patrones de espera/eventual consistency (ej. polling helpers):
- Reglas de la base de datos / limpieza de datos de prueba:

## Gotchas / cosas que rompieron o costaron

- (ej. "un payment method nuevo no aparece en /methods si no tiene provider_code")

## Comandos útiles

- Correr todos los tests: `<comando>`
- Correr un tag/caso puntual: `<comando>`

## Historial de aprendizajes

<!-- Agregá una línea nueva por sesión/aprendizaje, con fecha. No crees archivos nuevos. -->

- YYYY-MM-DD: (qué se aprendió)
