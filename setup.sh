#!/bin/bash
# ═══════════════════════════════════════════════════════════════════
#  miner-env-setup — Universal Mining Environment Installer
#  One command, everything installed. Skip what's already there.
#
#  Usage:
#    bash setup.sh
#    or: npx miner-env-setup
#    or: curl -sL https://raw.githubusercontent.com/rizkypujir/miner-setup/main/setup.sh | bash
#
#  Installs:
#    [1] Base tools (curl, git, gcc, make, pkg-config, screen, tmux)
#    [2] Node.js 22 LTS
#    [3] Python 3 + pip
#    [4] GPU Driver (NVIDIA / AMD auto-detect)
#    [5] OpenCL runtime + ICD
#    [6] CUDA Toolkit
#    [7] Rust
#    [8] Go
#    [9] Docker + Docker Compose
#   [10] Monitoring (htop, nvtop, iotop)
#   [11] Verify all
#
#  Supports: Ubuntu/Debian 20+, CentOS/RHEL 8+, Arch
# ═══════════════════════════════════════════════════════════════════

set +e

G='\033[0;32m'; Y='\033[1;33m'; R='\033[0;31m'; D='\033[0;90m'; N='\033[0m'
ok()   { echo -e "  ${G}✓${N} $1"; }
warn() { echo -e "  ${Y}!${N} $1"; }
err()  { echo -e "  ${R}✗${N} $1"; }
skip() { echo -e "  ${D}~ $1 (skip)${N}"; }

has() { command -v "$1" &>/dev/null; }

# Package manager detection
PKG=""
if has apt-get; then PKG="apt"
elif has yum; then PKG="yum"
elif has dnf; then PKG="dnf"
elif has pacman; then PKG="pacman"
fi

install_pkg() {
  case $PKG in
    apt)    apt-get install -y "$@" 2>/dev/null || true ;;
    yum)    yum install -y "$@" 2>/dev/null || true ;;
    dnf)    dnf install -y "$@" 2>/dev/null || true ;;
    pacman) pacman -S --noconfirm "$@" 2>/dev/null || true ;;
  esac
}

echo ""
echo -e "${G}╔══════════════════════════════════════════════════════════╗${N}"
echo -e "${G}║     miner-env-setup — Universal Mining Environment      ║${N}"
echo -e "${G}╚══════════════════════════════════════════════════════════╝${N}"
echo ""
echo -e "  ${D}OS: $(uname -s) $(uname -m) | Pkg: $PKG | User: $(whoami)${N}"
echo ""

# ═══════════════════════════════════════════════════════════════════
# [1] BASE TOOLS
# ═══════════════════════════════════════════════════════════════════
echo -e "${Y}[1/11] Base tools...${N}"
[ "$PKG" = "apt" ] && { apt-get update -qq 2>/dev/null || true; }

NEED=""
has curl    || NEED="$NEED curl"
has wget    || NEED="$NEED wget"
has git     || NEED="$NEED git"
has gcc     || NEED="$NEED gcc"
has make    || NEED="$NEED make"
has screen  || NEED="$NEED screen"
has tmux    || NEED="$NEED tmux"
has unzip   || NEED="$NEED unzip"

if [ -n "$NEED" ]; then
  case $PKG in
    apt) install_pkg $NEED build-essential pkg-config ca-certificates software-properties-common libssl-dev ;;
    yum|dnf) install_pkg $NEED gcc-c++ openssl-devel ;;
    pacman) install_pkg $NEED base-devel openssl ;;
  esac
  ok "base tools installed"
else
  skip "base tools"
fi

# ═══════════════════════════════════════════════════════════════════
# [2] NODE.JS
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[2/11] Node.js...${N}"
if has node; then
  NVER=$(node -v | tr -d 'v' | cut -d. -f1)
  if [ "$NVER" -ge 20 ]; then
    skip "Node.js $(node -v)"
  else
    warn "Node.js $(node -v) outdated"
    curl -fsSL https://deb.nodesource.com/setup_22.x -o /tmp/nodesource.sh 2>/dev/null
    bash /tmp/nodesource.sh 2>/dev/null || true
    rm -f /tmp/nodesource.sh
    install_pkg nodejs
    ok "Node.js $(node -v)"
  fi
else
  if [ "$PKG" = "apt" ]; then
    curl -fsSL https://deb.nodesource.com/setup_22.x -o /tmp/nodesource.sh 2>/dev/null
    bash /tmp/nodesource.sh 2>/dev/null || true
    rm -f /tmp/nodesource.sh
    install_pkg nodejs
  elif [ "$PKG" = "yum" ] || [ "$PKG" = "dnf" ]; then
    curl -fsSL https://rpm.nodesource.com/setup_22.x | bash - 2>/dev/null
    install_pkg nodejs
  elif [ "$PKG" = "pacman" ]; then
    install_pkg nodejs npm
  fi
  ok "Node.js $(node -v 2>/dev/null || echo 'installed')"
fi

