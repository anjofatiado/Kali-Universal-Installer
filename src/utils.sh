#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[1;35m'
PURPLE='\033[1;35m'
NC='\033[0m'
BOLD='\033[1m'

log_info() {
  echo -e "${BLUE}[*]${NC} $1"
}

log_ok() {
  echo -e "${GREEN}[OK]${NC} $1"
}

log_warn() {
  echo -e "${YELLOW}[!]${NC} $1"
}

log_error() {
  echo -e "${RED}[X]${NC} $1"
}

press_enter() {
  echo ""
  read -p "Pressione ENTER para voltar ao menu..."
}

is_termux() {
  [[ -n "$PREFIX" && "$PREFIX" == *"com.termux"* ]] || [[ -d "/data/data/com.termux" ]]
}

detect_os() {
  if is_termux; then
    echo "termux"
    return
  fi

  if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    echo "$ID"
  else
    echo "unknown"
  fi
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

detect_bin_dir() {
  if [[ -n "$PREFIX" && -d "$PREFIX/bin" ]]; then
    echo "$PREFIX/bin"
    return
  fi

  echo "$HOME/.local/bin"
}

install_kali_start() {
  local bin_dir
  local target

  if [[ "$SCRIPT_DIR" != "$INSTALL_DIR" && -f "$SCRIPT_DIR/install.sh" ]]; then
    mkdir -p "$INSTALL_DIR"
    cp -r "$SCRIPT_DIR/install.sh" "$SCRIPT_DIR/kali-start" "$SCRIPT_DIR/src" "$SCRIPT_DIR/scripts" "$SCRIPT_DIR/workflows" "$SCRIPT_DIR/README.md" "$SCRIPT_DIR/VERSION" "$SCRIPT_DIR/CHANGELOG.md" "$SCRIPT_DIR/LICENSE" "$SCRIPT_DIR/docs" "$INSTALL_DIR/" 2>/dev/null || true
    chmod +x "$INSTALL_DIR/install.sh" "$INSTALL_DIR/kali-start" 2>/dev/null || true
  fi

  bin_dir="$(detect_bin_dir)"
  mkdir -p "$bin_dir"

  target="$bin_dir/kali-start"

  if [[ -f "$SCRIPT_DIR/kali-start" ]]; then
    cp "$SCRIPT_DIR/kali-start" "$target"
    chmod +x "$target"
    log_ok "kali-start instalado em $target"
  elif [[ -f "$INSTALL_DIR/kali-start" ]]; then
    cp "$INSTALL_DIR/kali-start" "$target"
    chmod +x "$target"
    log_ok "kali-start instalado em $target"
  else
    log_error "kali-start nao encontrado em $SCRIPT_DIR"
    return 1
  fi

  if [[ ":$PATH:" != *":$bin_dir:"* ]]; then
    echo ""
    echo "Adicione ao PATH:"
    echo "  export PATH=\"$bin_dir:\$PATH\""
  fi

  echo ""
  echo "Use: kali-start"
}

check_internet() {
  log_info "Verificando conexao..."

  if ping -c1 -W2 8.8.8.8 >/dev/null 2>&1 || curl -sI https://kali.org >/dev/null 2>&1; then
    log_ok "Internet OK"
  else
    log_warn "Sem internet ou ping bloqueado. Tentando continuar..."
  fi
}
