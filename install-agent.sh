#!/usr/bin/env bash
# install-agent.sh
# ─────────────────────────────────────────────────────────────────────────
# macOS/Linux installer for QA Architect Agent.
#
# 1. Ensures GitHub Copilot CLI is available (brew → official script → npm).
# 2. Prints next steps: login, three MCP pillars, mcp-configs/.
#
# Usage:
#   cd qa-mcp-agent-template
#   bash install-agent.sh
# ─────────────────────────────────────────────────────────────────────────

set -e

verde() { printf "\033[0;32m%s\033[0m\n" "$1"; }
amarillo() { printf "\033[0;33m%s\033[0m\n" "$1"; }
rojo() { printf "\033[0;31m%s\033[0m\n" "$1"; }

echo "Verificando GitHub Copilot CLI para QA Architect Agent..."
echo

if command -v copilot >/dev/null 2>&1; then
  verde "Copilot CLI ya instalado ($(copilot --version 2>/dev/null || echo 'versión desconocida'))."
else
  amarillo "Copilot CLI no encontrado. Instalando..."

  OS="$(uname -s)"

  if [ "$OS" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
    echo "→ Homebrew (macOS)..."
    brew install --cask copilot-cli
  elif [ "$OS" = "Linux" ] || [ "$OS" = "Darwin" ]; then
    echo "→ Script oficial (curl)..."
    curl -fsSL https://gh.io/copilot-install | bash
  elif command -v npm >/dev/null 2>&1; then
    echo "→ npm..."
    npm install -g @github/copilot
  else
    rojo "No hay método de instalación automática disponible."
    echo "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
    exit 1
  fi

  if command -v copilot >/dev/null 2>&1; then
    verde "Copilot CLI instalado."
  else
    rojo "Instalación incompleta. Abrí una terminal nueva o instalá manualmente:"
    echo "   https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli"
    exit 1
  fi
fi

echo
verde "Listo. Próximos pasos:"
echo "  1. Abrí una terminal nueva y ejecutá:  copilot"
echo "  2. Login: /login"
echo "  3. Registrá los tres pilares MCP con /mcp:"
echo "       - Atlassian  (HTTP  https://mcp.atlassian.com/v1/mcp/)"
echo "       - Xray       (stdio npx -y @triparc/xray-mcp + XRAY_CLIENT_ID/SECRET)"
echo "       - Playwright (stdio npx -y @playwright/mcp@latest)"
echo "  4. Cursor/Claude: copiá mcp-configs/cursor-mcp.json o claude-mcp.json"
echo "  5. Credenciales: cp config/credentials.env.example config/credentials.env"
echo
echo "Detalle: docs/setup.md  |  Router del agente: AGENTS.md"
