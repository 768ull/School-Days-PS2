# School Days — Projeto PS2 / Tradução PT-BR

Projeto de engenharia reversa, localização e criação de um patch em português brasileiro para **School Days L×H (PlayStation 2)**.

> O repositório não distribui o jogo, imagens de disco, BIOS nem recursos originais. Use uma cópia de segurança da sua própria mídia e mantenha imagens e extrações no computador local.

## Versões japonesas conhecidas

| Edição | Identificador |
|---|---|
| Edição padrão | `SLPM-67015` |
| Primeira impressão / edição limitada | `INCH-0004` |

Não misture revisões. O inventário local deve confirmar o serial do disco antes de qualquer patch. As edições foram catalogadas como DVD-9 e o jogo possui menus em japonês.

## Pipeline inicial de tradução

1. Instale 7-Zip e Python 3 no Windows.
2. Coloque sua imagem original em `private/School Days - LXH.iso`.
3. Execute:

```powershell
.\scripts\verify-game-image.ps1
.\scripts\analyze-disc.ps1 -IsoPath 'private\School Days - LXH.iso'
python .\scripts\find-text-candidates.py .work\school-days\extracted .work\school-days\reports\text-candidates.csv
```

4. Revise `disc-file-inventory.csv`, `disc-summary.json` e `text-candidates.csv`. A busca é preliminar: arquivos compactados/criptografados e texto incorporado a vídeos exigem análise específica.
5. Registre as traduções em `translation/strings-template.csv`, preserve códigos de controle e teste menus, escolhas, backlog, salvamentos e finais.
6. Quando existir uma imagem traduzida testada, gere um patch local com `scripts/create-translation-patch.ps1`.

Consulte [o fluxo completo](docs/TRANSLATION_WORKFLOW.md).

## Executar a imagem original ou traduzida

Com PCSX2 instalado e BIOS obtida legalmente do seu próprio console, use:

```powershell
.\scripts\run-school-days.ps1 -ImagePath 'private\School Days - LXH.iso' -Fullscreen
```

## Automação

O workflow `.github/workflows/windows-checks.yml` valida sintaxe e testes pequenos em um runner Windows temporário. Ele não baixa nem recebe a imagem do jogo.

## O que ainda precisa ser analisado

School Days L×H é apresentado como uma aventura de animação completa. Antes de traduzir os diálogos, precisamos verificar no disco se eles estão em scripts/texto, em recursos compactados ou incorporados nos vídeos. Menus e escolhas são os primeiros alvos; legendas de diálogos dependem da estrutura real dos recursos.

## Privacidade e direitos autorais

ISO, BIOS, assets extraídos e imagens modificadas são ignorados pelo Git. O projeto compartilha ferramentas, documentação, traduções originais e, após revisão, apenas um patch compatível com a revisão de origem — nunca a imagem integral do jogo.
