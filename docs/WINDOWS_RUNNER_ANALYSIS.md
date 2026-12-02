# Análise automática no Windows do GitHub Actions

O workflow `.github/workflows/analyze-original-disc.yml` executa a extração e a análise em um runner Windows temporário. Você não precisa extrair os arquivos manualmente no celular.

## Preparar a origem privada da imagem

1. Disponibilize uma imagem de disco feita a partir de uma mídia original que você possua, em um armazenamento privado que forneça um link direto HTTPS para download.
2. No GitHub, abra **Settings → Secrets and variables → Actions → New repository secret**.
3. Crie o secret `SCHOOL_DAYS_ISO_URL` com o link direto de download. O link fica guardado como secret e não deve ser colocado no README, em Issues ou no código.
4. Opcionalmente, crie `SCHOOL_DAYS_ISO_SHA256` com o hash SHA-256 esperado para que o workflow confira a integridade do download.

Não use links de sites de ROMs não autorizados. Links que exigem sessão/cookies ou que retornam uma página HTML em vez do arquivo não funcionarão. O arquivo precisa ser uma imagem de disco baixável diretamente por HTTPS.

## Iniciar o trabalho do servidor

1. Abra a aba **Actions** do repositório.
2. Selecione **Analyze original School Days disc**.
3. Clique em **Run workflow** e confirme a branch `main`.
4. Quando terminar, baixe o artefato `school-days-disc-analysis`.

## O que o servidor faz

- Baixa a imagem privada para o runner Windows temporário.
- Confere o tamanho e calcula SHA-256; também verifica o hash esperado se o secret opcional estiver configurado.
- Instala/localiza 7-Zip e extrai o conteúdo do disco.
- Identifica `SYSTEM.CNF`, inventaria arquivos, tamanhos e hashes.
- Procura sequências candidatas de texto japonês em CP932/Shift-JIS e UTF-16LE.
- Publica somente relatórios técnicos: resumo do disco, inventário, hash da imagem e contagem/localização de candidatos por arquivo.

Por segurança, o artefato **não contém a ISO, os arquivos extraídos nem as falas japonesas encontradas**. O arquivo temporário e a pasta extraída são removidos do runner ao final. O artefato de relatórios expira em sete dias.

## Limites

O scanner é uma triagem inicial. Não identifica automaticamente texto compactado, criptografado ou incorporado diretamente aos vídeos. Depois de obter o inventário, será necessário criar um parser específico para os formatos que aparecerem no disco.

O runner Windows é descartável e existe somente durante a execução do workflow. Ele não é uma VM permanente dentro do repositório.
