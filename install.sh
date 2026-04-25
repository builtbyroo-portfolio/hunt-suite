#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════╗
# ║  install.sh — Hunt Suite cross-platform installer            ║
# ║  Installs deps for all 7 tools: hunt, access, social, api,  ║
# ║  cache, cloud, cve — plus shared lib.sh and scripts/         ║
# ╚══════════════════════════════════════════════════════════════╝

set -euo pipefail

BANNER="
  ██╗  ██╗██╗   ██╗███╗   ██╗████████╗
  ██║  ██║██║   ██║████╗  ██║╚══██╔══╝
  ███████║██║   ██║██╔██╗ ██║   ██║
  ██╔══██║██║   ██║██║╚██╗██║   ██║
  ██║  ██║╚██████╔╝██║ ╚████║   ██║
  ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝   ╚═╝
  Bug Bounty Suite — install.sh
"
echo "$BANNER"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
log()  { echo -e "${GREEN}[+]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
err()  { echo -e "${RED}[✗]${NC} $*"; }
info() { echo -e "${CYAN}[*]${NC} $*"; }

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
INSTALL_DIR="/usr/local/share/hunt-suite"

# ── Go tool installer (shared by all package manager paths) ────
install_go_tools() {
    if ! command -v go &>/dev/null; then
        warn "Go not found — skipping Go tool installation"
        return
    fi
    export GOPATH="${HOME}/go"
    export PATH="${PATH}:${GOPATH}/bin"
    info "Installing Go-based tools..."
    go install github.com/projectdiscovery/httpx/cmd/httpx@latest         2>/dev/null || true
    go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest    2>/dev/null || true
    go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest 2>/dev/null || true
    go install github.com/projectdiscovery/katana/cmd/katana@latest       2>/dev/null || true
    go install github.com/hahwul/dalfox/v2@latest                         2>/dev/null || true
    go install github.com/lc/gau/v2/cmd/gau@latest                        2>/dev/null || true
    go install github.com/trufflesecurity/trufflehog/v3@latest             2>/dev/null || true
    go install github.com/OJ/gobuster/v3@latest                           2>/dev/null || true
    go install github.com/tomnomnom/waybackurls@latest                    2>/dev/null || true
    log "Go tools installed to ${GOPATH}/bin — ensure it is in your PATH"
}

# ── Detect package manager and install ─────────────────────────
if command -v apt-get &>/dev/null; then
    info "Detected: apt (Debian/Ubuntu)"
    sudo apt-get update -qq
    # Required
    sudo apt-get install -y curl dnsutils nmap jq git python3 python3-pip golang 2>/dev/null || true
    # Optional
    sudo apt-get install -y ffuf sqlmap hydra whatweb wafw00f gobuster feroxbuster 2>/dev/null || true
    install_go_tools

elif command -v pacman &>/dev/null; then
    info "Detected: pacman (Arch/BlackArch)"
    # Required
    sudo pacman -Sy --noconfirm curl bind nmap jq git python go 2>/dev/null || true
    # Optional — many available directly from BlackArch repos
    sudo pacman -Sy --noconfirm httpx nuclei subfinder katana dalfox ffuf sqlmap hydra \
        whatweb wafw00f gobuster feroxbuster gau trufflehog 2>/dev/null || true
    install_go_tools

elif command -v dnf &>/dev/null; then
    info "Detected: dnf (Fedora/RHEL)"
    sudo dnf install -y curl bind-utils nmap jq git python3 golang 2>/dev/null || true
    sudo dnf install -y sqlmap hydra 2>/dev/null || true
    install_go_tools

elif command -v brew &>/dev/null; then
    info "Detected: brew (macOS)"
    brew install curl nmap jq git python3 go bash coreutils 2>/dev/null || true
    brew tap projectdiscovery/tap 2>/dev/null || true
    brew install httpx nuclei subfinder katana dalfox 2>/dev/null || true
    brew install ffuf sqlmap whatweb 2>/dev/null || true
    install_go_tools

else
    err "No supported package manager found (apt, pacman, dnf, brew)."
    echo "Install required tools manually: curl dig nmap jq git python3 go"
    echo "Optional: httpx nuclei subfinder katana dalfox ffuf sqlmap hydra whatweb wafw00f gobuster"
    echo "Then re-run this script."
    exit 1
fi

# ── Install suite scripts to system path ───────────────────────
info "Installing hunt-suite to ${INSTALL_DIR}..."
sudo mkdir -p "$INSTALL_DIR"
sudo cp -r "$SCRIPT_DIR/." "$INSTALL_DIR/"

for tool in hunt access social api cache cloud cve; do
    if [ -f "${INSTALL_DIR}/${tool}.sh" ]; then
        sudo chmod +x "${INSTALL_DIR}/${tool}.sh"
        sudo ln -sf "${INSTALL_DIR}/${tool}.sh" "/usr/local/bin/${tool}"
        log "  Linked: ${tool} -> /usr/local/bin/${tool}"
    else
        warn "  Not found: ${tool}.sh — skipping symlink"
    fi
done

if [ -d "${INSTALL_DIR}/scripts" ]; then
    sudo chmod +x "${INSTALL_DIR}/scripts/"*.sh 2>/dev/null || true
    log "  scripts/ permissions set"
fi

# ── PATH reminder for Go tools ──────────────────────────────────
GOPATH="${HOME}/go"
if [[ ":$PATH:" != *":${GOPATH}/bin:"* ]]; then
    warn "Go tools are in ${GOPATH}/bin — add to your shell profile:"
    echo "    export PATH=\"\${PATH}:${GOPATH}/bin\""
fi

echo ""
log "Hunt Suite installed successfully."
echo ""
echo "  Available commands:  hunt  access  social  api  cache  cloud  cve"
echo ""
echo "  Quick start:"
echo "    hunt   --target \"Acme Corp\" --domains scope.txt --platform bugcrowd"
echo "    access --target \"Acme Corp\" --domains scope.txt --platform bugcrowd"
echo "    social --target \"Acme Corp\" --domains scope.txt --platform bugcrowd"
echo "    api    --target \"Acme Corp\" --domains scope.txt --platform bugcrowd"
echo "    cache  --target \"Acme Corp\" --domains scope.txt --platform bugcrowd"
echo "    cloud  --target \"Acme Corp\" --domains scope.txt --platform bugcrowd --keyword acme"
echo "    cve    --target \"Acme Corp\" --domains scope.txt --platform bugcrowd"
echo ""
echo "  Resume an interrupted run:"
echo "    hunt --resume ./hunts/Acme_Corp_20260424_120000"
echo ""
