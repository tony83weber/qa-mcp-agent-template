# checkout-service-automation

## Repo

- **Nombre:** `checkout-service-automation`
- **Path local:** `~/Documents/automation/checkout-service-automation`
- **Remote:** `git@gitlab.com:your-org/ecommerce/qa/checkout-service-automation.git`
- **Proyecto(s) Jira asociados:** PROJ / CHK (Checkout) — ver `docs/projects-mapping.md`
- **Stack:** Cucumber.js + TypeScript (BDD)

## Estructura del repo

- Features: `backend/features/**/*.feature`
- Steps: `backend/steps/**/*.ts`
- JSONs de request: `backend/jsons/request/**/*.json`
- Config/env: `support/config.ts` carga `.env` (no `.env.qa`)

## Convenciones aprendidas

- Tags de ejemplo en features existentes: `@Regresion @Backend @PROJ`, más un tag por
  caso puntual (ej. `@PROJ-4067`).
- Steps genéricos reutilizables en `backend/steps/common/apiCommon.steps.ts`: setear
  base URL por env var (`El usuario utiliza la url base del servicio "X"` → lee
  `${X}_BASE_URL`), setear endpoint, cargar/modificar JSON de request, ejecutar
  verbos HTTP, validar status code/campos/estructura de la respuesta.
- Steps de DB/limpieza en `backend/steps/checkout/creationPaymentMethod.steps.ts`
  (ej. `getPaymentMethodByNameRepository`).
- Polling para eventual consistency (search index): helper `reintentarHasta` en
  `backend/steps/catalog/catalog.helpers.ts`.
- Variables de entorno relevantes (solo nombres): `CHECKOUT_SERVICE_BASE_URL`,
  `PAYMENT_METHODS_BASE_URL`, `INVENTORY_API_BASE_URL`,
  `DB_CHECKOUT_QA_*`, `DB_CATALOG_QA_*`, `OPENSEARCH_CATALOG_*`.
  `AUTH_TOKEN` vacío: algunos endpoints de checkout no requieren auth en QA.

## Gotchas / cosas que rompieron o costaron

- Un payment method recién creado **no aparece en `/methods`** si no tiene `provider_code`
  (queda null por default). Necesita estar asociado a un provider.
- La cadena completa para que un método nuevo aparezca en `/methods?type=card`:
  Payment Method (con `provider_code`) → Provider Zone (`PAYMENT_METHODS`
  `/provider-zone/`, devuelve `zone_id`) → Circuit de tipo `ImmediateCheckout`
  que linkea `method_id` + `zone_id`. **No `HomeDelivery`** (ese es para otro flujo).
  El endpoint para crear circuitos `ImmediateCheckout` puede variar por ambiente.
- Tabla `checkout_circuits`: columnas incluyen `id`, `method_id`, `type` (valores
  de ejemplo: `HomeDelivery`, `ImmediateCheckout`, `StorePickup`), más FKs de
  rule/quote.
- Confirmado por curl en QA: `GET {CHECKOUT_SERVICE_BASE_URL}methods?type=card`
  devuelve 200 con estructura `paymentTerms` + `methods` (keyed por id/external_id),
  coincide con el contrato del RFC de Payment Methods.

## Comandos útiles

- (completar cuando se identifiquen los comandos exactos de `package.json` /
  `cucumber.json`, ej. patrón visto: `test:proj4067`)

## Historial de aprendizajes

- YYYY-MM-DD: Explorado a fondo para automatizar PROJ-123 (payment methods). Se armó la
  cadena de dependencias method→zona→circuito. Se creó branch
  `PROJ-123-QA-Automation`. Quedó pendiente escribir los `.feature`/`.steps.ts`
  para casos de estructura del endpoint y día cerrado → `NO_METHOD`.
- YYYY-MM-DD: Limpiar datos de prueba creados en QA antes de cerrar la automatización
  (`test_Automation_PaymentFlow_<id>`).
