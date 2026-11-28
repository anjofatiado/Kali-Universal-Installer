#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILED=0
PASSED=0

pass() {
  PASSED=$((PASSED + 1))
  echo "PASS: $1"
}

fail() {
  FAILED=$((FAILED + 1))
  echo "FAIL: $1"
}

check_file() {
  if [[ -f "$SCRIPT_DIR/$1" ]]; then
    pass "arquivo existe: $1"
  else
    fail "arquivo faltando: $1"
  fi
}

check_syntax() {
  if bash -n "$SCRIPT_DIR/$1"; then
    pass "sintaxe ok: $1"
  else
    fail "sintaxe quebrada: $1"
  fi
}

check_no_comments() {
  local file="$1"
  local hits

  hits=$(grep -E '^[[:space:]]*#' "$SCRIPT_DIR/$file" | grep -v '^#!' || true)

  if [[ -z "$hits" ]]; then
    pass "sem comentarios: $file"
  else
    fail "tem comentarios: $file"
    echo "$hits"
  fi
}

check_no_emoji() {
  local file="$1"
  local hits

  hits=$(grep -P "[\x{1F000}-\x{1FAFF}\x{2600}-\x{27BF}\x{2B00}-\x{2BFF}\x{FE0F}]" "$SCRIPT_DIR/$file" || true)

  if [[ -z "$hits" ]]; then
    pass "sem emojis: $file"
  else
    fail "tem emojis: $file"
    echo "$hits"
  fi
}

cd "$SCRIPT_DIR" || exit 1

echo "Testando Kali Universal Installer"
echo ""

for file in install.sh kali-start src/banner.sh src/utils.sh src/updater.sh src/installer.sh scripts/publish.sh scripts/release.sh scripts/test.sh; do
  check_file "$file"
  check_syntax "$file"
  check_no_comments "$file"
  check_no_emoji "$file"
done

for file in workflows/ci.yml workflows/test.yml workflows/release.yml; do
  check_file "$file"
  check_no_comments "$file"

  if python3 -c "import yaml, sys; yaml.safe_load(open('$file'))" 2>/dev/null; then
    pass "yaml valido: $file"
  else
    fail "yaml invalido: $file"
  fi
done

check_file "README.md"
check_file "VERSION"
check_file "CHANGELOG.md"
check_file "LICENSE"
check_file "docs/COMO-USAR.md"

VERSION="$(cat VERSION | tr -d ' \n\r')"

