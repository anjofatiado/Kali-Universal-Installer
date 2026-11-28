#!/bin/bash

REPO="${KALI_INSTALLER_REPO:-cobrarei/Kali-Universal-Installer}"
RAW_BASE="https://raw.githubusercontent.com/$REPO/main"
INSTALL_DIR="${KALI_INSTALLER_DIR:-$HOME/.kali-universal-installer}"
UPDATE_CACHE_DIR="${HOME}/.cache/kali-universal-installer"
UPDATE_CACHE_FILE="$UPDATE_CACHE_DIR/last_check"
UPDATE_CHECK_INTERVAL=86400

if [[ -z "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(pwd)"
elif [[ "${BASH_SOURCE[0]}" == "/dev/stdin" || "${BASH_SOURCE[0]}" == /dev/fd/* ]]; then
  SCRIPT_DIR="$INSTALL_DIR"
else
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -f "$SCRIPT_DIR/VERSION" ]]; then
  VERSION="$(cat "$SCRIPT_DIR/VERSION" | tr -d ' \n\r')"
else
  VERSION="1.4.0"
fi

set -o pipefail

has_bootstrap_cmd() {
  command -v "$1" >/dev/null 2>&1
}

detect_bin_dir_bootstrap() {
  if [[ -n "$PREFIX" && -d "$PREFIX/bin" ]]; then
    echo "$PREFIX/bin"
    return
  fi

  echo "$HOME/.local/bin"
}

install_kali_start_bootstrap() {
  local bin_dir
  local target

  bin_dir="$(detect_bin_dir_bootstrap)"
  mkdir -p "$bin_dir"
  target="$bin_dir/kali-start"

  if [[ -f "$SCRIPT_DIR/kali-start" ]]; then
    cp "$SCRIPT_DIR/kali-start" "$target"
    chmod +x "$target"
    echo "kali-start instalado em $target"
    return 0
  fi

  echo "kali-start nao encontrado em $SCRIPT_DIR"
  return 1
}

bootstrap_from_github() {
  local tmp_zip
  local tmp_extract
  local bin_dir

  echo "Instalando Kali Universal Installer..."
  echo "Baixando de https://github.com/$REPO ..."
  echo ""

  mkdir -p "$INSTALL_DIR"
  tmp_zip="/tmp/kali-universal-installer-$$.zip"
  tmp_extract="/tmp/kali-installer-extract-$$"

  if has_bootstrap_cmd curl; then
    curl -fSL --max-time 60 "https://github.com/$REPO/archive/refs/heads/main.zip" -o "$tmp_zip" || {
      echo "Falha ao baixar. Verifique sua internet."
      exit 1
    }
  elif has_bootstrap_cmd wget; then
    wget -q --timeout=60 "https://github.com/$REPO/archive/refs/heads/main.zip" -O "$tmp_zip" || {
      echo "Falha ao baixar. Verifique sua internet."
      exit 1
    }
  else
    echo "Precisa de curl ou wget para instalar."
    echo "Termux: pkg install -y curl"
    echo "Ubuntu: sudo apt install -y curl"
    exit 1
  fi

  if has_bootstrap_cmd unzip; then
    mkdir -p "$tmp_extract"
    unzip -o -q "$tmp_zip" -d "$tmp_extract"
    cp -r "$tmp_extract"/Kali-Universal-Installer-main/. "$INSTALL_DIR/"
    rm -rf "$tmp_zip" "$tmp_extract"
  elif has_bootstrap_cmd python3; then
    mkdir -p "$tmp_extract"
    python3 -c "import zipfile, sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$tmp_zip" "$tmp_extract"
    cp -r "$tmp_extract"/Kali-Universal-Installer-main/. "$INSTALL_DIR/"
    rm -rf "$tmp_zip" "$tmp_extract"
  else
    echo "Precisa de unzip ou python3 para extrair."
    exit 1
  fi

  chmod +x "$INSTALL_DIR/install.sh" "$INSTALL_DIR/kali-start" 2>/dev/null || true
  SCRIPT_DIR="$INSTALL_DIR"

  if [[ -f "$SCRIPT_DIR/VERSION" ]]; then
    VERSION="$(cat "$SCRIPT_DIR/VERSION" | tr -d ' \n\r')"
  fi

  install_kali_start_bootstrap

  echo ""
  echo "Instalado em $INSTALL_DIR"
  echo "Comando para iniciar tudo: kali-start"
  echo ""

  bin_dir="$(detect_bin_dir_bootstrap)"

  if [[ ":$PATH:" != *":$bin_dir:"* ]]; then
    echo "Adicione ao PATH:"
    echo "  export PATH=\"$bin_dir:\$PATH\""
    echo ""
    echo "Ou rode direto:"
    echo "  $bin_dir/kali-start"
    echo "  $INSTALL_DIR/install.sh"
    echo ""
  fi
}

load_modules() {
  local module

  for module in utils banner updater installer; do
    if [[ -f "$SCRIPT_DIR/src/$module.sh" ]]; then
      source "$SCRIPT_DIR/src/$module.sh"
    else
      echo "Erro: modulo src/$module.sh nao encontrado. Clone o repo completo:"
      echo "  git clone https://github.com/cobrarei/Kali-Universal-Installer"
      exit 1
    fi
  done
}

show_menu() {
  banner

  local os
  local choice

  os=$(detect_os)

  echo -e "Sistema detectado: ${GREEN}$os${NC} $(is_termux && echo '(Termux)' || echo '') | v$VERSION"
  echo ""
  echo -e "${BOLD}O que voce quer instalar?${NC}"
  echo ""
  echo -e "  ${GREEN}[1]${NC} Kali via proot-distro  ${YELLOW}Recomendado no Termux${NC}"
  echo -e "  ${GREEN}[2]${NC} Kali NetHunter        ${YELLOW}(Termux / Android completo)${NC}"
  echo -e "  ${GREEN}[3]${NC} Kali via Docker        ${YELLOW}(Ubuntu / Debian / Arch / Fedora)${NC}"
  echo -e "  ${GREEN}[4]${NC} Ferramentas Kali no Ubuntu/Debian ${YELLOW}(sem trocar de SO)${NC}"
  echo -e "  ${GREEN}[5]${NC} Kali em VM / PC / WSL  ${YELLOW}(guia)${NC}"
  echo -e "  ${GREEN}[6]${NC} Ver status"
  echo -e "  ${GREEN}[7]${NC} Desinstalar / Limpar"
  echo -e "  ${GREEN}[8]${NC} Verificar atualizacao  ${YELLOW}(v$VERSION -> GitHub)${NC}"
  echo -e "  ${RED}[0]${NC} Sair"
  echo ""

  read -p "Escolha uma opcao: " choice

  case $choice in
    1) install_proot ;;
    2) install_nethunter ;;
    3) install_docker_kali ;;
    4) install_tools_ubuntu ;;
    5) info_vm ;;
    6) status ;;
    7) uninstall ;;
    8) update_menu ;;
    0)
      echo -e "${GREEN}Valeu! Bons estudos.${NC}"
      exit 0
      ;;
    *)
      log_error "Opcao invalida!"
      sleep 1
      ;;
  esac
}

show_help() {
  echo "Uso: kali-start [opcao] ou ./install.sh [opcao]"
  echo ""
  echo "Instalacao via curl:"
  echo "  curl -fsSL https://raw.githubusercontent.com/cobrarei/Kali-Universal-Installer/main/install.sh | bash"
  echo "  kali-start"
  echo ""
  echo "Opcoes:"
  echo "  --proot         Instala Kali via proot-distro"
  echo "  --nethunter     Instala Kali NetHunter (Termux)"
  echo "  --docker        Instala Kali via Docker"
  echo "  --tools         Instala ferramentas Kali no Ubuntu/Debian"
  echo "  --check-update  Verifica se tem versao nova no GitHub"
  echo "  --update        Verifica e atualiza"
  echo "  --version       Mostra a versao atual"
  echo "  --banner        Mostra so o banner com o dragao"
  echo "  --install       Instala o comando kali-start no PATH"
  echo "  --no-update-check  Abre sem checar update automatico"
  echo "  (sem args)      Abre o menu interativo"
}

main() {
  if [[ "$1" == "--install" || "$1" == "--install-kali-start" ]]; then
    if [[ ! -f "$SCRIPT_DIR/src/utils.sh" ]]; then
      bootstrap_from_github "$@"
      exec bash "$INSTALL_DIR/install.sh" "$@"
    fi

    load_modules
    install_kali_start
    exit 0
  fi

  if [[ "$1" == "--help" || "$1" == "-h" ]]; then
    show_help
    exit 0
  fi

  if [[ "$1" == "--version" || "$1" == "-v" ]]; then
    echo "Kali Universal Installer v$VERSION - Created by Mottz"
    exit 0
  fi

  if [[ ! -f "$SCRIPT_DIR/src/utils.sh" ]]; then
    bootstrap_from_github "$@"
    exec bash "$INSTALL_DIR/install.sh" "$@"
  fi

  load_modules

  case "$1" in
    --proot)
      install_proot
      ;;
    --nethunter)
      install_nethunter
      ;;
    --docker)
      install_docker_kali
      ;;
    --tools)
      install_tools_ubuntu
      ;;
    --check-update | --update)
      check_update
      ;;
    --banner)
      banner
      ;;
    *)
      auto_check_update "$1"

      while true; do
        show_menu
      done
      ;;
  esac
}

main "$@"