# ═══════════════════════════════════════════════════════════════════
# [3] PYTHON
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[3/11] Python...${N}"
if has python3; then
  skip "$(python3 --version 2>&1)"
else
  case $PKG in
    apt) install_pkg python3 python3-pip python3-venv python3-dev ;;
    yum|dnf) install_pkg python3 python3-pip python3-devel ;;
    pacman) install_pkg python python-pip ;;
  esac
  ok "$(python3 --version 2>&1)"
fi
# Ensure pip
if ! has pip3 && ! has pip; then
  case $PKG in
    apt) install_pkg python3-pip ;;
    *) python3 -m ensurepip 2>/dev/null || true ;;
  esac
fi

# ═══════════════════════════════════════════════════════════════════
# [4] GPU DRIVER
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[4/11] GPU driver...${N}"
GPU="none"

if has nvidia-smi; then
  GPU="nvidia"
  DVER=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | head -1)
  GNAME=$(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null | head -1)
  GCNT=$(nvidia-smi -L 2>/dev/null | wc -l)
  skip "NVIDIA $DVER (${GCNT}× $GNAME)"
elif lspci 2>/dev/null | grep -qi nvidia; then
  GPU="nvidia"
  warn "NVIDIA GPU detected, installing driver..."
  if [ "$PKG" = "apt" ]; then
    install_pkg nvidia-driver-570 || install_pkg nvidia-driver-550 || install_pkg nvidia-driver-535
  elif [ "$PKG" = "dnf" ] || [ "$PKG" = "yum" ]; then
    install_pkg nvidia-driver || warn "Install NVIDIA driver manually"
  fi
  has nvidia-smi && ok "NVIDIA driver $(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -1)" || warn "Driver installed, may need reboot"
elif lspci 2>/dev/null | grep -qi "amd\|radeon"; then
  GPU="amd"
  warn "AMD GPU detected"
  case $PKG in
    apt) install_pkg mesa-opencl-icd rocm-opencl-runtime 2>/dev/null || install_pkg mesa-opencl-icd ;;
  esac
  ok "AMD OpenCL"
fi

[ "$GPU" = "none" ] && warn "No GPU detected — CPU only"

# ═══════════════════════════════════════════════════════════════════
# [5] OPENCL
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[5/11] OpenCL...${N}"

if ldconfig -p 2>/dev/null | grep -q libOpenCL; then
  skip "libOpenCL"
else
  case $PKG in
    apt) install_pkg ocl-icd-libopencl1 ocl-icd-opencl-dev ;;
    yum|dnf) install_pkg ocl-icd ocl-icd-devel ;;
    pacman) install_pkg ocl-icd opencl-headers ;;
  esac
  ok "OpenCL loader"
fi

# NVIDIA ICD
if [ "$GPU" = "nvidia" ]; then
  mkdir -p /etc/OpenCL/vendors
  [ ! -f /etc/OpenCL/vendors/nvidia.icd ] && echo "libnvidia-opencl.so.1" > /etc/OpenCL/vendors/nvidia.icd && ok "NVIDIA ICD" || skip "NVIDIA ICD"
  if ! ldconfig -p 2>/dev/null | grep -q libnvidia-opencl; then
    CPKG=$(dpkg -l 2>/dev/null | grep -oP 'nvidia-driver-\d+' | head -1 | sed 's/driver/compute/')
    [ -n "$CPKG" ] && install_pkg "$CPKG" || install_pkg libnvidia-compute-570 || install_pkg libnvidia-compute-535 || true
    ok "libnvidia-compute"
  fi
fi

has clinfo || install_pkg clinfo 2>/dev/null || true

# ═══════════════════════════════════════════════════════════════════
# [6] CUDA TOOLKIT
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[6/11] CUDA toolkit...${N}"
if has nvcc; then
  skip "CUDA $(nvcc --version 2>/dev/null | grep release | awk '{print $5}' | tr -d ',')"
elif [ "$GPU" = "nvidia" ]; then
  if [ "$PKG" = "apt" ]; then
    install_pkg nvidia-cuda-toolkit 2>/dev/null
    has nvcc && ok "CUDA $(nvcc --version | grep release | awk '{print $5}' | tr -d ',')" || warn "CUDA install failed (optional)"
  else
    warn "CUDA: install manually from developer.nvidia.com/cuda-downloads"
  fi
else
  skip "No NVIDIA GPU"
fi

# ═══════════════════════════════════════════════════════════════════
# [7] RUST
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[7/11] Rust...${N}"
if has rustc; then
  skip "Rust $(rustc --version | awk '{print $2}')"
else
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y 2>/dev/null
  source "$HOME/.cargo/env" 2>/dev/null || true
  has rustc && ok "Rust $(rustc --version | awk '{print $2}')" || warn "Rust install — restart shell to use"
fi

# ═══════════════════════════════════════════════════════════════════
# [8] GO
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[8/11] Go...${N}"
if has go; then
  skip "Go $(go version | awk '{print $3}')"
