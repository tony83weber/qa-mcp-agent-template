# install-agent.ps1
# ─────────────────────────────────────────────────────────────────────────
# Windows (PowerShell) installer for QA Architect Agent.
#
# 1. Ensures GitHub Copilot CLI is available (winget → npm fallback).
# 2. Prints next steps: login, three MCP pillars, mcp-configs/.
#
# Usage:
#   cd qa-mcp-agent-template
#   .\install-agent.ps1
#
# If script execution is blocked (once):
#   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
# ─────────────────────────────────────────────────────────────────────────

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
try { chcp 65001 > $null } catch {}

Write-Host "Verificando GitHub Copilot CLI para QA Architect Agent..." -ForegroundColor Cyan
Write-Host ""

$copilotInstalado = Get-Command copilot -ErrorAction SilentlyContinue

if ($copilotInstalado) {
    $version = & copilot --version 2>$null
    Write-Host "Copilot CLI ya instalado ($version)." -ForegroundColor Green
} else {
    Write-Host "Copilot CLI no encontrado. Instalando..." -ForegroundColor Yellow

    $winget = Get-Command winget -ErrorAction SilentlyContinue
    $npm = Get-Command npm -ErrorAction SilentlyContinue

    if ($winget) {
        Write-Host "-> winget install GitHub.Copilot"
        winget install GitHub.Copilot
    } elseif ($npm) {
        Write-Host "-> npm install -g @github/copilot"
        npm install -g @github/copilot
    } else {
        Write-Host "No se detecto winget ni npm." -ForegroundColor Red
        Write-Host "   Instala manualmente:"
        Write-Host "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
        exit 1
    }

    $copilotInstalado = Get-Command copilot -ErrorAction SilentlyContinue
    if ($copilotInstalado) {
        Write-Host "Copilot CLI instalado." -ForegroundColor Green
    } else {
        Write-Host "Instalacion incompleta. Abre una terminal nueva o instala manualmente:" -ForegroundColor Red
        Write-Host "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
        exit 1
    }
}

Write-Host ""
Write-Host "Listo. Proximos pasos:" -ForegroundColor Green
Write-Host "  1. Abre una terminal nueva y ejecuta:  copilot"
Write-Host "  2. Login: /login"
Write-Host "  3. Registra los tres pilares MCP con /mcp:"
Write-Host "       - Atlassian  (HTTP  https://mcp.atlassian.com/v1/mcp/)"
Write-Host "       - Xray       (stdio npx -y @triparc/xray-mcp + XRAY_CLIENT_ID/SECRET)"
Write-Host "       - Playwright (stdio npx -y @playwright/mcp@latest)"
Write-Host "  4. Cursor/Claude: copia mcp-configs/cursor-mcp.json o claude-mcp.json"
Write-Host "  5. Credenciales: cp config/credentials.env.example config/credentials.env"
Write-Host ""
Write-Host "Detalle: docs/setup.md  |  Router del agente: AGENTS.md"
