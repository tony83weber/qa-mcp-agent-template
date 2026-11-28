# Mapeo Proyecto Jira ↔ Framework

Tabla de enrutamiento: dada una key de proyecto Jira, el agente identifica el
repo de automatización y su ficha en `frameworks/`.

| Proyecto | Dominio | Framework | Path local (ejemplo) | Stack |
|---|---|---|---|---|
| **PROJ** | Platform (genérico) | `checkout-service-automation` | `~/automation/checkout-service-automation` | Playwright + TypeScript — `frameworks/checkout-service-automation.md` |
| **CHK** | Checkout | `checkout-service-automation`, `checkout-frontend-automation` | `~/automation/checkout-*` | Playwright + TypeScript |
| **INV** | Inventory | `inventory-api-automation` | `~/automation/inventory-api-automation` | Playwright + TypeScript (API / request fixtures) |

## Cómo mantener la tabla

1. Primera vez que se trabaja un repo: crear `frameworks/<repo>.md` desde
   `_template.md` y actualizar esta fila.
2. Reemplazar keys, paths y remotes por los de tu organización.
3. Stack de referencia del template: **Playwright (TypeScript) + GitHub Actions
   + Allure / Playwright JSON reports**. Si un repo usa otro reporter, documentarlo
   en su ficha, no cambiar el estándar del template.

## Resolución en runtime

1. Extraer project key del issue (`PROJ-123` → `PROJ`).
2. Leer esta tabla.
3. Cargar `frameworks/<repo>.md` antes de escribir tests.
