# Análise automática no Windows do GitHub Actions

O workflow `.github/workflows/analyze-original-disc.yml` é executado em um runner Windows temporário. Ele pode ser iniciado manualmente em Actions e também é acionado quando seu próprio arquivo de workflow é atualizado na branch `main`.

## Como conferir se baixou

1. Abra **Actions** no repositório.
2. Selecione a execução **Analyze original School Days disc** mais recente.
3. Abra **Artifacts** e procure `school-days-download-status`.
4. Baixe o ZIP e abra `download-status.txt` ou `download-status.json`.

Os estados possíveis são:

- `DOWNLOAD_STATUS=DOWNLOADED`: o servidor baixou um arquivo maior que 1 MiB e calculou seu SHA-256. Se o secret de hash foi configurado, também conferiu a integridade.
- `DOWNLOAD_STATUS=NOT_DOWNLOADED`: o download não foi concluído. O campo `REASON` informa o motivo, por exemplo, ausência do secret, link não HTTPS, página HTML em vez da ISO ou falha no download.

O relatório também registra o resultado da extração e da procura de textos japoneses (`EXTRACTION_STEP` e `TEXT_SCAN_STEP`). O workflow fica vermelho quando o download ou uma etapa de processamento falha, mas o artefato de status é enviado antes do encerramento.

## Configurar a origem privada da imagem

1. Disponibilize uma imagem de disco feita a partir de uma mídia original que você possua, em um armazenamento privado que forneça um link direto HTTPS para download.
2. No GitHub, abra **Settings → Secrets and variables → Actions → New repository secret**.
3. Crie o secret `SCHOOL_DAYS_ISO_URL` com o link direto. O endereço fica guardado como secret; não o coloque no README, em Issues ou no código.
4. Opcionalmente, crie `SCHOOL_DAYS_ISO_SHA256` com o hash SHA-256 esperado.

Não use links de sites de ROMs não autorizados. Links que exigem sessão/cookies ou retornam HTML em vez do arquivo não funcionarão.

## O que o servidor faz

- Baixa a imagem para o runner Windows temporário.
- Registra sucesso/falha, host de origem, tamanho e SHA-256.
- Localiza/instala 7-Zip e tenta extrair o conteúdo do disco.
- Inventaria arquivos e procura sequências candidatas em CP932/Shift-JIS e UTF-16LE.
- Salva apenas relatórios técnicos no artefato. A ISO, arquivos extraídos e falas encontradas não são publicados.
- Remove a imagem e a pasta extraída do runner ao terminar.

## Limites

O scanner é uma triagem inicial. Não identifica automaticamente texto compactado, criptografado ou incorporado diretamente aos vídeos. Depois de obter o inventário, será necessário criar um parser específico para os formatos encontrados.

O runner Windows é descartável e existe somente durante a execução; não é uma VM permanente no repositório.
