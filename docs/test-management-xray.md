# Test Management con Xray MCP

Playbook de diseño, vínculo y reporte de pruebas. El agente carga este archivo
cuando la intención involucra cobertura Xray. Complementa Atlassian MCP (issues
Jira/Confluence) — no lo sustituye.

## Modelo de artefactos

```
Historia / Bug (Jira)
  └── link "Tests"  →  Test (definición Gherkin o pasos estructurados)
  └── (opcional)    →  Test Set  (agrupación lógica de Tests)
  └──               →  Test Plan (alcance de release / sprint)
                         └── Test Execution (corrida + resultados)
                                └── Defect link → Bug
```

Convención de título de Test:

```
[Capa][Módulo][Submódulo] Validar que <comportamiento observable>
```

Ejemplo: `[E2E][Checkout][Payment] Validar que un medio de pago deshabilitado no aparece en el funnel`.

## Pilares y herramientas

| Operación | MCP | Notas |
|---|---|---|
| Leer historia, AC, comentarios | Atlassian | Contexto funcional |
| Crear/actualizar Test (Gherkin o steps) | **Xray** | `xray_create_test`, update definition/steps |
| Vincular Test ↔ historia (`Tests` / *is tested by*) | **Xray** | `xray_add_test_associations` (o equivalente) |
| Agrupar en Test Set / Test Plan | **Xray** | `add_tests_to_test_set` / `add_tests_to_test_plan` |
| Crear Test Execution y registrar resultados | **Xray** | executions + test runs / import results |
| Página de razonamiento compartido | Atlassian → Confluence | Ver sección Continuidad |

Si las tools exactas difieren entre el MCP oficial (beta) y `@triparc/xray-mcp`,
el agente debe listar las tools disponibles y mapear a esta semántica — no
inventar issuelinks genéricos de Jira para asociaciones Xray.

## Flujo operativo del agente

### 1. Análisis (autónomo)

1. Leer la historia con Atlassian MCP.
2. Cargar `docs/projects-mapping.md` y la ficha `frameworks/<repo>.md`.
3. Proponer matriz de cobertura: casos positivos, negativos, frontera, regresión.

### 2. Diseño en Xray (requiere confirmación HITL)

Antes de escribir, presentar al usuario:

- Lista de Tests propuestos (título + tipo: Manual / Cucumber / Generic).
- Test Plan destino (existente o a crear) y Execution de ciclo si aplica.
- Labels: incluir siempre `IA` en issues creados por el agente.

Tras OK explícito:

1. Crear cada **Test** con definición:
   - **Cucumber/Gherkin** cuando el framework usa `.feature` / BDD.
   - **Steps estructurados** (Action / Data / Expected) para casos manuales o
     Generic alineados a Playwright test titles.
2. Vincular cada Test a la historia con la asociación nativa **Tests**.
3. Agregar Tests al **Test Plan** (y Test Set si el equipo lo usa).
4. Crear **Test Execution** del ciclo (`Ciclo N — <contexto>`) y asociarlo al Plan.

### 3. Automatización y resultados

1. Implementar en Playwright TypeScript según `frameworks/<repo>.md`.
2. Tras la corrida local o CI, publicar resultados al Test Execution vía Xray MCP
   (import JUnit/Xray JSON o actualización de test runs — según tool disponible).
3. Adjuntar evidencia: link al workflow de GitHub Actions, Allure report o
   artefacto Playwright JSON (ver `docs/test-reports-analysis.md`).

## Reglas de creación

- Descripción no vacía en todo issue (muchos proyectos Jira la marcan mandatory).
- Label obligatoria **`IA`** en todo issue generado por el agente.
- Nunca usar issuelink genérico de Jira como sustituto de
  `addTestsToTestSet` / `addTestsToTestPlan`.
- Bulk update / delete en Xray: siempre preview + confirmación (HITL).

## Bugs

Título: `[Equipo] Flujo: descripción concreta`.

Descripción mínima:

1. Descripción
2. Pasos de reproducción (con datos de prueba)
3. Resultado actual
4. Resultado esperado (link a historia/Test)
5. Evidencia (screenshot, Allure, video Playwright)
6. Entorno (browser/SO + **Ambiente** QA/Staging/Prod — mandatory)

## Continuidad entre usuarios (Confluence)

La memoria de sesión no se comparte entre operadores. Para análisis de historias
(no meros retests), publicar razonamiento en Confluence y dejar un comentario
corto en Jira con el link.

Estructura sugerida en el espacio QA:

```
QA Architect Agent/
  └── <Equipo>_logs/
        └── <Área>_logs/
              └── <Funcionalidad>/     ← página índice
                    └── <ISSUE-KEY>    ← análisis: alcance, descartes, links Xray
```

Las carpetas nativas de Confluence suelen crearse una vez a mano; el agente
anida páginas hijas vía Atlassian MCP con `contentFormat: "markdown"`.

Comentario tipo en Jira:

```
Análisis y decisiones de cobertura documentados en Confluence:
<link>
```

## Comunicación

Todo issue mencionado incluye URL clickeable:
`https://your-org.atlassian.net/browse/<KEY>`.
