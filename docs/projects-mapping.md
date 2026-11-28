# Mapeo de proyectos Jira ↔ Frameworks de automatización

| Proyecto Jira | Nombre | Framework(s) | Path local | Stack |
|---|---|---|---|---|
| **PROJ** | Platform / ejemplo genérico | `checkout-service-automation` | `~/Documents/automation/checkout-service-automation` | Cucumber.js + TypeScript (BDD) — ver `frameworks/checkout-service-automation.md` |
| **CHK** | Checkout | `checkout-service-automation`, `checkout-frontend-automation` | `~/Documents/automation/checkout-*` | Playwright + TypeScript (a confirmar/documentar en `frameworks/`) |
| **INV** | Inventory | `inventory-api-automation` | `~/Documents/automation/inventory-api-automation` | Playwright + TypeScript (a confirmar/documentar en `frameworks/`) |

> Nota: el stack de `checkout-service-automation` se documentó como Cucumber.js
> (no Playwright) en la ficha de ejemplo. Los demás frameworks
> todavía no fueron explorados a fondo — actualizar esta tabla y crear el archivo
> correspondiente en `frameworks/` la primera vez que se trabaje con cada uno.
> Reemplazá keys, paths y nombres por los de tu organización.
