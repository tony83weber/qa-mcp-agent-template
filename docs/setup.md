# Setup — Configurar QA Architect Agent en una PC nueva

## 1. Cloná este repo e instalá Copilot CLI

**macOS / Linux:**
```bash
git clone <url-del-repo> qa-mcp-agent-template
cd qa-mcp-agent-template
bash install-agent.sh
```

`install-agent.sh` detecta tu sistema operativo e instala GitHub Copilot CLI si
todavía no lo tenés (Homebrew en macOS, script oficial en Linux, npm como
fallback). Si ya lo tenés instalado, no hace nada y sigue de largo.

**Windows (PowerShell):**
```powershell
git clone <url-del-repo> qa-mcp-agent-template
cd qa-mcp-agent-template
.\install-agent.ps1
```

`install-agent.ps1` hace lo mismo usando `winget` (o `npm` como fallback). Si
PowerShell bloquea la ejecución de scripts, corré una sola vez:
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

> ⚠️ **Después de instalar, cerrá la terminal de PowerShell y abrí una nueva**
> antes de correr `copilot`. El PATH recién se actualiza en una terminal nueva —
> si seguís en la misma ventana, `copilot` puede no encontrarse aunque la
> instalación haya sido exitosa.

> ⚠️ **Importante:** `.\install-agent.ps1` solo funciona si estás parado en una
> terminal de **PowerShell**. Si estás en `cmd.exe` (el símbolo del sistema
> clásico), ese comando no hace nada — `cmd` no sabe ejecutar `.ps1`. Desde
> `cmd`, corré en cambio:
> ```cmd
> powershell -ExecutionPolicy Bypass -File .\install-agent.ps1
> ```
> O directamente abrí una terminal de PowerShell (buscá "PowerShell" en el
> menú de inicio) y corré el script ahí.

> Nota: `bash install-agent.sh` no funciona en `cmd`/PowerShell de Windows a
> secas — ahí no hay `bash` nativo (solo si tenés Git Bash o WSL instalado).
> Por eso en Windows usá siempre `install-agent.ps1`.

Al abrir GitHub Copilot CLI (`copilot`) desde esta carpeta (o cualquier subcarpeta/
repo que la incluya), `AGENTS.md` se carga automáticamente y QA Architect Agent
ya sabe quién es y cómo operar.

## 2. Registrar los MCPs necesarios (Copilot CLI)

**Ya no se usan scripts manuales (`mcp-remote`, `start_mcp.sh`, etc.) — quedaron
obsoletos.** Los MCPs se registran nativamente en Copilot CLI con el comando `/mcp`.
Hacelo una sola vez por PC (queda guardado para siempre).

### 2.1 Atlassian MCP (Jira + Confluence)

1. Tipeá `/mcp add` y dale Enter.
2. En el primer campo completalo con **Atlassian**.
3. En tipo de conexión pone **HTTP**.
4. En URL poné: `https://mcp.atlassian.com/v1/mcp/`
5. El resto de los campos van vacíos, así que dale Enter hasta finalizar el
   formulario.
6. Seguí los pasos para autenticarte (login OAuth con tu cuenta de Atlassian).
7. Volvé a la terminal: debería confirmar que el servidor quedó **conectado**.
8. Verificalo saliendo con ESC de la sección de MCP y validando con el agente que
   ya puede conectarse con Jira (ej. pedile que lea una historia).

### 2.2 Playwright MCP (automatización end-to-end)

1. Tipeá `/mcp add` y dale Enter.
2. En el primer campo completalo con **Playwright**.
3. En tipo de conexión pone **stdio**.
4. En el tercer campo pone: `npx -y @playwright/mcp@latest`
5. El resto de los campos van vacíos, así que dale Enter hasta finalizar el
   formulario.
6. Volvé a la terminal: debería confirmar que el servidor quedó **conectado**.
7. Verificalo saliendo con ESC de la sección de MCP y validando con el agente que
   ya puede conectarse con las herramientas de Playwright.

### 2.3 GitLab MCP (opcional)

Permite leer pipelines, jobs, logs y MRs de los repos de
`gitlab.com/your-org` (requiere plan Premium/Ultimate). Se
registra igual, vía `/mcp` → OAuth. Ver detalle y ejemplo de config en
`docs/test-reports-analysis.md`.

> Si te salteás este paso y le pedís directamente al agente que lea una historia de
> Jira, él va a notar que falta el MCP de Atlassian y te va a guiar para
> registrarlo antes de seguir (ver regla en `AGENTS.md`).

## 3. Registrar los mismos MCPs en Cursor y Claude Code

Los servidores Atlassian y Playwright son los mismos; solo cambia dónde se
registran. Usá siempre:

| MCP | Tipo | Endpoint / comando |
|---|---|---|
| **Atlassian** | HTTP | `https://mcp.atlassian.com/v1/mcp/` |
| **Playwright** | stdio | `npx -y @playwright/mcp@latest` |
| **GitLab** (opcional) | HTTP | `https://gitlab.com/api/v4/mcp` |

### 3.1 Cursor

1. Abrí **Cursor Settings → MCP** (o editá `.cursor/mcp.json` en el proyecto / home).
2. Agregá los servidores con la misma URL/comando de la tabla.
3. Autenticá Atlassian vía OAuth cuando Cursor lo pida.
4. Reiniciá el agente de Cursor y verificá que las tools `Atlassian-*` /
   Playwright aparezcan disponibles.

Ejemplo mínimo de `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "Atlassian": {
      "url": "https://mcp.atlassian.com/v1/mcp/"
    },
    "Playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    }
  }
}
```

Cursor también carga `.cursorrules` → `AGENTS.md` como reglas del proyecto.

### 3.2 Claude Code

1. Registrá los MCPs con la CLI de Claude Code, por ejemplo:
   ```bash
   claude mcp add --transport http Atlassian https://mcp.atlassian.com/v1/mcp/
   claude mcp add Playwright -- npx -y @playwright/mcp@latest
   ```
2. Completá el OAuth de Atlassian si te lo pide.
3. Confirmá con `claude mcp list` (o el comando equivalente de tu versión).

Claude Code lee `CLAUDE.md`, que delega en `AGENTS.md` — misma identidad y reglas.

## 4. Credenciales

Hoy la autenticación de Jira/Confluence es vía OAuth (paso 2/3), así que este
archivo no es obligatorio para el flujo normal. Sirve como base para futuras
credenciales:

```bash
cp config/credentials.env.example config/credentials.env
```

`config/credentials.env` está en `.gitignore` — nunca se commitea el real.

## 5. Xray — limitación conocida

La asociación de Tests a Test Sets/Test Plans requiere la API GraphQL de Xray
Cloud (credenciales Client ID/Secret de admin de Xray), no la API estándar de
Jira. Esa asociación se hace a mano en Jira UI con el botón "Añadir tests" (ver
`docs/jira-xray-conventions.md`). No hay (ni está previsto por ahora) un MCP
propio de Xray — no hace falta configurar ningún token para esto.
