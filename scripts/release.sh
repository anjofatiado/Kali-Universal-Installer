#!/bin/bash

set -e

NEW_VERSION="$1"

if [[ -z "$NEW_VERSION" ]]; then
  echo "Uso: ./scripts/release.sh 1.4.0"
  echo "Versao atual: $(cat VERSION)"
  exit 1
fi

NEW_VERSION="${NEW_VERSION#v}"

echo "Preparando release v$NEW_VERSION..."
echo "$NEW_VERSION" > VERSION
echo "VERSION atualizado para $NEW_VERSION"

if ! grep -q "## \[$NEW_VERSION\]" CHANGELOG.md 2>/dev/null; then
  echo ""
  echo "Lembre de adicionar uma entrada no CHANGELOG.md:"
  echo "  ## [$NEW_VERSION] - $(date +%Y-%m-%d)"
  echo ""
  read -p "Continuar mesmo assim? [S/n]: " answer

  if [[ "$answer" == "n" || "$answer" == "N" ]]; then
    echo "Edite o CHANGELOG.md e rode de novo."
    exit 0
  fi
fi

echo "Testando projeto..."
bash ./scripts/test.sh

mkdir -p .github/workflows
cp workflows/*.yml .github/workflows/ 2>/dev/null || true

git add VERSION CHANGELOG.md install.sh kali-start src/ scripts/ workflows/ README.md
git commit -m "release: v$NEW_VERSION" || echo "Nada novo para commitar"
git push origin main || git push -u origin main
git tag "v$NEW_VERSION"
git push origin "v$NEW_VERSION"

echo ""
echo "Release v$NEW_VERSION enviada!"
echo "Acompanhe em: https://github.com/cobrarei/Kali-Universal-Installer/actions"
echo "Release em: https://github.com/cobrarei/Kali-Universal-Installer/releases/tag/v$NEW_VERSION"
