#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# OptimAI CLI Node — 1-Click Installer for Ubuntu Linux
# Repo: github.com/OptimaiNetwork/OptimAI-CLI-Node
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log()  { echo -e "${CYAN}[INFO]${NC} $1"; }
ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[ERR]${NC} $1"; }

BIN_URL="https://cli-node.optimai.network/optimai_cli_ubuntu"
BIN_PATH="/usr/local/bin/optimai-cli"

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     OptimAI CLI Node — Quick Install     ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════╝${NC}"
echo ""

# ---- Check Docker ----
log "Checking Docker..."
if ! command -v docker &>/dev/null; then
    err "Docker not found!"
    echo "  Install Docker first:"
    echo "  curl -fsSL https://get.docker.com | sudo sh"
    echo "  sudo usermod -aG docker $USER && newgrp docker"
    exit 1
fi

if ! docker info --format '{{.ServerVersion}}' &>/dev/null; then
    err "Docker daemon not running!"
    echo "  sudo systemctl start docker"
    exit 1
fi
ok "Docker $(docker --version | cut -d' ' -f3 | tr -d ',')"

# ---- Check RAM ----
TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
if [ "$TOTAL_RAM" -lt 4000 ]; then
    warn "RAM: ${TOTAL_RAM}MB (recommended: 4096MB+) — node may struggle or OOM"
else
    ok "RAM: ${TOTAL_RAM}MB"
fi

# ---- Download CLI ----
log "Downloading OptimAI CLI Node..."
curl -fsSL "$BIN_URL" -o /tmp/optimai-cli
chmod +x /tmp/optimai-cli
sudo mv /tmp/optimai-cli "$BIN_PATH"
ok "Installed: $BIN_PATH"

# ---- Version ----
VERSION=$("$BIN_PATH" --version 2>&1 | head -1)
ok "$VERSION"

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          Install complete!               ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
echo ""
echo -e "Next steps:"
echo ""
echo -e "  ${YELLOW}1. Login${NC}"
echo -e "     ${CYAN}optimai-cli auth login${NC}"
echo -e "     # or email/password:"
echo -e "     ${CYAN}optimai-cli auth login --legacy${NC}"
echo ""
echo -e "  ${YELLOW}2. Start node${NC}"
echo -e "     ${CYAN}screen -S optimai${NC}"
echo -e "     ${CYAN}optimai-cli node start${NC}"
echo -e "     # Ctrl+A then D to detach"
echo ""
echo -e "  ${YELLOW}3. Monitor${NC}"
echo -e "     ${CYAN}optimai-cli node status${NC}"
echo -e "     ${CYAN}optimai-cli rewards balance${NC}"
echo ""
echo -e "  ${YELLOW}4. Update${NC}"
echo -e "     ${CYAN}optimai-cli update${NC}"
echo ""
echo -e "  ${YELLOW}Account:${NC} https://node.optimai.network"
echo -e "  ${YELLOW}Docs:${NC}    https://docs.optimai.network"
echo ""
