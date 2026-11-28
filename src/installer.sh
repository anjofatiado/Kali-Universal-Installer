#!/bin/bash

install_proot() {
  banner

  echo -e "${BOLD}1) Kali via proot-distro (Termux - mais leve e estavel)${NC}\n"

  if ! is_termux; then
    log_warn "Voce nao esta no Termux, mas da pra tentar no Linux com proot-distro tambem."
    read -p "Continuar mesmo assim? [s/N]: " confirm

    if [[ "$confirm" != "s" && "$confirm" != "S" ]]; then
      return
    fi
  fi

  check_internet

  log_info "Atualizando pacotes do Termux..."
  pkg update -y && pkg upgrade -y

  log_info "Instalando proot-distro..."
  pkg install -y proot-distro

  log_info "Instalando Kali (pode demorar)..."
  proot-distro install kali
  log_ok "Kali instalado!"

  echo ""
  echo -e "${CYAN}Como usar:${NC}"
  echo -e "  Entrar:  ${BOLD}proot-distro login kali${NC}"
  echo -e "  Atualizar dentro do Kali: ${BOLD}apt update && apt upgrade -y${NC}"
  echo -e "  Instalar ferramentas: ${BOLD}apt install -y kali-tools-top10${NC}"
  echo -e "  Sair: ${BOLD}exit${NC}"
  echo ""

  read -p "Quer entrar no Kali agora? [S/n]: " enter

  if [[ "$enter" != "n" && "$enter" != "N" ]]; then
    proot-distro login kali
  fi
}

install_nethunter() {
  banner

  echo -e "${BOLD}2) Kali NetHunter (Termux - versao completa com ferramentas mobile)${NC}\n"

  if ! is_termux; then
    log_error "NetHunter e so para Termux/Android."
    press_enter
    return
  fi

  log_warn "NetHunter baixa 1-2GB. Deixe o celular carregando e no Wi-Fi."
  read -p "Continuar? [S/n]: " confirm

  if [[ "$confirm" == "n" || "$confirm" == "N" ]]; then
    return
  fi

  pkg update -y && pkg install -y wget

  log_info "Baixando instalador oficial do NetHunter..."
  wget -O install-nethunter-termux https://offs.ec/2Mceg9b
  chmod +x install-nethunter-termux

  log_info "Iniciando instalacao do NetHunter..."
  ./install-nethunter-termux

  log_ok "NetHunter instalado!"
  echo -e "Para entrar: ${BOLD}nethunter${NC} ou ${BOLD}nh${NC}"
  echo -e "Para interface grafica (KeX): ${BOLD}nethunter kex passwd${NC} e depois ${BOLD}nethunter kex${NC}"
}

install_docker_kali() {
  banner

  echo -e "${BOLD}3) Kali via Docker (Ubuntu / Debian / Arch / Fedora / WSL)${NC}\n"

  local os
  os=$(detect_os)

  log_info "Sistema detectado: $os"

  if ! has_cmd docker; then
    log_info "Docker nao encontrado. Instalando..."

    if is_termux; then
      log_error "Docker nao roda direto no Termux. Use a opcao 1 (proot-distro) ou 2 (NetHunter)."
      press_enter
      return
    elif [[ "$os" == "ubuntu" || "$os" == "debian" ]]; then
      sudo apt update && sudo apt install -y docker.io
      sudo usermod -aG docker "$USER" || true
      log_warn "Voce pode precisar deslogar e logar de novo para usar docker sem sudo."
    elif [[ "$os" == "arch" ]]; then
      sudo pacman -Sy --noconfirm docker
      sudo systemctl enable --now docker
    elif [[ "$os" == "fedora" ]]; then
      sudo dnf install -y docker
      sudo systemctl enable --now docker
    else
      log_error "Instale o Docker manualmente: https://docs.docker.com/get-docker/"
      press_enter
      return
    fi
  fi

  log_info "Baixando imagem oficial do Kali..."
  sudo docker pull kalilinux/kali-rolling || docker pull kalilinux/kali-rolling
  log_ok "Imagem baixada!"

  echo ""
  echo -e "${CYAN}Como usar:${NC}"
  echo -e "  Entrar interativo: ${BOLD}docker run -it --rm kalilinux/kali-rolling${NC}"
  echo -e "  Com pasta compartilhada: ${BOLD}docker run -it --rm -v \$PWD:/root/work kalilinux/kali-rolling${NC}"
  echo -e "  Criar container permanente: ${BOLD}docker run -it --name meu-kali kalilinux/kali-rolling${NC}"
  echo ""

  read -p "Quer entrar no Kali via Docker agora? [S/n]: " enter

  if [[ "$enter" != "n" && "$enter" != "N" ]]; then
    docker run -it --rm kalilinux/kali-rolling bash -c "apt update && apt install -y kali-tools-top10; bash"
  fi
}

