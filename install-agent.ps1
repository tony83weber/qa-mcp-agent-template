# install-agent.ps1
# ─────────────────────────────────────────────────────────────────────────
# Version para Windows (PowerShell) del instalador plug-and-play de
# QA Architect Agent (asistente de QA Automation + MCP).
#
# Que hace:
#   1. Chequea si GitHub Copilot CLI ya esta instalado.
#   2. Si no, lo instala con winget (o npm como fallback).
#   3. Deja instrucciones claras de los proximos pasos (login, /mcp).
#
# Uso (PowerShell):
#   cd qa-mcp-agent-template
#   .\install-agent.ps1
#
# Si PowerShell bloquea la ejecucion de scripts, corre antes (una sola vez):
#   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
# ─────────────────────────────────────────────────────────────────────────

# Fuerza UTF-8 en la consola para que tildes/ñ/emojis se vean bien (Windows
# PowerShell usa por defecto el codepage ANSI del sistema si no se fija esto).
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
try { chcp 65001 > $null } catch {}

Write-Host "Instalando/verificando GitHub Copilot CLI para QA Architect Agent..." -ForegroundColor Cyan
Write-Host ""

$copilotInstalado = Get-Command copilot -ErrorAction SilentlyContinue

if ($copilotInstalado) {
    $version = & copilot --version 2>$null
    Write-Host "Copilot CLI ya esta instalado ($version)." -ForegroundColor Green
} else {
    Write-Host "Copilot CLI no esta instalado. Instalando..." -ForegroundColor Yellow

    $winget = Get-Command winget -ErrorAction SilentlyContinue
    $npm = Get-Command npm -ErrorAction SilentlyContinue

    if ($winget) {
        Write-Host "-> Instalando con winget..."
        winget install GitHub.Copilot
    } elseif ($npm) {
        Write-Host "-> Instalando con npm..."
        npm install -g @github/copilot
    } else {
        Write-Host "No pude detectar winget ni npm en este sistema." -ForegroundColor Red
        Write-Host "   Instalalo manualmente siguiendo:"
        Write-Host "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
        exit 1
    }

    $copilotInstalado = Get-Command copilot -ErrorAction SilentlyContinue
    if ($copilotInstalado) {
        Write-Host "Copilot CLI instalado correctamente." -ForegroundColor Green
    } else {
        Write-Host "La instalacion no termino de funcionar. Revisa los logs de arriba o instalalo manualmente:" -ForegroundColor Red
        Write-Host "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
        Write-Host "   (Puede que necesites abrir una terminal nueva para que el PATH se actualice)."
        exit 1
    }
}

Write-Host ""
Write-Host "Listo! Proximos pasos:" -ForegroundColor Green
Write-Host "  1. Corre:  copilot"
Write-Host "  2. Si te pide login, usa el comando /login y sigue las instrucciones."
Write-Host "  3. Registra los MCPs necesarios con el comando /mcp (Atlassian y Playwright)."
Write-Host "     (Si te olvidas de este paso, QA Architect Agent te lo va a recordar apenas le pidas algo de Jira)."
Write-Host "  4. Empieza a trabajar: contale una historia de Jira y listo."
Write-Host ""
Write-Host "Mas detalle en docs/setup.md"
Write-Host "Tambien podes usar este repo en Cursor o Claude Code (ver docs/setup.md)."
