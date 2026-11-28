#!/usr/bin/env bash
# install-agent.sh
# ─────────────────────────────────────────────────────────────────────────
# Script "plug and play" para dejar todo listo y empezar a usar
# QA Architect Agent (asistente de QA Automation + MCP) en una PC nueva.
#
# Qué hace:
#   1. Chequea si GitHub Copilot CLI ya está instalado.
#   2. Si no, lo instala con el método más apropiado para tu sistema
#      (Homebrew en macOS, script oficial en Linux, npm como fallback).
#   3. Te deja instrucciones claras de los próximos pasos (login, /mcp).
#
# Uso:
#   cd qa-mcp-agent-template
#   bash install-agent.sh
# ─────────────────────────────────────────────────────────────────────────

set -e

verde() { printf "\033[0;32m%s\033[0m\n" "$1"; }
amarillo() { printf "\033[0;33m%s\033[0m\n" "$1"; }
rojo() { printf "\033[0;31m%s\033[0m\n" "$1"; }

echo "Instalando/verificando GitHub Copilot CLI para QA Architect Agent..."
echo

if command -v copilot >/dev/null 2>&1; then
  verde "Copilot CLI ya está instalado ($(copilot --version 2>/dev/null || echo 'versión desconocida'))."
else
  amarillo "Copilot CLI no está instalado. Instalando..."

  OS="$(uname -s)"

  if [ "$OS" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
    echo "→ Instalando con Homebrew (macOS)..."
    brew install --cask copilot-cli
  elif [ "$OS" = "Linux" ] || [ "$OS" = "Darwin" ]; then
    echo "→ Instalando con el script oficial (curl)..."
    curl -fsSL https://gh.io/copilot-install | bash
  elif command -v npm >/dev/null 2>&1; then
    echo "→ Instalando con npm..."
    npm install -g @github/copilot
  else
    rojo "No pude detectar un método de instalación automático para tu sistema."
    echo "   Instalalo manualmente siguiendo:"
    echo "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
    exit 1
  fi

  if command -v copilot >/dev/null 2>&1; then
    verde "Copilot CLI instalado correctamente."
  else
    rojo "La instalación no terminó de funcionar. Revisá los logs de arriba o instalalo manualmente:"
    echo "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
    exit 1
  fi
fi

echo
verde "¡Listo! Próximos pasos:"
echo "  1. Corré:  copilot"
echo "  2. Si te pide login, usá el comando /login y seguí las instrucciones."
echo "  3. Registrá los MCPs necesarios con el comando /mcp (Atlassian y Playwright)."
echo "     (Si te olvidás de este paso, QA Architect Agent te lo va a recordar apenas le pidas algo de Jira)."
echo "  4. Empezá a trabajar: contale una historia de Jira y listo."
echo
echo "Más detalle en docs/setup.md"
echo "También podés usar este repo en Cursor o Claude Code (ver docs/setup.md)."
