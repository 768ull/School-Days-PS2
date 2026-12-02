# Pipeline de tradução — School Days L×H (PS2)

## O que já sabemos sobre o disco

- A edição padrão japonesa é identificada como `SLPM-67015`.
- A edição limitada de primeira impressão é identificada como `INCH-0004`.
- As duas edições são listadas como DVD-9, lançadas em 17 de janeiro de 2008, e têm menus/jogo em japonês.
- O jogo é descrito pelo desenvolvedor como uma aventura de animação completa. O controle documentado inclui uma função para ativar/desativar legendas.

Fontes públicas consultadas: PSX Data Center (fichas `SLPM-67015` e `INCH-0004`) e página de produto da Regista. A análise de arquivos ainda precisa confirmar em qual formato os textos e recursos estão guardados.

## Pipeline técnico no Windows

1. Faça uma cópia de segurança da sua própria mídia original e mantenha a imagem em `private/School Days - LXH.iso` (ou passe o caminho para o script).
2. Instale 7-Zip, Python 3 e, quando chegar à etapa de gerar o patch, `xdelta3`.
3. Execute:

```powershell
.\scripts\verify-game-image.ps1
.\scripts\analyze-disc.ps1 -IsoPath 'private\School Days - LXH.iso'
python .\scripts\find-text-candidates.py .work\school-days\extracted .work\school-days\reports\text-candidates.csv
```

4. Revise o inventário e os candidatos. A busca automática não identifica texto compactado, criptografado ou desenhado diretamente nos vídeos.
5. Identifique o formato real dos arquivos que contêm texto e implemente um extrator/inseridor específico antes de traduzir em massa.
6. Registre as traduções em CSV, incluindo contexto e limites de bytes. Preserve placeholders, códigos de controle e ordem das opções.
7. Faça a reinserção numa cópia de trabalho, teste cada tela no PCSX2 e valide o fluxo de escolhas, salvamento, backlog e finais.
8. Gere um patch xdelta apenas depois de validar o resultado:

```powershell
.\scripts\create-translation-patch.ps1 -OriginalIso 'private\School Days - LXH.iso' -TranslatedIso '.work\School-Days-PTBR.iso'
```

## Compatibilidade entre versões

Não misture imagens de regiões/revisões diferentes. Antes de gerar um patch público, registre o serial interno, tamanho e SHA-256 do disco-fonte. O patch deve declarar exatamente qual imagem original aceita.

## Tradução e limitação importante

Não presuma que todo diálogo é uma string editável: esta edição é baseada em animação e voz. O inventário inicial vai mostrar a estrutura do disco. Se os diálogos estiverem incorporados em vídeo, será necessário estudar o formato dos vídeos e a sincronização de legendas; substituir apenas textos de menu não traduz as falas.

## Proteção dos dados

Arquivos de jogo, imagens ISO, BIOS, extrações e imagens traduzidas permanecem em diretórios locais ignorados pelo Git. O repositório deve conter ferramentas, documentação, tabelas de tradução de autoria própria e um patch revisado — não a imagem completa do jogo.
