#!/bin/bash

REPO="cobrarei/Kali-Universal-Installer"

echo "Publicando Kali Universal Installer em $REPO..."

mkdir -p .github/workflows
cp workflows/ci.yml workflows/test.yml workflows/release.yml .github/workflows/ 2>/dev/null || true
cp gitignore.txt .gitignore 2>/dev/null || true

git init 2>/dev/null || true
git add .
git commit -m "feat: Kali Universal Installer v1.4.1 - sem emojis" || git commit -m "update: Kali Universal Installer"
git branch -M main

if command -v gh >/dev/null 2>&1; then
  gh repo create Kali-Universal-Installer --public --source=. --remote=origin --push 2>/dev/null || git push -u origin main
else
  echo ""
  echo "Crie o repo em: https://github.com/cobrarei/Kali-Universal-Installer"
  echo "Depois rode:"
  echo "  git remote add origin https://github.com/cobrarei/Kali-Universal-Installer.git"
  echo "  git push -u origin main"
  git remote add origin https://github.com/cobrarei/Kali-Universal-Installer.git 2>/dev/null || true
  git push -u origin main
fi

echo "Pronto! https://github.com/cobrarei/Kali-Universal-Installer"
echo "Instalar via curl:"
echo "  curl -fsSL https://raw.githubusercontent.com/cobrarei/Kali-Universal-Installer/main/install.sh | bash"
echo "  kali-start"
