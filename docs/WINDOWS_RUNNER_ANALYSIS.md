# Análise automática no Windows do GitHub Actions

O workflow `.github/workflows/analyze-original-disc.yml` roda em um runner Windows temporário. Ele é iniciado manualmente em **Actions → Analyze original School Days disc → Run workflow**.

## Informar a origem da imagem

Na tela **Run workflow**, há um campo chamado `image_url`. Você pode colar ali uma URL HTTPS direta para uma imagem de disco que tenha direito de usar. O workflow também aceita o secret `SCHOOL_DAYS_ISO_URL` como alternativa; o campo manual tem prioridade. Para um endereço temporário que dê acesso privado ao arquivo, prefira cadastrar um secret em **Settings → Secrets and variables → Actions** em vez de expô-lo no formulário da execução.

Opcionalmente, configure `SCHOOL_DAYS_ISO_SHA256` com o hash esperado para validar a integridade do arquivo.

Não use links de sites de ROMs não autorizados. **Atenção:** os endereços de catálogo como `romspure.cc/roms/...` e `romsfun.com/roms/...` são páginas do jogo, não links diretos para a imagem. O workflow agora identifica o caminho `/roms/` e informa que esse tipo de URL não serve como `image_url`. Ele não automatiza a navegação nem tenta contornar HTTP 403. O endereço precisa baixar diretamente uma imagem de disco autorizada, e não uma página HTML ou uma página que dependa de login/cookies.

## Conferir se baixou

1. Abra a execução mais recente na aba **Actions**.
2. Em **Artifacts**, baixe `school-days-download-status`.
3. Abra `download-status.txt` ou `download-status.json`.

Estados:

- `HTTP 403 (Forbidden)`: a origem recusou o pedido do runner. Isso é uma recusa do servidor remoto, não uma falha do script de extração. Não tente contornar bloqueios de acesso; use uma origem autorizada que permita download HTTPS direto.

- `DOWNLOAD_STATUS=DOWNLOADED`: o runner baixou um arquivo maior que 1 MiB e calculou o SHA-256; se o secret de hash existir, ele também foi conferido.
- `DOWNLOAD_STATUS=NOT_DOWNLOADED`: nenhum arquivo válido foi baixado. `REASON` mostra o motivo exato.

O relatório registra também os resultados da extração e da procura de textos (`EXTRACTION_STEP` e `TEXT_SCAN_STEP`). O workflow fica vermelho se o download ou o processamento falhar, mas o artefato de status é enviado antes.

## Trabalho executado pelo servidor

- Baixa a imagem para o runner Windows temporário.
- Registra resultado, host, tamanho e SHA-256.
- Localiza/instala 7-Zip e tenta extrair o disco.
- Gera inventário de arquivos e busca strings candidatas em CP932/Shift-JIS e UTF-16LE.
- Publica apenas relatórios técnicos; não publica a ISO, os arquivos extraídos nem as falas encontradas.
- Apaga a imagem e os arquivos extraídos do runner no encerramento.

## Limites

O scanner é uma triagem inicial. Não detecta automaticamente texto compactado, criptografado ou incorporado diretamente aos vídeos. O inventário do disco orientará a criação de parsers específicos.

O runner Windows é descartável e existe apenas durante a execução; não é uma VM permanente no repositório.
