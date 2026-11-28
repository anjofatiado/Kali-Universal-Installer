#!/bin/bash

version_lt() {
  local current="$1"
  local latest="$2"

  if [[ "$current" == "$latest" ]]; then
    return 1
  fi

  local IFS=.
  local i
  local current_parts=($current)
  local latest_parts=($latest)

  for ((i = 0; i < ${#current_parts[@]} || i < ${#latest_parts[@]}; i++)); do
    local a=${current_parts[i]:-0}
    local b=${latest_parts[i]:-0}

    a=${a#v}
    b=${b#v}
    a=${a%%-*}
    b=${b%%-*}

    if ((10#$a < 10#$b)); then
      return 0
    fi

    if ((10#$a > 10#$b)); then
      return 1
    fi
  done

  return 1
}

fetch_latest_version() {
  local latest=""

  if has_cmd curl; then
    latest=$(curl -fsSL --max-time 10 "https://raw.githubusercontent.com/$REPO/main/VERSION" 2>/dev/null | tr -d ' \n\r')

    if [[ -n "$latest" ]]; then
      echo "$latest"
      return 0
    fi

    latest=$(curl -fsSL --max-time 10 "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null | grep '"tag_name"' | head -1 | sed -E 's/.*"v?([^"]+)".*/\1/' | tr -d ' \n\r')

    if [[ -n "$latest" ]]; then
      echo "$latest"
      return 0
    fi
  elif has_cmd wget; then
    latest=$(wget -qO- --timeout=10 "https://raw.githubusercontent.com/$REPO/main/VERSION" 2>/dev/null | tr -d ' \n\r')

    if [[ -n "$latest" ]]; then
      echo "$latest"
      return 0
    fi
  fi

  return 1
}

check_update() {
  local silent="$1"
  local latest

  log_info "Verificando atualizacao... (local: v$VERSION)"

  latest=$(fetch_latest_version) || {
    if [[ "$silent" != "silent" ]]; then
      log_warn "Nao consegui verificar atualizacao (sem internet ou repo ainda nao publicado)."
    fi
    return 1
  }

  latest=${latest#v}
  mkdir -p "$UPDATE_CACHE_DIR" 2>/dev/null
  date +%s > "$UPDATE_CACHE_FILE" 2>/dev/null || true

  if version_lt "$VERSION" "$latest"; then
    echo ""
    echo -e "${YELLOW}  Nova versao disponivel! v$VERSION -> v$latest${NC}"
    echo -e "${YELLOW}  Baixe em: https://github.com/$REPO/releases/latest${NC}"
    echo ""

    if [[ "$silent" != "silent" ]]; then
      read -p "Quer atualizar agora? [S/n]: " answer

      if [[ "$answer" != "n" && "$answer" != "N" ]]; then
        do_update "$latest"
      fi
    fi

    return 0
  fi

  if [[ "$silent" != "silent" ]]; then
    log_ok "Voce ja esta na versao mais recente (v$VERSION)"
  fi

  return 0
}

refresh_kali_start() {
  local bin_dir

  if [[ -f "$SCRIPT_DIR/kali-start" ]]; then
    chmod +x "$SCRIPT_DIR/kali-start" 2>/dev/null || true
  fi

  bin_dir="$(detect_bin_dir)"
  mkdir -p "$bin_dir" 2>/dev/null || true

  if [[ -f "$SCRIPT_DIR/kali-start" && -d "$bin_dir" ]]; then
    cp "$SCRIPT_DIR/kali-start" "$bin_dir/kali-start" 2>/dev/null || true
    chmod +x "$bin_dir/kali-start" 2>/dev/null || true
  fi
}

do_update() {
  local latest="$1"
  local tmp="/tmp/Kali-Universal-Installer-update-$$.zip"
  local url="https://github.com/$REPO/archive/refs/tags/v$latest.zip"

  log_info "Atualizando para v$latest..."

  if [[ -d "$SCRIPT_DIR/.git" ]] && has_cmd git; then
    log_info "Atualizando via git pull..."

    if (cd "$SCRIPT_DIR" && git pull origin main); then
      refresh_kali_start
      log_ok "Atualizado via git! Rode kali-start de novo."
      exit 0
    fi

    log_warn "git pull falhou, tentando baixar o zip..."
  fi

  if has_cmd curl; then
    curl -fSL --max-time 60 "$url" -o "$tmp" || {
      url="https://github.com/$REPO/archive/refs/heads/main.zip"
      curl -fSL --max-time 60 "$url" -o "$tmp"
    }
  elif has_cmd wget; then
    wget -q --timeout=60 "$url" -O "$tmp"
  fi

  if [[ -f "$tmp" ]]; then
    if has_cmd unzip; then
      unzip -o -q "$tmp" -d /tmp/
      cp -r /tmp/Kali-Universal-Installer-*/. "$SCRIPT_DIR/"
      chmod +x "$SCRIPT_DIR/install.sh" "$SCRIPT_DIR/kali-start" 2>/dev/null || true
      rm -rf "$tmp" /tmp/Kali-Universal-Installer-*
      refresh_kali_start
      log_ok "Atualizado para v$latest! Rode kali-start de novo."
      exit 0
    fi

    log_error "Instale o unzip: pkg install unzip / sudo apt install unzip"
    return 1
  fi

  log_error "Falha ao atualizar. Baixe manualmente em https://github.com/$REPO/releases/latest"
}

auto_check_update() {
  local arg="$1"
  local last=0
  local now

  if [[ "$arg" == "--no-update-check" ]]; then
    return
  fi

  if [[ -n "$KALI_INSTALLER_NO_UPDATE_CHECK" ]]; then
    return
  fi

  now=$(date +%s)

  if [[ -f "$UPDATE_CACHE_FILE" ]]; then
    last=$(cat "$UPDATE_CACHE_FILE" 2>/dev/null || echo 0)
  fi

  if ((now - last < UPDATE_CHECK_INTERVAL)); then
    return
  fi

  if has_cmd curl && curl -fsSL --max-time 5 "https://raw.githubusercontent.com/$REPO/main/VERSION" >/dev/null 2>&1; then
    check_update "silent" || true
  fi
}

update_menu() {
  banner

  echo -e "${BOLD}Verificar atualizacao${NC}\n"
  echo "Versao atual: v$VERSION"
  echo "Repo: $REPO"
  echo ""

  check_update

  echo ""
  press_enter
}
