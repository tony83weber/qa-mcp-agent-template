# QA Architect Agent

Plantilla open-source para un agente de QA Automation multi-runtime
(**GitHub Copilot CLI**, **Cursor**, **Claude Code**). El agente opera el ciclo
de calidad sobre Jira + Xray y automatiza contra frameworks Playwright
(TypeScript), con evidencia en GitHub Actions y reportes Allure / Playwright JSON.

## Arquitectura

```
AGENTS.md          ← router del agente (rol, HITL, carga bajo demanda)
docs/              ← playbooks cargados solo cuando la intención lo requiere
frameworks/        ← fichas por repo de automatización
mcp-configs/       ← plantillas declarativas Atlassian + Xray + Playwright
config/            ← credenciales locales (gitignore)
```

Tres pilares MCP:

| Pilar | Responsabilidad |
|---|---|
| **Atlassian MCP** | Historias, bugs, Confluence |
| **Xray MCP** | Tests, Test Plans, Test Executions, resultados |
| **Playwright MCP** | Exploración y automatización E2E en browser |

## Instalación

**macOS / Linux**
```bash
git clone <repo-url> qa-mcp-agent-template
cd qa-mcp-agent-template
bash install-agent.sh
```

**Windows (PowerShell)**
```powershell
git clone <repo-url> qa-mcp-agent-template
cd qa-mcp-agent-template
.\install-agent.ps1
```

Tras instalar Copilot CLI, abrí una terminal nueva (PATH) y registrá los MCPs.
En Cursor o Claude Code, copiá las plantillas de `mcp-configs/` (ver
`docs/setup.md`).

## Capacidades

- Analizar historias Jira y derivar cobertura de prueba.
- Generar y vincular artefactos Xray (Test → historia, Test Plan, Test Execution).
- Automatizar en Playwright TypeScript respetando convenciones del repo destino.
- Interpretar fallos desde GitHub Actions, Allure o Playwright JSON reports.
- Abrir PRs con la automatización lista (previa confirmación).
- Acumular conocimiento de frameworks en `frameworks/<repo>.md` sin fragmentar docs.

## Uso típico

1. Indicá una historia: `https://your-org.atlassian.net/browse/PROJ-123`.
2. El agente carga `docs/projects-mapping.md` y la ficha del framework.
3. Propone Tests / Plan en Xray; tras tu OK, los crea vía Xray MCP.
4. Implementa escenarios Playwright y prepara el PR.

## Aprendizaje continuo

Nuevas convenciones se escriben en el archivo existente que corresponda:

| Tipo de conocimiento | Destino |
|---|---|
| Específico de un framework | `frameworks/<repo>.md` |
| Test management / Xray | `docs/test-management-xray.md` |
| Setup / MCPs / secretos | `docs/setup.md` |
| Análisis de CI / reportes | `docs/test-reports-analysis.md` |

## Licencia / origen

Plantilla open-source `qa-mcp-agent-template` — portafolio de Antonio Weber.
