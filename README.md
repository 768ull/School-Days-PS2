# School Days — Projeto PS2

Este repositório é a base do projeto relacionado a **School Days: L×H (PlayStation 2)**.

> **Aviso:** o repositório não distribui o jogo, imagens de disco ou BIOS. Use uma imagem extraída de uma mídia original que você possua e mantenha-a fora deste repositório público.

## Estrutura

- `docs/LEGAL_GAME_IMAGE.md`: orientações para preparar uma imagem local.
- `scripts/verify-game-image.ps1`: valida a presença da imagem e calcula seu SHA-256.
- `scripts/run-school-days.ps1`: inicia a imagem local no PCSX2 instalado no Windows.
- `.github/workflows/windows-checks.yml`: valida scripts e o verificador em um runner Windows temporário.
- `private/`: diretório local para a imagem; é ignorado pelo Git.

## Executar no Windows

1. Instale o PCSX2 por meio do [site oficial](https://pcsx2.net/).
2. Configure uma BIOS de PS2 obtida legalmente do seu próprio console.
3. Coloque sua imagem em `private/School Days - LXH.iso`.
4. Na raiz do repositório, execute:

```powershell
.\scripts\verify-game-image.ps1
.\scripts\run-school-days.ps1 -Fullscreen
```

Para indicar onde está o executável do emulador:

```powershell
.\scripts\run-school-days.ps1 -PCSX2Path 'C:\Emulators\PCSX2\pcsx2-qt.exe' -Fullscreen
```

O launcher não baixa nem altera o jogo. A linha de comando usada para abrir a imagem segue a documentação oficial do PCSX2.

## Automação Windows

O workflow em `.github/workflows/windows-checks.yml` usa `windows-latest` para validar os scripts. Esse runner é provisionado temporariamente durante cada execução; não é uma máquina virtual permanente guardada dentro do repositório e não recebe nem baixa a ROM.

## Proteção da imagem

Os formatos de imagem estão excluídos pelo `.gitignore`. Não adicione ISO, BIOS ou arquivos do jogo em commits, releases ou artefatos públicos.
