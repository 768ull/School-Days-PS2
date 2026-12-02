# School Days — Projeto PS2

Este repositório é a base do projeto relacionado a **School Days: L×H (PlayStation 2)**.

> **Aviso:** o repositório não distribui o jogo, imagens de disco, BIOS ou outros arquivos protegidos por direitos autorais. A imagem do jogo precisa ser extraída pelo próprio usuário de uma mídia original que possua e permanecer fora deste repositório público.

## Estrutura

- `docs/LEGAL_GAME_IMAGE.md`: orientações para preparar uma cópia local da mídia.
- `scripts/verify-game-image.ps1`: valida a presença de uma imagem local e calcula seu SHA-256.
- `private/`: diretório local para a imagem do jogo; é ignorado pelo Git e não será enviado ao GitHub.

## Verificar uma imagem local no Windows

Coloque sua imagem extraída legalmente em:

```text
private/School Days - LXH.iso
```

No PowerShell, na raiz do projeto, execute:

```powershell
.\scripts\verify-game-image.ps1
```

O script apenas verifica o arquivo e calcula seu hash. Ele não baixa, copia, modifica nem envia o jogo.

## Próximos passos do projeto

A implementação específica (por exemplo, integração com emulador, launcher ou ferramenta de análise) deve ser definida antes de adicionar código dependente de uma plataforma. Não inclua a ISO em commits, releases públicos ou artefatos públicos.