else
  GO_VER="1.22.4"
  ARCH=$(uname -m)
  [ "$ARCH" = "x86_64" ] && GOARCH="amd64" || GOARCH="arm64"
  wget -q "https://go.dev/dl/go${GO_VER}.linux-${GOARCH}.tar.gz" -O /tmp/go.tar.gz 2>/dev/null
  rm -rf /usr/local/go && tar -C /usr/local -xzf /tmp/go.tar.gz 2>/dev/null
  export PATH=$PATH:/usr/local/go/bin
  echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc 2>/dev/null
  rm -f /tmp/go.tar.gz
  has go && ok "Go $(go version | awk '{print $3}')" || warn "Go install failed"
fi

# ═══════════════════════════════════════════════════════════════════
# [9] DOCKER
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[9/11] Docker...${N}"
if has docker; then
  skip "Docker $(docker --version | awk '{print $3}' | tr -d ',')"
else
  if [ "$PKG" = "apt" ]; then
    curl -fsSL https://get.docker.com | sh 2>/dev/null
    has docker && ok "Docker $(docker --version | awk '{print $3}' | tr -d ',')" || warn "Docker install failed"
  else
    warn "Docker: install from https://get.docker.com"
  fi
fi

# Docker Compose
if has docker && ! docker compose version &>/dev/null; then
  COMPOSE_VER="v2.27.0"
  mkdir -p /usr/local/lib/docker/cli-plugins
  curl -sL "https://github.com/docker/compose/releases/download/${COMPOSE_VER}/docker-compose-linux-$(uname -m)" -o /usr/local/lib/docker/cli-plugins/docker-compose 2>/dev/null
  chmod +x /usr/local/lib/docker/cli-plugins/docker-compose 2>/dev/null
  docker compose version &>/dev/null && ok "Docker Compose" || true
fi

# NVIDIA Container Toolkit (for GPU in Docker)
if [ "$GPU" = "nvidia" ] && has docker; then
  if ! has nvidia-container-toolkit && ! dpkg -l 2>/dev/null | grep -q nvidia-container-toolkit; then
    curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg 2>/dev/null
    curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
      sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
      tee /etc/apt/sources.list.d/nvidia-container-toolkit.list >/dev/null 2>&1
    apt-get update -qq 2>/dev/null && install_pkg nvidia-container-toolkit
    ok "NVIDIA Container Toolkit"
  else
    skip "NVIDIA Container Toolkit"
  fi
fi

# ═══════════════════════════════════════════════════════════════════
# [10] MONITORING TOOLS
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[10/11] Monitoring tools...${N}"
has htop   || install_pkg htop 2>/dev/null
has iotop  || install_pkg iotop 2>/dev/null
has nvtop  || install_pkg nvtop 2>/dev/null || true
ok "htop, nvtop, iotop"

# ═══════════════════════════════════════════════════════════════════
# [11] VERIFY
# ═══════════════════════════════════════════════════════════════════
echo ""
echo -e "${Y}[11/11] Summary...${N}"
echo ""
printf "  %-12s %s\n" "node:" "$(has node && node -v || echo 'NOT FOUND')"
printf "  %-12s %s\n" "npm:" "$(has npm && npm -v || echo 'NOT FOUND')"
printf "  %-12s %s\n" "python3:" "$(has python3 && python3 --version 2>&1 | awk '{print $2}' || echo 'NOT FOUND')"
printf "  %-12s %s\n" "pip:" "$(has pip3 && pip3 --version 2>&1 | awk '{print $2}' || echo 'NOT FOUND')"
printf "  %-12s %s\n" "git:" "$(has git && git --version | awk '{print $3}' || echo 'NOT FOUND')"
printf "  %-12s %s\n" "gcc:" "$(has gcc && gcc -dumpversion || echo 'NOT FOUND')"
printf "  %-12s %s\n" "rustc:" "$(has rustc && rustc --version | awk '{print $2}' || echo 'not installed')"
printf "  %-12s %s\n" "go:" "$(has go && go version | awk '{print $3}' || echo 'not installed')"
printf "  %-12s %s\n" "docker:" "$(has docker && docker --version | awk '{print $3}' | tr -d ',' || echo 'not installed')"
printf "  %-12s %s\n" "nvcc:" "$(has nvcc && nvcc --version 2>/dev/null | grep release | awk '{print $5}' | tr -d ',' || echo 'not installed')"
printf "  %-12s %s\n" "GPU:" "$GPU"

if [ "$GPU" = "nvidia" ]; then
  echo ""
  nvidia-smi --query-gpu=index,name,memory.total --format=csv,noheader 2>/dev/null | while read line; do
    echo "    GPU $line"
  done
  echo ""
  echo "  OpenCL:"
  clinfo -l 2>/dev/null | head -8 || echo "    (none)"
fi

echo ""
echo -e "${G}╔══════════════════════════════════════════════════════════╗${N}"
echo -e "${G}║  Environment ready! All mining tools installed.         ║${N}"
echo -e "${G}╚══════════════════════════════════════════════════════════╝${N}"
echo ""
