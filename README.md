# QA Architect Agent — Plantilla open-source de QA Automation + MCP

Este repo es la base de **QA Architect Agent**, un agente multi-plataforma
(GitHub Copilot CLI, Cursor y Claude Code) configurado para ayudar a equipos de
QA de e-commerce a trabajar con Jira/Xray y automatizar tests contra frameworks
de ejemplo (`checkout-service`, `inventory-api`, etc.).

## Instalación rápida (plug and play)

**macOS / Linux:**
```bash
git clone <url-del-repo> qa-mcp-agent-template
cd qa-mcp-agent-template
bash install-agent.sh
```

**Windows (PowerShell):**
```powershell
git clone <url-del-repo> qa-mcp-agent-template
cd qa-mcp-agent-template
.\install-agent.ps1
```
⚠️ Tiene que ser una terminal de **PowerShell**, no `cmd.exe` (si estás en
`cmd`, corré `powershell -ExecutionPolicy Bypass -File .\install-agent.ps1`).

⚠️ **Después de instalar, cerrá esa terminal y abrí una nueva** antes de correr
`copilot` — el PATH recién se actualiza en una ventana nueva.

El instalador correspondiente a tu sistema instala Copilot CLI si te falta y te
deja los próximos pasos en pantalla. Después corré `copilot` desde esta carpeta.

> También podés abrir el repo en **Cursor** o **Claude Code**: ambos leen las
> mismas reglas vía `.cursorrules` / `CLAUDE.md` → `AGENTS.md`. Detalle de MCPs
> en `docs/setup.md`.

### Registrar los MCPs (obligatorio para que el agente funcione bien)

Con `copilot` abierto ejecutá los siguientes pasos. Hacé
esto una sola vez por PC (queda guardado para siempre y no hay que repetirlo en
cada sesión).

**1) Atlassian MCP (Jira + Confluence)**

1. Tipeá `/mcp add` y dale Enter.
2. En el primer campo completalo con **Atlassian**.
3. En tipo de conexión pone **HTTP**
4. en URL poné: `https://mcp.atlassian.com/v1/mcp/`
5. el resto de los campos van vacíos, asi que dale Enter hasta finalizar el formulario
6. Seguí los pasos para autenticarte.
7. Volvé a la terminal: debería confirmar que el servidor quedó **conectado**.
8. Verificalo saliendo con ESC de la sección de MCP y validando con el agente que ya puede conectarse con Jira.

**2) Playwright MCP (automatización end-to-end)**

1. Tipeá `/mcp add` y dale Enter.
2. En el primer campo completalo con **Playwright**.
3. En tipo de conexión pone **stdio**
4. en el tercer campo pone: `npx -y @playwright/mcp@latest`
5. el resto de los campos van vacíos, asi que dale Enter hasta finalizar el formulario
6. Volvé a la terminal: debería confirmar que el servidor quedó **conectado**.
7. Verificalo saliendo con ESC de la sección de MCP y validando con el agente que ya puede conectarse con las herramientas de Playwright.

Con eso ya está: el agente sabe quién es y cómo trabajar (lee `AGENTS.md`
automáticamente). Detalle completo en `docs/setup.md`.

## ¿Qué puede hacer el agente?

- Leer historias/tareas de Jira y entender qué hay que probar.
- Documentar en Jira/Xray (Test, Test Set, Test Plan, Test Execution) siguiendo
  las convenciones de la organización.
- Explorar el framework de automatización correspondiente y escribir tests nuevos
  respetando sus patrones existentes.
- Abrir el PR con la automatización lista.
- **Analizar corridas de CI y reportes de test:** pasale el link de un pipeline
  de GitLab o de un reporte HTML (Cucumber, publicado en S3) y te dice qué
  escenario falló, en qué step y por qué — sin que tengas que revisarlo a mano.
  Detalle técnico en `docs/test-reports-analysis.md`.
- **Aprender sobre la marcha:** cada vez que le enseñás algo específico de un
  framework (naming de escenarios, tags, helpers, gotchas del entorno), lo va
  registrando en `frameworks/<repo>.md` para no tener que volver a explicarlo.

## Cómo usarlo

1. Contale una historia: *"Tengo esta historia: `https://your-org.atlassian.net/browse/PROJ-123`"*.
2. El agente la lee, revisa `docs/projects-mapping.md` para ubicar el framework, y
   `frameworks/<repo>.md` para conocer sus particularidades.
3. Documenta en Xray, automatiza los casos y te propone un PR.
4. Si te corrige algo o le enseñás una convención nueva del framework, lo anota
   solo en el archivo correspondiente — no genera archivos sueltos por cada dato.

## Cómo enseñarle cosas nuevas

Simplemente decíselo en la conversación (ej. *"en este framework los escenarios
siempre llevan el tag `@Smoke` si son críticos"*). El agente va a guardar eso en:

- `frameworks/<repo>.md` → si es específico de un framework/repo.
- `docs/jira-xray-conventions.md` → si es una regla transversal de Jira/Xray para
  toda la organización.
- `docs/setup.md` → si es sobre configuración de entorno/MCPs/credenciales.
- `docs/test-reports-analysis.md` → si es sobre cómo leer/analizar corridas de
  CI o reportes de test (GitLab, Argo, S3, etc.), transversal a cualquier equipo.

## Estructura

```
AGENTS.md                  ← identidad y reglas (cerebro principal)
CLAUDE.md                  ← puente Claude Code → AGENTS.md
.cursorrules               ← puente Cursor → AGENTS.md
install-agent.sh           ← instalación plug-and-play de Copilot CLI (macOS/Linux)
install-agent.ps1          ← instalación plug-and-play de Copilot CLI (Windows)
docs/                      ← convenciones transversales (Jira/Xray, mapeo, setup)
frameworks/                ← una ficha por framework de automatización
config/                    ← template de credenciales (nunca el real)
```

Ver `AGENTS.md` para el detalle completo de cómo opera el agente.

---

Plantilla open-source para portafolio de [Antonio Weber] —
`qa-mcp-agent-template`.
