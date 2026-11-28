# Setup — QA Architect Agent

Guía de instalación y registro de los tres pilares MCP: **Atlassian**, **Xray**
y **Playwright**.

## 1. Clonar e instalar el runtime CLI (opcional)

Si usás GitHub Copilot CLI:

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

Tras instalar, abrí una terminal nueva para que el PATH refleje `copilot`.
Desde `cmd.exe` en Windows: `powershell -ExecutionPolicy Bypass -File .\install-agent.ps1`.

Cursor y Claude Code no requieren este script: abrí el repo y configurá MCPs
como abajo. Ambos resuelven identidad vía `.cursorrules` / `CLAUDE.md` →
`AGENTS.md`.

## 2. Credenciales locales

```bash
cp config/credentials.env.example config/credentials.env
```

Completá al menos:

| Variable | Uso |
|---|---|
| `XRAY_CLIENT_ID` / `XRAY_CLIENT_SECRET` | Xray Cloud API Keys (Jira → Apps → Xray → API Keys) |
| `XRAY_BASE_URL` (opcional) | Override regional si aplica (`eu`, `us`, etc.) |

`config/credentials.env` está en `.gitignore`. Atlassian MCP autentica por OAuth
en el navegador; no necesita token en este archivo.

Exportá las variables de Xray en la sesión (o referenciálas desde el JSON MCP)
antes de arrancar el agente.

## 3. Tres pilares MCP

| MCP | Transporte | Endpoint / comando | Auth |
|---|---|---|---|
| **Atlassian** | HTTP | `https://mcp.atlassian.com/v1/mcp/` | OAuth |
| **Xray** | stdio | `npx -y @triparc/xray-mcp` | `XRAY_CLIENT_ID` + `XRAY_CLIENT_SECRET` |
| **Playwright** | stdio | `npx -y @playwright/mcp@latest` | — |

> **Xray oficial:** GetXray ofrece Xray MCP en closed beta
> ([docs](https://docs.getxray.app/space/XRAYCLOUD/1864335368/Xray%20MCP)).
> Si tu org tiene acceso, preferí ese endpoint HTTP y reemplazá el bloque
> `Xray` en las plantillas. `@triparc/xray-mcp` es el perfil stdio listo para
> usar con API Keys estándar de Xray Cloud.

Plantillas listas para copiar: `mcp-configs/cursor-mcp.json` y
`mcp-configs/claude-mcp.json`.

### 3.1 Copilot CLI

Una vez por máquina, con `copilot` abierto:

1. **Atlassian** — `/mcp add` → nombre `Atlassian` → HTTP →
   `https://mcp.atlassian.com/v1/mcp/` → completar OAuth.
2. **Xray** — `/mcp add` → nombre `Xray` → stdio →
   `npx -y @triparc/xray-mcp` → variables de entorno
   `XRAY_CLIENT_ID` / `XRAY_CLIENT_SECRET`.
3. **Playwright** — `/mcp add` → nombre `Playwright` → stdio →
   `npx -y @playwright/mcp@latest`.

Verificá que las tools de cada servidor aparezcan antes de pedir trabajo remoto.

### 3.2 Cursor

1. Copiá la plantilla:
   ```bash
   mkdir -p .cursor
   cp mcp-configs/cursor-mcp.json .cursor/mcp.json
   ```
2. Sustituí placeholders de env o apuntá a variables del sistema.
3. Settings → MCP → autenticá Atlassian (OAuth).
4. Reiniciá el agente y confirmá tools Atlassian / Xray / Playwright.

### 3.3 Claude Code

1. Copiá `mcp-configs/claude-mcp.json` a `.mcp.json` en la raíz del proyecto
   (o registrá con `claude mcp add` usando los mismos endpoints).
2. Ejemplo CLI:
   ```bash
   claude mcp add --transport http Atlassian https://mcp.atlassian.com/v1/mcp/
   claude mcp add --env XRAY_CLIENT_ID --env XRAY_CLIENT_SECRET \
     Xray -- npx -y @triparc/xray-mcp
   claude mcp add Playwright -- npx -y @playwright/mcp@latest
   ```
3. `claude mcp list` para validar.

## 4. Verificación rápida

Pedile al agente (en cualquier runtime):

1. Listar tools disponibles y confirmar presencia de Atlassian, Xray y Playwright.
2. Leer una historia Jira conocida (Atlassian).
3. Consultar un Test existente por key (Xray).
4. Abrir una URL de smoke con Playwright MCP.

Si falta un pilar, el agente debe guiar este setup antes de continuar
(ver matriz HITL en `AGENTS.md`).

## 5. Separación de responsabilidades

| Necesidad | MCP correcto |
|---|---|
| Issue Jira, comentario, Confluence | Atlassian |
| Crear Test Gherkin/pasos, asociar a Plan/Execution, publicar resultados | Xray |
| Navegar UI, capturar selectores, explorar flujos | Playwright |

No uses Atlassian MCP para asociaciones nativas de Xray (Test Set/Plan ↔ Tests):
esa superficie es GraphQL/REST de Xray y pertenece al pilar Xray. Detalle en
`docs/test-management-xray.md`.
