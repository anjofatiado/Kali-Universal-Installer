# Como usar - Kali Universal Installer

## Instalacao via curl (recomendado)
```bash
curl -fsSL https://raw.githubusercontent.com/cobrarei/Kali-Universal-Installer/main/install.sh | bash
kali-start
```

## Termux (recomendado)
```bash
pkg install -y curl
curl -fsSL https://raw.githubusercontent.com/cobrarei/Kali-Universal-Installer/main/install.sh | bash
kali-start
```

## Ubuntu / Debian via git
```bash
git clone https://github.com/cobrarei/Kali-Universal-Installer
cd Kali-Universal-Installer
chmod +x install.sh kali-start
./install.sh --install
kali-start
```

## Ver o banner
```bash
kali-start --banner
```

## Verificar atualizacao
```bash
kali-start --check-update
```

## Testar o projeto
```bash
./scripts/test.sh
```

## Desinstalar
Rode kali-start > opcao 7 - Desinstalar / Limpar
