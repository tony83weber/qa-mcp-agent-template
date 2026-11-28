# Análisis de corridas de CI y reportes de test

Esta capacidad es **transversal**: aplica a cualquier equipo/framework de
e-commerce que use GitLab CI y/o publique reportes HTML (Cucumber, Playwright,
etc.) en un bucket S3. No es específica de un repo — por eso vive acá y no en
`frameworks/<repo>.md`.

## Qué puede hacer el agente

Pasále al agente el link de un reporte (o el del pipeline/MR en GitLab) y te
devuelve: qué escenario falló, en qué step exacto, el mensaje de error, y el
contexto (requests/responses de la corrida) para entender la causa — sin que
tengas que abrir el HTML a mano y buscar entre cientos de pasos.

## 1. GitLab MCP (pipelines, jobs, MRs)

Si tu org usa GitLab Premium/Ultimate en `gitlab.com/your-org`, el MCP
oficial de GitLab está disponible. Se registra igual que el de Atlassian, con
`/mcp` dentro de una sesión de Copilot CLI (o el equivalente en Cursor / Claude
Code — ver `docs/setup.md`):

```json
{"mcpServers":{"GitLab":{"type":"http","url":"https://gitlab.com/api/v4/mcp"}}}
```

Al conectar, pide autorización OAuth en el navegador. Tools útiles una vez
registrado: `get_pipeline_jobs`, `get_job_log`, `get_merge_request_pipelines`,
`manage_pipeline` (lista pipelines de un proyecto), `search` (busca código/archivos
en un repo, scope `blobs`).

> **Importante:** en algunos equipos de fulfillment el runner real de
> los tests **no es GitLab CI** sino **Argo** (Argo Workflows/CronJobs vía
> ArgoCD, ej. `argocd.fulfillment-01-dev.example.com`). El MCP de GitLab **no
> tiene visibilidad sobre Argo** — son sistemas distintos. Para esos casos, la
> vía de análisis es el reporte HTML que se publica en S3 (ver sección
> siguiente), no el pipeline de GitLab.

## 2. Bajar y analizar el reporte HTML desde un link de S3

Los reportes de test automation quedan en un bucket S3 con URL pre-firmada
(pre-signed URL) del estilo:

```
https://<bucket-con-puntos>.s3.amazonaws.com/<id>/TestAutomationReport.html?X-Amz-Algorithm=...&X-Amz-Signature=...
```

Suelen tener varios días de validez (`X-Amz-Expires`), así que no hace falta
credencial adicional para bajarlos, solo el link tal cual lo postean en el chat.

### Gotcha: el bucket tiene puntos en el nombre → falla el certificado TLS

Si el nombre del bucket contiene puntos (ej. `test.reports.bucket`), el estilo
"virtual-hosted" (`test.reports.bucket.s3.amazonaws.com`) rompe la validación
del certificado TLS, porque el cert de AWS es para `*.s3.amazonaws.com` (un
solo nivel de wildcard) y no matchea un hostname con subdominios extra. `curl`
(y `web_fetch`) van a fallar con `SSL: no alternative certificate subject name
matches`.

**No cambies a estilo "path"** (`s3.amazonaws.com/<bucket>/...`): la firma
`X-Amz-Signature` está calculada incluyendo el header `Host` original, así que
cambiar el host invalida la firma (`SignatureDoesNotMatch`).

**Solución:** mantené la URL virtual-hosted tal cual te la pasaron, pero bajala
con `curl -sk` (`-k` ignora la verificación de hostname del certificado, los
datos viajan igual por TLS válido, solo cambia el chequeo de nombre):

```bash
curl -sk -o /tmp/report.html "https://test.reports.bucket.s3.amazonaws.com/133102/TestAutomationReport.html?X-Amz-Algorithm=...&X-Amz-Signature=..."
```

### El reporte es un Cucumber HTML report (cucumber-html-formatter)

El HTML no tiene el resultado en el DOM — es una app React que renderiza un
JSON embebido en un `<script>` como `window.CUCUMBER_MESSAGES = [...]`
(formato oficial de mensajes de Cucumber: `testCase`, `pickle`,
`testCaseStarted`, `testStepFinished`, `attachment`, etc.). Para analizarlo
rápido, sin abrir el HTML en un browser:

1. Extraer el JSON de `window.CUCUMBER_MESSAGES = ` hasta el `</script>` que le
   sigue (con Python, buscando el índice de inicio/fin, no regex naive porque
   el JSON tiene arrays anidados).
2. Indexar por tipo de mensaje: `testCaseStarted` (id → testCaseId),
   `testCase` (id → pickleId + testSteps), `pickle` (id → name, steps, tags,
   uri), `testStepFinished` (testCaseStartedId + testStepResult.status +
   message si es FAILED).
3. Filtrar `testStepFinished` con `testStepResult.status == "FAILED"` → tenés
   el `testCaseStartedId` del escenario que falló y el mensaje de error
   completo (stacktrace incluido).
4. Cruzar `testCaseStartedId → testCase → pickle` para sacar el nombre del
   escenario, tags y el step exacto que falló (buscando el `pickleStepId`
   correspondiente al `testStepId` fallado dentro de `pickle.steps`).
5. Los `attachment` con `testCaseStartedId` igual al del escenario fallado dan
   el contexto: requests/responses HTTP loggeados paso a paso, útil para ver
   si el fallo es de datos, de un endpoint puntual, o de aserción.

Ejemplo de snippet Python que hace los pasos 1-4 (se puede pedir al agente que
lo regenere; es rápido una vez que sabe el approach).

### Tiempo de análisis

Con este approach, de "acá tenés el link" a "esto es lo que falló y por qué"
son ~3-4 tool calls (bajar el HTML, parsear el JSON, cruzar IDs, leer
attachments) — no hace falta ir jobs/pipeline por pipeline ni leer el HTML
renderizado a mano.
