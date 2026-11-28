# MCP config templates

Plantillas declarativas de los tres pilares: **Atlassian**, **Xray**, **Playwright**.

| Archivo | Destino |
|---|---|
| `cursor-mcp.json` | `.cursor/mcp.json` (proyecto) o config global de Cursor |
| `claude-mcp.json` | `.mcp.json` en la raíz del proyecto (Claude Code) |

## Uso

1. Exportá `XRAY_CLIENT_ID` y `XRAY_CLIENT_SECRET` (ver `config/credentials.env.example`).
2. Copiá la plantilla al path del runtime.
3. Completá OAuth de Atlassian cuando el cliente lo solicite.
4. Detalle paso a paso: `docs/setup.md`.

Si tu organización tiene acceso al **Xray MCP oficial** (closed beta de GetXray),
reemplazá el bloque `Xray` por el endpoint HTTP que te provean y eliminá las
variables de `@triparc/xray-mcp`.
