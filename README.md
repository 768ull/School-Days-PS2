# School Days — Projeto PS2 / Tradução PT-BR

Projeto de engenharia reversa, localização e criação de um patch em português brasileiro para **School Days L×H (PlayStation 2)**.

> O repositório não distribui o jogo, imagens de disco, BIOS nem recursos originais. Use uma cópia de segurança da sua própria mídia e mantenha imagens e extrações no computador/armazenamento privado.

## Versões japonesas conhecidas

| Edição | Identificador |
|---|---|
| Edição padrão | `SLPM-67015` |
| Primeira impressão / edição limitada | `INCH-0004` |

Não misture revisões. O inventário precisa confirmar o serial do disco antes de qualquer patch.

## Fazer o servidor Windows analisar o disco

O workflow [Analyze original School Days disc](.github/workflows/analyze-original-disc.yml) usa um runner Windows temporário para baixar uma imagem autorizada, extrair o disco e procurar arquivos que possam conter texto japonês. Ao clicar em **Actions → Analyze original School Days disc → Run workflow**, informe a URL HTTPS direta no campo `image_url` ou configure o secret `SCHOOL_DAYS_ISO_URL`. Cada execução publica `school-days-download-status` com `DOWNLOADED`/`NOT_DOWNLOADED` e o motivo. Abra **Artifacts** para conferir.

Configure o secret `SCHOOL_DAYS_ISO_URL` com um link direto HTTPS para uma imagem que você tenha direito de usar. Opcionalmente, configure `SCHOOL_DAYS_ISO_SHA256` com o hash esperado. Depois, abra **Actions → Analyze original School Days disc → Run workflow**.

O workflow devolve apenas relatórios técnicos (serial, hashes, inventário e contagem de candidatos por arquivo). Ele não publica nem armazena a ISO, os arquivos extraídos ou as falas detectadas. Consulte [o guia do runner](docs/WINDOWS_RUNNER_ANALYSIS.md) e o [procedimento específico para resolver HTTP 403](docs/RESOLVER-403.md).

## Pipeline local alternativo

Com 7-Zip e Python 3 instalados, uma imagem local pode ser analisada com:

```powershell
.\scripts\verify-game-image.ps1 -ImagePath 'private\School Days - LXH.iso'
.\scripts\analyze-disc.ps1 -IsoPath 'private\School Days - LXH.iso'
python .\scripts\find-text-candidates.py .work\school-days\extracted .work\school-days\reports\text-candidates.csv
```

Consulte [o fluxo completo de tradução](docs/TRANSLATION_WORKFLOW.md).

## Executar no PCSX2

Com PCSX2 instalado e BIOS obtida legalmente do seu próprio console:

```powershell
.\scripts\run-school-days.ps1 -ImagePath 'private\School Days - LXH.iso' -Fullscreen
```

## Proteção dos dados

ISO, BIOS, arquivos extraídos e imagens modificadas permanecem fora do Git. O projeto deve compartilhar ferramentas, documentação, traduções originais e, após testes, um patch compatível com a revisão exata do disco — nunca a imagem integral do jogo.
