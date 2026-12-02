# Resolver a falha HTTP 403 no Analyze original School Days disc

## Diagnóstico confirmado

As URLs compartilhadas de RomsPure e RomsFun são páginas de catálogo em caminhos `/roms/...`; não são URLs diretas de arquivos de imagem de disco. A execução anterior tentou abrir a página do RomsPure e recebeu `HTTP 403 (Forbidden)`. Isso aconteceu antes de qualquer extração. Não é erro do PowerShell, do Python, do 7-Zip ou do scanner japonês.

O workflow atual valida endereços com caminho `/roms/` antes de tentar o download e explica que uma página de catálogo não é uma imagem. Ele não automatiza a navegação do site, não simula um navegador para contornar o bloqueio e não tenta contornar o HTTP 403.

## Caminho concreto para continuar sem extrair no celular

1. Obtenha uma imagem de disco a partir de uma mídia original sua, ou de uma fonte que tenha autorização para fornecer o arquivo. Não use as páginas de catálogo como URL de download.
2. Guarde essa imagem em um armazenamento privado sob seu controle que ofereça uma **URL HTTPS direta e temporária de download** (por exemplo, um link assinado de leitura de um armazenamento de objetos). A URL precisa retornar os bytes do arquivo, não uma página HTML de visualização.
3. No GitHub, abra `768ull/School-Days-PS2` → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**.
4. Crie o secret `SCHOOL_DAYS_ISO_URL` e cole nele a URL HTTPS direta. Não coloque um link de catálogo, uma página de preview ou uma URL que exija cookies de uma sessão do navegador.
5. Opcionalmente, crie `SCHOOL_DAYS_ISO_SHA256` com o SHA-256 esperado da imagem. Isso permite conferir que o arquivo baixado é exatamente o arquivo fornecido.
6. Abra **Actions** → **Analyze original School Days disc** → **Run workflow**. Deixe o campo `image_url` vazio para usar o secret. Se preencher esse campo, ele terá prioridade sobre o secret.
7. Abra o artefato `school-days-download-status` da execução. O relatório precisa mostrar `DOWNLOAD_STATUS=DOWNLOADED`, `EXTRACTION_STEP=success` e `TEXT_SCAN_STEP=success` para confirmar que a extração e a busca terminaram.

## Como interpretar a próxima falha

- `HTTP 403`: o servidor que hospeda o arquivo recusou o runner; gere uma URL direta autorizada que permita o download pelo servidor.
- `404`: o endereço expirou, está incorreto ou o arquivo foi removido.
- `401`: o armazenamento exige autenticação; use uma URL assinada de leitura ou um mecanismo de autenticação suportado pelo provedor, sem expor credenciais nos logs.
- `DOWNLOAD_STATUS=DOWNLOADED`, mas `EXTRACTION_STEP=failure`: o arquivo foi baixado, mas não pôde ser extraído como imagem/arquivo suportado; precisamos olhar o log da etapa de extração.
- `EXTRACTION_STEP=success`, mas `TEXT_SCAN_STEP=failure`: o problema está no scanner de texto, não na origem nem no download.

## O que não deve ser feito

- Não reutilize `https://romspure.cc/roms/sony-playstation-2/school-days-lxh/` ou `https://romsfun.com/roms/playstation-2/school-days-lxh.html` no campo `image_url`: são páginas, não arquivos de imagem.
- Não tente resolver um `403` adicionando cabeçalhos falsos, cookies de sessão ou técnicas para contornar a proteção do site.
- Não envie a ISO, a BIOS ou os arquivos extraídos para este repositório público. O workflow processa tudo no runner temporário e guarda apenas relatórios técnicos.

## Resultado esperado

Com uma URL direta autorizada, o runner Windows baixa a imagem, calcula o SHA-256, extrai o conteúdo, inventaria os arquivos e procura strings candidatas em CP932/Shift-JIS e UTF-16LE. Só depois desse resultado será possível identificar os formatos reais dos textos e implementar um extrator/inseridor específico para a tradução PT-BR.
