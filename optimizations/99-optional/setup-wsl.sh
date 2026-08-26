#!/usr/bin/env bash
# ============================================================
# WSL Ubuntu 24.04 setup
# Default Node version: 22 LTS
# Idempotent: safe to run multiple times.
# ============================================================
set -euo pipefail

LEGACY_PYTHON=0
for arg in "$@"; do
    case "$arg" in
        --legacy-python) LEGACY_PYTHON=1 ;;
        *) echo "Unknown argument: $arg" >&2; exit 1 ;;
    esac
done

BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'
STEP_COUNT=13
log() { echo -e "\n${BOLD}[$1/${STEP_COUNT}]${NC} ${DIM}$2${NC}"; }

if [ "$EUID" -eq 0 ]; then
    echo "Run this as a normal user (not root)."
    exit 1
fi

echo "Authenticating sudo (will ask for your password once)..."
sudo -v
( while true; do sudo -n true; sleep 50; done ) &
SUDO_KEEPER=$!
trap "kill ${SUDO_KEEPER} 2>/dev/null || true" EXIT

# --- 1. Passwordless sudo -------------------------------------------------
log 1 "Configuring passwordless sudo"
echo "$USER ALL=(ALL) NOPASSWD:ALL" | sudo tee "/etc/sudoers.d/nopasswd-$USER" >/dev/null
sudo chmod 440 "/etc/sudoers.d/nopasswd-$USER"

# --- 2. Fix WSL interop (Ubuntu 24.04 + systemd-binfmt bug) --------------
log 2 "Fixing WSL interop (binfmt_misc)"
sudo sh -c 'echo ":WSLInterop:M::MZ::/init:PF" > /usr/lib/binfmt.d/WSLInterop.conf'
sudo systemctl unmask systemd-binfmt
sudo systemctl restart systemd-binfmt

# --- 3. /etc/wsl.conf (interop + automount with metadata) ----------------
log 3 "Writing /etc/wsl.conf"
sudo tee /etc/wsl.conf >/dev/null <<'EOF'
[boot]
systemd=true

[automount]
enabled=true
options="metadata,umask=22,fmask=11"

[interop]
enabled=true
appendWindowsPath=true
EOF

# --- 4. .wslconfig (Windows side: VM-wide tuning) ------------------------
log 4 "Creating .wslconfig in %USERPROFILE% (Windows)"
WIN_HOME_RAW="$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r\n' || true)"
if [ -n "$WIN_HOME_RAW" ]; then
    WIN_HOME="$(wslpath -u "$WIN_HOME_RAW")"
    WSLCONFIG_PATH="$WIN_HOME/.wslconfig"
    if [ -f "$WSLCONFIG_PATH" ]; then
        echo "    .wslconfig already exists at $WSLCONFIG_PATH - not overwriting."
        echo "    Delete it manually and rerun this script if you want to replace it."
    else
        cat > "$WSLCONFIG_PATH" <<'EOF'
[wsl2]
localhostForwarding=true
autoMemoryReclaim=gradual
sparseVhd=true
networkingMode=mirrored
dnsTunneling=true
firewall=true
EOF
        echo "    .wslconfig created at $WSLCONFIG_PATH"
    fi
else
    echo "    Could not resolve %USERPROFILE% (interop failed?). Skip this step manually."
fi

# --- 5. Kernel tuning (inotify) ------------------------------------------
log 5 "Raising inotify max_user_watches"
echo 5242881 | sudo tee /proc/sys/fs/inotify/max_user_watches >/dev/null
sudo sysctl -w fs.inotify.max_user_watches=5242881 >/dev/null
sudo sysctl -p >/dev/null || true

# --- 6. Git config (from environment or a gitignored .env) ---------------
log 6 "Configuring git identity"
if [ -f "$(dirname "$0")/.env" ]; then
    # shellcheck disable=SC1090
    . "$(dirname "$0")/.env"
fi
if [ -n "${GIT_USER_NAME:-}" ] && [ -n "${GIT_USER_EMAIL:-}" ]; then
    git config --global "user.name" "$GIT_USER_NAME"
    git config --global "user.email" "$GIT_USER_EMAIL"
    echo "    git identity set: $GIT_USER_NAME <$GIT_USER_EMAIL>"
else
    echo "    GIT_USER_NAME/GIT_USER_EMAIL not set (env or .env) - skipping git identity."
    echo "    Copy .env.example to .env next to this script and fill both in to enable this step."
fi
# Windows-mounted filesystems (/mnt/c, /mnt/f, ...) don't preserve Unix
# permission bits, so git sees every file as "mode changed" without this.
git config --global core.fileMode false

