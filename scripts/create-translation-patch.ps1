[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$OriginalIso,
    [Parameter(Mandatory = $true)][string]$TranslatedIso,
    [string]$PatchPath = "dist/School-Days-PTBR.xdelta",
    [string]$XdeltaPath = ''
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$original = (Resolve-Path -LiteralPath $OriginalIso).Path
$translated = (Resolve-Path -LiteralPath $TranslatedIso).Path
if ((Get-Item -LiteralPath $original).Length -ne (Get-Item -LiteralPath $translated).Length) {
    Write-Warning 'As imagens têm tamanhos diferentes. Isso pode ser válido, mas confirme a estrutura antes de distribuir o patch.'
}

if ([string]::IsNullOrWhiteSpace($XdeltaPath)) {
    $command = Get-Command 'xdelta3.exe' -ErrorAction SilentlyContinue
    if (-not $command) { $command = Get-Command 'xdelta3' -ErrorAction SilentlyContinue }
    if ($command) { $XdeltaPath = $command.Source }
}
if (-not $XdeltaPath -or -not (Test-Path -LiteralPath $XdeltaPath -PathType Leaf)) {
    throw 'xdelta3 não encontrado. Instale o xdelta3 ou informe -XdeltaPath.'
}

$patchFull = Join-Path $repoRoot $PatchPath
$patchDir = Split-Path -Parent $patchFull
New-Item -ItemType Directory -Force -Path $patchDir | Out-Null
if (Test-Path -LiteralPath $patchFull) { Remove-Item -LiteralPath $patchFull -Force }

Write-Host 'Gerando patch binário entre a imagem original e a imagem traduzida...'
& $XdeltaPath -e -s $original $translated $patchFull
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $patchFull -PathType Leaf)) {
    throw 'xdelta3 não conseguiu gerar o patch.'
}
$hash = Get-FileHash -LiteralPath $patchFull -Algorithm SHA256
Write-Host ('Patch criado: {0}' -f $patchFull)
Write-Host ('Tamanho: {0:N0} bytes' -f (Get-Item -LiteralPath $patchFull).Length)
Write-Host ('SHA-256: {0}' -f $hash.Hash)
Write-Host 'Não envie a ISO original ou traduzida ao repositório. Distribua somente um patch revisado e teste-o contra a revisão exata do disco.'