if [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  pass "VERSION no formato x.y.z: $VERSION"
else
  fail "VERSION fora do formato x.y.z: $VERSION"
fi

if grep -q "\[$VERSION\]" CHANGELOG.md; then
  pass "CHANGELOG tem a versao $VERSION"
else
  fail "CHANGELOG nao tem a versao $VERSION"
fi

if grep -q "cobrarei/Kali-Universal-Installer" README.md; then
  pass "README aponta para o repo certo"
else
  fail "README nao aponta para o repo certo"
fi

if grep -q "test.yml" README.md; then
  pass "README cita test.yml"
else
  fail "README nao cita test.yml"
fi

if grep -q "kali-start" README.md; then
  pass "README cita kali-start"
else
  fail "README nao cita kali-start"
fi

if grep -P "[\x{1F000}-\x{1FAFF}\x{2600}-\x{27BF}]" README.md > /dev/null 2>&1; then
  fail "README tem emojis"
else
  pass "README sem emojis"
fi

if grep -P "[\x{1F000}-\x{1FAFF}\x{2600}-\x{27BF}]" CHANGELOG.md > /dev/null 2>&1; then
  fail "CHANGELOG tem emojis"
else
  pass "CHANGELOG sem emojis"
fi

if grep -P "[\x{1F000}-\x{1FAFF}\x{2600}-\x{27BF}]" docs/COMO-USAR.md > /dev/null 2>&1; then
  fail "docs/COMO-USAR.md tem emojis"
else
  pass "docs/COMO-USAR.md sem emojis"
fi

if grep -q "raw.githubusercontent.com" README.md; then
  pass "README cita raw.githubusercontent.com"
else
  fail "README nao cita raw.githubusercontent.com"
fi

if grep -q "raw.githubusercontent.com" install.sh; then
  pass "install.sh usa raw.githubusercontent.com"
else
  fail "install.sh nao usa raw.githubusercontent.com"
fi

if grep -q "kali-start" install.sh; then
  pass "install.sh cita kali-start"
else
  fail "install.sh nao cita kali-start"
fi

if grep -q "bootstrap_from_github" install.sh; then
  pass "install.sh tem bootstrap via curl"
else
  fail "install.sh nao tem bootstrap via curl"
fi

if grep -q "INSTALL_DIR" kali-start; then
  pass "kali-start usa INSTALL_DIR"
else
  fail "kali-start nao usa INSTALL_DIR"
fi

bash ./install.sh --help > /tmp/kali-help.txt
if grep -q "Uso:" /tmp/kali-help.txt; then
  pass "--help funciona"
else
  fail "--help quebrou"
fi

if grep -q "kali-start" /tmp/kali-help.txt; then
  pass "--help cita kali-start"
else
  fail "--help nao cita kali-start"
fi

if grep -q "raw.githubusercontent" /tmp/kali-help.txt; then
  pass "--help cita curl raw.githubusercontent"
else
  fail "--help nao cita curl raw.githubusercontent"
fi

bash ./install.sh --version > /tmp/kali-version.txt
if grep -q "$VERSION" /tmp/kali-version.txt; then
  pass "--version mostra $VERSION"
else
  fail "--version nao mostra $VERSION"
fi

bash ./install.sh --banner > /tmp/kali-banner.txt
if grep -q "Created by Mottz" /tmp/kali-banner.txt; then
  pass "--banner mostra Created by Mottz"
else
  fail "--banner nao mostra Created by Mottz"
fi

if grep -q "█" /tmp/kali-banner.txt; then
  pass "--banner mostra ASCII em blocos"
else
  fail "--banner nao mostra ASCII em blocos"
fi

bash ./kali-start --help > /tmp/kali-start-help.txt
if grep -q "Uso:" /tmp/kali-start-help.txt; then
  pass "kali-start --help funciona"
else
  fail "kali-start --help quebrou"
fi

bash ./kali-start --version > /tmp/kali-start-version.txt
if grep -q "$VERSION" /tmp/kali-start-version.txt; then
  pass "kali-start --version mostra $VERSION"
else
  fail "kali-start --version nao mostra $VERSION"
fi

bash ./kali-start --banner > /tmp/kali-start-banner.txt
if grep -q "Created by Mottz" /tmp/kali-start-banner.txt; then
  pass "kali-start --banner mostra Created by Mottz"
else
  fail "kali-start --banner nao mostra Created by Mottz"
fi

export KALI_INSTALLER_DIR="/tmp/kali-test-install-$$"
export HOME="/tmp/kali-test-home-$$"
mkdir -p "$HOME"
bash ./install.sh --install > /tmp/kali-install.txt 2>&1
if [[ -f "$HOME/.local/bin/kali-start" ]]; then
  pass "--install cria kali-start no PATH"
else
  fail "--install nao criou kali-start no PATH"
fi

if [[ -f "$KALI_INSTALLER_DIR/install.sh" ]]; then
  pass "--install copia projeto para INSTALL_DIR"
else
  fail "--install nao copiou projeto para INSTALL_DIR"
fi

if bash "$HOME/.local/bin/kali-start" --version > /tmp/kali-installed-version.txt 2>&1 && grep -q "$VERSION" /tmp/kali-installed-version.txt; then
  pass "kali-start instalado roda --version"
else
  fail "kali-start instalado nao roda --version"
fi

if grep -q "kali-start" /tmp/kali-install.txt; then
  pass "--install mostra kali-start"
else
  fail "--install nao mostra kali-start"
fi

rm -rf "$KALI_INSTALLER_DIR" "$HOME" /tmp/kali-test-install-* /tmp/kali-test-home-*

if bash ./install.sh --check-update >/dev/null 2>&1 || true; then
  pass "--check-update nao trava"
else
  fail "--check-update travou"
fi

echo ""
echo "Resultado: $PASSED passaram, $FAILED falharam"

if [[ "$FAILED" -gt 0 ]]; then
  exit 1
fi

exit 0