# --- 7. Update + PPAs -----------------------------------------------------
log 7 "Updating APT"
sudo apt update -qq
sudo apt upgrade -y
if [ "$LEGACY_PYTHON" -eq 1 ]; then
    echo "    --legacy-python: adding the deadsnakes PPA for Python 3.8"
    sudo add-apt-repository -y ppa:deadsnakes/ppa
    sudo apt update -qq
fi

# --- 8. Install batch -----------------------------------------------------
log 8 "Installing APT packages (single batch)"
APT_PACKAGES=(
    build-essential unzip
    pipx ripgrep jq curl git
    linux-tools-virtual hwdata usbutils
)
if [ "$LEGACY_PYTHON" -eq 1 ]; then
    APT_PACKAGES+=(python3.8 python3.8-venv python3.8-dev python3.8-distutils)
fi
sudo apt install -y "${APT_PACKAGES[@]}"

# --- 9. Legacy Python 3.8 (opt-in only) -----------------------------------
if [ "$LEGACY_PYTHON" -eq 1 ]; then
    log 9 "Installing pip for Python 3.8 and pointing 'python' at it"
    echo "    NOTE: this repoints the system 'python' command at 3.8, which affects every"
    echo "    tool on this machine that shells out to 'python'. Only meant for reproducing"
    echo "    a Python-3.8-era project; skip this flag on a machine you use for anything else."
    if ! python3.8 -m pip --version >/dev/null 2>&1; then
        curl -sS https://bootstrap.pypa.io/pip/3.8/get-pip.py | python3.8
    else
        echo "    pip already installed for Python 3.8, skipping."
    fi
    sudo update-alternatives --install /usr/bin/python python /usr/bin/python3.8 20
    sudo update-alternatives --set python /usr/bin/python3.8
else
    log 9 "Legacy Python 3.8 (skipped - pass --legacy-python to enable)"
fi

# --- 10. nvm + Node 22 LTS as the default ---------------------------------
log 10 "Installing nvm and Node 22 LTS (default)"
if [ ! -d "$HOME/.nvm" ]; then
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
fi
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1091
. "$NVM_DIR/nvm.sh"
nvm install 22
nvm alias default 22
nvm use default

# --- 11. usbip via update-alternatives -----------------------------------
log 11 "Registering usbip via update-alternatives"
USBIP_BIN="$(ls /usr/lib/linux-tools/*/usbip 2>/dev/null | tail -n1 || true)"
if [ -n "$USBIP_BIN" ]; then
    sudo update-alternatives --install /usr/local/bin/usbip usbip "$USBIP_BIN" 20
else
    echo "    linux-tools/usbip not found, skipping."
fi

# --- 12. pipx + semgrep --------------------------------------------------
log 12 "Installing semgrep via pipx"
pipx ensurepath >/dev/null
if ! pipx list 2>/dev/null | grep -q "semgrep"; then
    pipx install semgrep
else
    echo "    semgrep already installed via pipx, skipping."
fi

# --- 13. Final validation --------------------------------------------------
log 13 "Final validation"
echo
echo "    $(cmd.exe /c 'echo interop-ok' 2>&1 | tr -d '\r' | tail -1)"
echo "    binfmt:  $(cat /proc/sys/fs/binfmt_misc/WSLInterop | head -1)"
echo "    git:     $(git --version)"
echo "    python3: $(python3 --version)"
if [ "$LEGACY_PYTHON" -eq 1 ]; then
    echo "    python3.8: $(python3.8 --version)"
    echo "    python:  $(python --version)"
    echo "    pip 3.8: $(python3.8 -m pip --version 2>&1 | head -1)"
fi
echo "    node:    $(node --version)"
echo "    npm:     $(npm --version)"
echo "    nvm:     $(nvm --version)"
echo "    semgrep: $(semgrep --version 2>&1 | head -1)"
echo "    usbip:   $(usbip version 2>&1 | head -1)"
echo "    ripgrep: $(rg --version | head -1)"
echo "    jq:      $(jq --version)"

echo
echo -e "${BOLD}Setup complete.${NC}"
echo
echo -e "${BOLD}REQUIRED NEXT STEP${NC} - to apply .wslconfig (memory reclaim, mirrored networking, etc.):"
echo "    1. Open PowerShell on Windows"
echo "    2. Run:  wsl --shutdown"
echo "    3. Reopen this WSL terminal"
echo
echo "Until you do that, the VM-level tuning (/etc/wsl.conf + .wslconfig) is not active."
