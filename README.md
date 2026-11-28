# Kali Universal Installer

> Created by Mottz

Instalador em **1 comando** para colocar o **Kali Linux** no seu ambiente.

Repo oficial: https://github.com/cobrarei/Kali-Universal-Installer

Funciona em:
- **Termux** (Android) — via `proot-distro` ou NetHunter
- **Ubuntu / Debian** — via Docker ou instalando só as ferramentas do Kali
- **Arch / Fedora** — via Docker
- **WSL / VM / PC** — guia de instalação completa

> **Uso responsável:** Use apenas em ambientes que você tem autorização, labs, CTFs e para estudo.

---

## Instalação via curl — 1 comando

```bash
curl -fsSL https://raw.githubusercontent.com/cobrarei/Kali-Universal-Installer/main/install.sh | bash
kali-start
```

É isso. O `install.sh` baixa o projeto inteiro do GitHub, instala em `~/.kali-universal-installer` e cria o comando `kali-start` no seu PATH.

No Termux:
```bash
pkg install -y curl
curl -fsSL https://raw.githubusercontent.com/cobrarei/Kali-Universal-Installer/main/install.sh | bash
kali-start
```

Se o `kali-start` não for achado na hora, recarregue o shell ou rode:
```bash
export PATH="$HOME/.local/bin:$PATH"
kali-start
```

### Depois de instalar, o comando pra iniciar tudo é:

```bash
kali-start
```

```bash
kali-start --help
kali-start --banner
kali-start --proot
kali-start --docker
kali-start --check-update
```

---

## Instalação via git

```bash
git clone https://github.com/cobrarei/Kali-Universal-Installer
cd Kali-Universal-Installer
chmod +x install.sh kali-start
./install.sh --install
kali-start
```

### Ver só o banner (dragão vermelho + Created by Mottz roxo)
```bash
kali-start --banner
```

---

## Estrutura do projeto

```
Kali-Universal-Installer/
├── install.sh              # Entrada principal + bootstrap via curl
├── kali-start              # Comando para iniciar tudo
├── README.md
├── VERSION                 # Versão atual (1.4.1)
├── CHANGELOG.md
├── LICENSE
├── src/
│   ├── banner.sh           # Banner ASCII + Dragão em vermelho + Created by Mottz roxo
│   ├── utils.sh            # Cores, logs, detecção de OS, kali-start
│   ├── updater.sh          # Sistema de verificação de atualização
│   └── installer.sh        # Funções: proot, NetHunter, Docker, tools, VM, status
├── scripts/
│   ├── publish.sh          # Publica no GitHub
│   ├── release.sh          # Publica nova versão (tag v*)
│   └── test.sh             # Testa todo o projeto localmente
├── workflows/
│   ├── ci.yml              # CI rápido a cada push
│   ├── test.yml            # Testa todo o projeto
│   └── release.yml         # Cria Release automática ao criar tag
└── docs/
    └── COMO-USAR.md
```

Código limpo, estruturado e humano, sem comentários no código.

---

## Testes

Testa todo o projeto: sintaxe, ShellCheck, YAML, estrutura, banner, comandos, `kali-start` e matriz Ubuntu.

Local:
```bash
chmod +x scripts/test.sh
./scripts/test.sh
```

No GitHub:
- `workflows/test.yml` → roda a cada push, PR, manualmente e toda segunda 9h
- `workflows/ci.yml` → CI rápido a cada push
- `workflows/release.yml` → testa antes de publicar a Release

---

## O que o menu faz

| Opção | O que instala | Melhor para |
|-------|---------------|-------------|
| **1 - proot-distro** | Kali completo dentro do Termux | Termux - leve e estável |
| **2 - NetHunter** | Kali NetHunter completo | Termux - com ferramentas mobile |
| **3 - Docker** | `kalilinux/kali-rolling` | Ubuntu, Debian, Arch, Fedora |
| **4 - Ferramentas no Ubuntu** | `kali-tools-top10`, web, wireless, etc | Quem não quer trocar de SO |
| **5 - VM / PC / WSL** | Guia passo a passo | Instalação completa no PC |
| **8 - Verificar atualização** | Compara VERSION local com GitHub | Manter atualizado |

### Modo rápido
```bash
kali-start --proot
kali-start --nethunter
kali-start --docker
kali-start --tools
kali-start --check-update
kali-start --update
kali-start --version
kali-start --banner
```

---

## Atualização

O instalador verifica sozinho **1x por dia**. Para verificar manualmente:

```bash
kali-start --check-update
```

Para desativar:
```bash
kali-start --no-update-check
export KALI_INSTALLER_NO_UPDATE_CHECK=1
```

---

## Publicar / Nova versão

**Publicar o projeto:**
```bash
chmod +x scripts/publish.sh
./scripts/publish.sh
```

**Publicar nova versão (ex: 1.5.0):**
```bash
chmod +x scripts/release.sh
./scripts/release.sh 1.5.0
```
Ele atualiza VERSION, faz commit, push e cria a tag. O workflow `release.yml` cria a Release sozinha com .zip + .tar.gz.

**Workflows:**
- `workflows/ci.yml` → CI rápido
- `workflows/test.yml` → testa todo o projeto
- `workflows/release.yml` → roda ao criar tag `v*`, cria Release

Para ativar no GitHub:
```bash
mkdir -p .github/workflows
cp workflows/*.yml .github/workflows/
cp gitignore.txt .gitignore
git add . && git commit -m "chore: workflows" && git push
```

---

## Depois de instalar

```bash
proot-distro login kali
apt update && apt upgrade -y
apt install -y kali-tools-top10
docker run -it --rm kalilinux/kali-rolling
```

---

## Licença

MIT - Created by Mottz. Veja `LICENSE`.
