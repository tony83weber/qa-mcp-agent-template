# Convenciones de Jira/Xray — E-commerce (plantilla)

Reglas transversales, válidas para cualquier proyecto Jira de ejemplo (`PROJ`,
`CHK`, `INV`, etc.), aprendidas trabajando con el MCP de Atlassian y la UI de Xray.

## Convención de nombres de Test

```
[Capa][Módulo][Sub-módulo] Validar que <comportamiento esperado>
```

Ejemplo:
> `[Back][Checkout][Payment Methods] Validar que cualquier cambio de estado o
> configuración de un medio de pago (delete, disable, update) impacte correctamente
> en la disponibilidad del checkout`

## Estructura de documentación de pruebas

```
Historia/Tarea
   └── link "Test" → Test Set (agrupa los Tests de la historia)
   └── link "Test" → Test Plan (agrupa alcance + resultados)
   └── link "Test" → Test Execution "Ciclo N" (ejecución real)
                          └── link "Defect" → Bug encontrado
```

Referencia validada con PROJ-1206 / PROJ-1257 (Test Set) / PROJ-1258 (Test Plan).

## Limitación conocida (importante): Test Set / Test Plan ↔ Tests

La asociación real de **Tests dentro de un Test Set o Test Plan NO es un issuelink
estándar de Jira**. Xray la maneja con su propia API GraphQL Cloud
(`xray.cloud.getxray.app/api/v2/graphql`, mutación `addTestsToTestSet`), separada
de la API de Jira, con credenciales propias (Xray Client ID/Secret, generadas en
Jira → Apps → Xray → API Keys, requiere admin de Xray).

**Consecuencia práctica:** el MCP de Atlassian (que solo envuelve REST estándar de
Jira/Confluence) **no puede** asociar Tests a un Test Set/Test Plan. Se debe hacer
manualmente en la UI de Jira, con el botón nativo de Xray **"Añadir tests"** —
nunca con un issuelink genérico tipo "Test".

Se evaluó `sajithrw/mcp-jira-xray` (MCP no oficial) y se descartó: solo lectura,
no soporta la mutación necesaria, y requiere guardar credenciales de Jira sin
auditar. Por ahora no se construye un MCP propio de Xray — el paso manual con
"Añadir tests" es suficiente y no requiere configurar ningún token.

## IDs de tipos de issue en Xray (proyecto PROJ, pueden variar por proyecto)

| Tipo | ID |
|---|---|
| Test | 10429 |
| Test Set | 10430 |
| Test Plan | 10431 |
| Test Execution | 10432 |
| Precondition | 10433 |
| Sub Test Execution | 10434 |

Link type "Test" (id 10205): outward = "tests", inward = "is tested by".

## Reglas de creación de issues

- El proyecto **PROJ requiere el campo "Descripción"** como obligatorio para crear
  cualquier issue (incluidos Test/Test Set/Test Plan) — siempre pasar una
  descripción no vacía o `createJiraIssue` falla con 400.
- **Etiqueta obligatoria `IA`:** todo issue que el agente cree en Jira, sin
  importar el tipo (Bug, Test, Test Set, Test Plan, Test Execution, historia,
  etc.) ni el proyecto, debe llevar la label **`IA`** en el campo `labels` al
  crearlo. Objetivo: poder medir en cualquier proyecto qué se generó vía
  automatización con IA. Sin excepciones.

## Convención de reporte de bugs

Fuente de referencia (plantilla genérica de la org):
`https://your-org.atlassian.net/wiki/spaces/QA/pages/<PAGE_ID>/Bug+Report+Template`

**Título del bug:**
```
[Equipo] Flujo: Breve descripción del problema
```
Ejemplos: `[E-Commerce] Checkout: Botón 'Guardar' no responde`,
`[Customer] Login: Error 500 al crear usuario`.

- Siempre el equipo entre corchetes `[ ]`.
- El flujo va antes de la descripción, separado por `:`.
- Nada de títulos genéricos ("la app no funciona", "Error en la app").

**Campos obligatorios del reporte** (usar esta estructura en la descripción del
issue):

1. **Descripción** — explicación breve y clara del problema.
2. **Pasos para reproducir** — numerados, incluyendo los datos de prueba
   usados (usuario, password, IDs, etc.).
3. **Resultado actual** — qué pasa realmente.
4. **Resultado esperado** — qué debería pasar; se puede linkear el
   requerimiento/historia.
5. **Evidencia (adjuntos)** — capturas, logs, video (opcional) siempre que sea
   posible.
6. **Entorno de prueba** — dispositivo/SO, browser, versión del
   sistema/aplicación, y **Ambiente (Producción/QA/Desarrollo) es mandatorio**.

## Adjuntar el reporte HTML al retestear un bug

