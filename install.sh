#!/usr/bin/env bash
# ============================================================
# OptimAI CLI Node — True 1-Click Installer for Ubuntu
# Works on fresh VPS — auto installs Docker + dependencies
# Repo: github.com/newbienodes/optimai-node-cli
# Usage: curl -fsSL https://raw.githubusercontent.com/newbienodes/optimai-node-cli/main/install.sh | bash
# ============================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'
YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'

log()  { echo -e "${CYAN}[INFO]${NC} $1"; }
ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[ERR]${NC} $1"; }

BIN_URL="https://cli-node.optimai.network/optimai_cli_ubuntu"
BIN_PATH="/usr/local/bin/optimai-cli"

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     OptimAI CLI Node — Fresh VPS Install     ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════╝${NC}"
echo ""

# ---- Root check ----
if [ "$(id -u)" -eq 0 ]; then
    warn "Running as root — user config akan dipasang ke /root/"
    INSTALL_USER="root"
    INSTALL_HOME="/root"
else
    INSTALL_USER="$USER"
    INSTALL_HOME="$HOME"
fi

# ============================================================
# 1. System deps
# ============================================================
log "Updating apt & installing dependencies..."
sudo apt-get update -qq >/dev/null 2>&1
sudo apt-get install -y -qq curl screen ca-certificates >/dev/null 2>&1
ok "System packages ready"

# ============================================================
# 2. Docker (fresh VPS won't have it)
# ============================================================
log "Checking Docker..."
if ! command -v docker &>/dev/null; then
    log "Docker not found — installing..."
    curl -fsSL https://get.docker.com | sudo sh >/dev/null 2>&1
    sudo systemctl enable docker >/dev/null 2>&1
    sudo systemctl start docker
    ok "Docker installed"

    # Add user to docker group so non-root can run docker
    if [ "$INSTALL_USER" != "root" ]; then
        sudo usermod -aG docker "$INSTALL_USER"
        warn "User '$INSTALL_USER' added to docker group — log out & back in for it to take effect"
        warn "For now, script will use 'sudo docker'"
        DOCKER_CMD="sudo docker"
    else
        DOCKER_CMD="docker"
    fi
else
    # Already have docker binary
    if docker info --format '{{.ServerVersion}}' &>/dev/null 2>&1; then
        ok "Docker $(docker --version | cut -d' ' -f3 | tr -d ',') running"
        DOCKER_CMD="docker"
    elif sudo docker info --format '{{.ServerVersion}}' &>/dev/null 2>&1; then
        ok "Docker $(sudo docker --version | cut -d' ' -f3 | tr -d ',') running (via sudo)"
        DOCKER_CMD="sudo docker"
    else
        log "Docker daemon not running — starting..."
        sudo systemctl start docker
        sleep 2
        DOCKER_CMD="sudo docker"
        ok "Docker started"
    fi
fi

# ============================================================
# 3. RAM check (node needs 4GB)
# ============================================================
TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
if [ "$TOTAL_RAM" -lt 4000 ]; then
    warn "RAM: ${TOTAL_RAM}MB — below 4GB recommended. Node may OOM."
else
    ok "RAM: ${TOTAL_RAM}MB"
fi

# ============================================================
# 4. Download & install OptimAI CLI
# ============================================================
log "Downloading OptimAI CLI Node..."
curl -fsSL "$BIN_URL" -o /tmp/optimai-cli
chmod +x /tmp/optimai-cli
sudo mv /tmp/optimai-cli "$BIN_PATH"
ok "Installed: $BIN_PATH"

VERSION=$("$BIN_PATH" --version 2>&1 | head -1)
ok "$VERSION"

# ============================================================
# 5. Create systemd service (auto-start on boot)
# ============================================================
log "Setting up systemd service for auto-start..."

sudo tee /etc/systemd/system/optimai-node.service >/dev/null <<'SERVICEEOF'
[Unit]
Description=OptimAI CLI Node
After=docker.service network-online.target
Requires=docker.service

[Service]
Type=simple
ExecStart=/usr/local/bin/optimai-cli node start
Restart=on-failure
RestartSec=30
User=root

[Install]
WantedBy=multi-user.target
SERVICEEOF

sudo systemctl daemon-reload
ok "Service created: optimai-node.service"
warn "Service will start working AFTER you login (optimai-cli auth login)"

# ============================================================
# Done
# ============================================================
echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          Install complete!                    ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  ${YELLOW}1. REGISTER & LOGIN${NC}"
echo -e "     Buat akun dulu: ${CYAN}https://node.optimai.network${NC}"
echo -e "     Lalu:"
echo -e "     ${CYAN}optimai-cli auth login --legacy${NC}"
echo ""
echo -e "  ${YELLOW}2. TEST RUN${NC}"
echo -e "     ${CYAN}optimai-cli node start${NC}"
echo -e "     ${CYAN}optimai-cli node status${NC}"
echo -e "     ${CYAN}optimai-cli rewards balance${NC}"
echo ""
echo -e "  ${YELLOW}3. ENABLE AUTO-START (after login)${NC}"
echo -e "     ${CYAN}sudo systemctl enable --now optimai-node${NC}"
echo -e "     ${CYAN}sudo journalctl -u optimai-node -f${NC}"
echo ""
if [ "$INSTALL_USER" != "root" ] && groups "$INSTALL_USER" 2>/dev/null | grep -qv docker; then
echo -e "  ${YELLOW}⚠  Docker group:${NC} logout & login ulang biar ${CYAN}docker${NC} tanpa sudo"
echo ""
fi
