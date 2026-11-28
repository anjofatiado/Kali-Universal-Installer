# Changelog

## [1.4.1] - 2026-11-28

### Removido
- Todos os emojis que atrapalham na execucao
- Emojis do README.md (titulos, listas e aviso)
- Simbolos de check e X do src/utils.sh, trocados por [OK] e [X]
- Simbolo de estrela do README.md

### Alterado
- scripts/test.sh agora verifica que nao tem emoji no projeto


## [1.4.0] - 2026-11-28

### Adicionado
- Instalacao via curl do GitHub com raw.githubusercontent.com
- Comando `kali-start` para iniciar tudo
- Arquivo `kali-start` na raiz do repo
- `install.sh` agora funciona via curl: baixa o ZIP, instala e cria `kali-start` no PATH
- `install.sh --install` instala `kali-start` em `~/.local/bin` ou `$PREFIX/bin` no Termux
- `src/utils.sh` com `detect_bin_dir` e `install_kali_start`
- Atualizacao automatica tambem reinstala `kali-start`

### Alterado
- `install.sh --help` mostra o comando curl + `kali-start`
- `status` mostra onde esta o `kali-start`
- `scripts/release.sh` inclui `kali-start` no commit
- `workflows/release.yml` inclui `kali-start` no ZIP

## [1.3.0] - 2026-11-28

### Adicionado
- workflows/test.yml que testa todo o projeto
- scripts/test.sh para rodar a suite completa localmente
- Teste de sintaxe, ShellCheck, YAML, estrutura, funcional e matriz Ubuntu
- Teste que garante codigo sem comentarios

### Alterado
- workflows/ci.yml atualizado para rodar scripts/test.sh
- workflows/release.yml atualizado para testar antes de publicar
- Todo o codigo reescrito sem comentarios, limpo, estruturado e humano
- scripts/publish.sh e scripts/release.sh atualizados para incluir test.yml

## [1.2.0] - 2026-11-28

### Adicionado
- Novo nome oficial: Kali Universal Installer
- Repo oficial: cobrarei/Kali-Universal-Installer
- Estrutura em pastas: src/, scripts/, workflows/, docs/
- Novo banner: Kali Installer Universal em ASCII + Dragao do lado, tudo em VERMELHO
- Abaixo do banner: Created by Mottz em ROXO
- `src/banner.sh` separado para o banner
- `src/utils.sh`, `src/updater.sh`, `src/installer.sh` separados

### Alterado
- `install.sh` agora e um orquestrador que carrega os modulos de src/
- `publish.sh` e `release.sh` movidos para scripts/

## [1.1.0] - 2026-11-28

### Adicionado
- Sistema de verificacao de atualizacao (--check-update, --update, opcao 8)
- Checagem automatica silenciosa 1x por dia
- Arquivo VERSION como fonte unica da versao
- Workflows: ci.yml (testes) e release.yml (publicar Release automatica)
- Helper scripts/release.sh

## [1.0.0] - 2026-11-28

### Adicionado
- Instalador universal com menu interativo
- Suporte Termux via proot-distro e NetHunter
- Suporte Docker (Ubuntu / Debian / Arch / Fedora)
- Ferramentas Kali no Ubuntu/Debian com pin do repositorio
- Guia VM / PC / WSL