Cuando el agente retestea un bug y confirma el fix (comentario de verificación),
**siempre** debe subir el reporte HTML de la corrida (Cucumber/Playwright) y
pegar el link resultante en el comentario, para que cualquiera pueda abrirlo
sin depender de un attachment binario en Jira.

**Cómo subirlo (solo desde Copilot CLI/Cursor/Claude Code en terminal — requiere
acceso a la red interna / VPN de la organización):**

```bash
curl -s --max-time 20 -F "file=@reports/cucumber-report.html" \
  "https://qa-tools.example.com/public/report/upload"
```

Responde `{"reportUrl": "https://test.reports.bucket.s3.amazonaws.com/.../TestAutomationReport.html?X-Amz-..."}`
— es el mismo servicio interno de tools de QA que usa CI para subir reportes y
notificar al canal del equipo (ver `utils/common/reportUploader.utils.ts` /
`googleChatNotifier.utils.ts` en los frameworks de automatización, ej.
`inventory-api-automation`). Genera una URL presignada de S3 con varios días
de validez, sin necesitar credenciales de AWS.

- Si el endpoint no responde (timeout), lo más probable es que falte
  conexión a la VPN de la organización — avisar al usuario antes de asumir que el
  servicio está caído.
- Pegar el `reportUrl` devuelto en el comentario de Jira junto con el resumen
  de la corrida de regresión (ver ejemplo de buen comentario de verificación
  en `docs/test-reports-analysis.md`).

## Documentar el razonamiento en Confluence (continuidad entre usuarios)

QA Architect Agent corre con el contexto de sesión/memoria de **cada usuario por
separado** (por diseño, es privado — no se comparte entre cuentas). Esto
significa que si un QA analiza una historia con el agente y después otro QA
instala el agente en su propia PC para retomar esa misma historia,
su instancia **no tiene acceso** al razonamiento que se hizo antes:
qué se investigó, qué endpoints/tablas se usaron, qué se descartó y por qué.

Para que el agente sea "la misma persona" sin importar quién lo esté usando, el
razonamiento de valor (no el resultado final, que ya vive en el Test/Test
Set de Xray) tiene que quedar en un lugar **compartido y permanente**, no en
memoria de IA. La convención es:

1. **Página de Confluence**, no comentario largo de Jira. Un comentario de
   verificación/retest está bien que sea largo (ver sección de arriba), pero
   el análisis de *cómo se armaron los casos de prueba* de una historia va en
   Confluence — ahí se puede estructurar con secciones, tablas, código, etc.
   sin ensuciar el historial de comentarios del issue. Además Jira no permite
   adjuntar archivos vía el MCP de Atlassian actualmente (solo texto/comentarios),
   así que Confluence es la única opción para contenido rico.
2. **Estructura de carpetas en el espacio Calidad (QA)**:
   ```
   Calidad (QA)
   └── QA Architect Agent                 (carpeta, creada a mano)
       └── <Equipo>_logs                  (carpeta, creada a mano, ej. Fulfillment_logs)
           └── <Area>_logs                (carpeta, creada a mano, ej. Checkout_logs)
               └── <Funcionalidad>        (página-contenedora, creada por el agente, ej. "Payment Methods")
                   └── <ISSUE-KEY>        (página con el análisis, creada por el agente, ej. "PROJ-123")
   ```
   Las **carpetas nativas de Confluence solo se crean a mano** (la API de
   Atlassian MCP no tiene una tool para crear carpetas, solo páginas). Por
   eso los primeros niveles (`QA Architect Agent`, `<Equipo>_logs`, `<Area>_logs`)
   los arma el usuario una única vez desde la UI. De ahí para abajo, el agente
   usa **páginas normales como si fueran carpetas** (una página puede tener
   páginas hijas y se ve igual en el árbol de navegación) — eso sí lo puede
   crear/anidar libremente vía `Atlassian-createConfluencePage`.
   - La página de `<Funcionalidad>` es solo un índice corto con links a cada
     historia documentada abajo.
   - Cada `<ISSUE-KEY>` tiene el detalle real: qué se investigó, cadena de
     dependencias, decisiones de alcance, gotchas, links a Test Set/Test Plan.
3. **Comentario corto en el issue de Jira** con el link a la página de
   Confluence (no reemplaza la página, la referencia):
   ```
   Documenté el análisis y razonamiento de esta historia en Confluence,
   para que quede disponible para cualquiera que retome el trabajo:
   <link a la página de Confluence>
   ```
4. **Nota técnica**: al crear/editar páginas de Confluence vía
   `Atlassian-createConfluencePage` / `Atlassian-updateConfluencePage`, pasar
   siempre `contentFormat: "markdown"` — sin ese parámetro, el markdown se
   guarda como texto plano literal (headers `###`, negritas `**`, etc. no se
   renderizan).

## Convenciones de comunicación

- Siempre incluir el link clickeable de Jira al mencionar cualquier issue:
  `https://your-org.atlassian.net/browse/<KEY>`.
