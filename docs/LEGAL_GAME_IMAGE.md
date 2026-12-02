# Preparar a mídia do jogo

Este projeto não baixa nem redistribui cópias de School Days.

1. Use uma mídia original de PlayStation 2 que você possua e um leitor compatível.
2. Faça uma cópia de segurança da própria mídia com uma ferramenta local apropriada.
3. Salve a imagem resultante como `private/School Days - LXH.iso`.
4. Execute `./scripts/verify-game-image.ps1` no PowerShell para conferir o arquivo e registrar o SHA-256.
5. Mantenha a imagem fora do Git. O repositório é público e o arquivo está excluído pelo `.gitignore`.

A possibilidade de fazer uma cópia privada depende das leis aplicáveis no seu país. Não use imagens obtidas de sites não autorizados e não publique a imagem em commits, releases ou artefatos públicos.

## Sobre a máquina virtual

Até este commit, o repositório não contém configuração de VM nem workflow de Windows. Um runner Windows do GitHub Actions, quando configurado, é um ambiente temporário de automação; não é uma VM permanente que fica armazenada dentro do repositório.