install_tools_ubuntu() {
  banner

  echo -e "${BOLD}4) Instalar ferramentas do Kali no Ubuntu / Debian${NC}\n"

  local os
  local choice
  local package

  os=$(detect_os)

  if [[ "$os" != "ubuntu" && "$os" != "debian" && "$os" != "kali" ]]; then
    log_warn "Detectado: $os. Esse metodo e otimizado para Ubuntu/Debian."
  fi

  echo "Escolha o pacote:"
  echo "  1) kali-tools-top10      (essenciais - recomendado)"
  echo "  2) kali-tools-web        (pentest web)"
  echo "  3) kali-tools-wireless   (wifi)"
  echo "  4) kali-tools-passwords  (senhas / hash)"
  echo "  5) kali-linux-large      (quase tudo - pesado)"
  echo "  0) Voltar"
  read -p "Opcao: " choice

  case $choice in
    1) package="kali-tools-top10" ;;
    2) package="kali-tools-web" ;;
    3) package="kali-tools-wireless" ;;
    4) package="kali-tools-passwords" ;;
    5) package="kali-linux-large" ;;
    *) return ;;
  esac

  log_info "Adicionando repositorio do Kali (com pin para nao quebrar seu sistema)..."
  sudo apt update
  sudo apt install -y gnupg wget
  wget -qO - https://archive.kali.org/archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kali-archive-keyring.gpg 2>/dev/null || sudo apt install -y kali-archive-keyring

  echo "deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" | sudo tee /etc/apt/sources.list.d/kali.list
  printf 'Package: *\nPin: release o=Kali\nPin-Priority: 50\n' | sudo tee /etc/apt/preferences.d/kali.pref

  sudo apt update

  log_info "Instalando $package..."
  sudo apt install -y "$package"
  log_ok "Instalado: $package"
  echo -e "Teste: ${BOLD}nmap --version${NC} | ${BOLD}sqlmap --version${NC}"

  press_enter
}

info_vm() {
  banner

  echo -e "${BOLD}5) Kali em VM ou PC (instalacao completa)${NC}\n"
  echo -e "${CYAN}Opcao A - VirtualBox / VMware (recomendado para estudar):${NC}"
  echo "  1. Baixe a VM pronta em: https://www.kali.org/get-kali/#kali-virtual-machines"
  echo "  2. Importe no VirtualBox: Arquivo > Importar Appliance"
  echo "  3. Login padrao: kali / kali"
  echo ""
  echo -e "${CYAN}Opcao B - ISO para instalar do zero / dual-boot:${NC}"
  echo "  1. Baixe a ISO em: https://www.kali.org/get-kali/#kali-installer-images"
  echo "  2. Crie pendrive bootavel com Ventoy ou Balena Etcher"
  echo "  3. Boot pelo pendrive e siga o instalador"
  echo ""
  echo -e "${CYAN}Opcao C - WSL (Windows):${NC}"
  echo "  No PowerShell como admin: wsl --install -d kali-linux"
  echo ""

  press_enter
}

status() {
  banner

  echo -e "${BOLD}Status do sistema:${NC}\n"
  echo "OS: $(detect_os)"
  echo "Termux: $(is_termux && echo 'Sim' || echo 'Nao')"
  echo "proot-distro: $(has_cmd proot-distro && echo 'Instalado' || echo 'Nao instalado')"
  echo "docker: $(has_cmd docker && docker --version 2>/dev/null || echo 'Nao instalado')"
  echo "nethunter: $(has_cmd nethunter && echo 'Instalado' || echo 'Nao instalado')"
  echo "kali-start: $(has_cmd kali-start && echo "$(command -v kali-start)" || echo 'Nao instalado no PATH')"
  echo "Instalado em: $SCRIPT_DIR"
  echo ""

  if is_termux && has_cmd proot-distro; then
    echo "Distros instaladas:"
    proot-distro list || true
  fi

  press_enter
}

uninstall() {
  banner

  echo -e "${BOLD}Desinstalar / Limpar${NC}\n"
  echo "  1) Remover Kali do proot-distro"
  echo "  2) Remover container Docker Kali"
  echo "  3) Remover repositorio Kali do Ubuntu/Debian"
  echo "  0) Voltar"
  read -p "Opcao: " choice

  case $choice in
    1)
      proot-distro remove kali || log_error "Nada para remover"
      ;;
    2)
      docker rm -f meu-kali 2>/dev/null
      docker rmi kalilinux/kali-rolling 2>/dev/null
      log_ok "Docker limpo"
      ;;
    3)
      sudo rm -f /etc/apt/sources.list.d/kali.list /etc/apt/preferences.d/kali.pref
      sudo apt update
      log_ok "Repositorio removido"
      ;;
  esac

  press_enter
}
