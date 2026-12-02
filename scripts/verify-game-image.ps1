param(
    [string]$ImagePath = "private/School Days - LXH.iso"
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$fullPath = Join-Path $repoRoot $ImagePath

if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
    Write-Error "Imagem não encontrada: $fullPath"
    Write-Host "Coloque sua cópia local em: $ImagePath"
    exit 1
}

$file = Get-Item -LiteralPath $fullPath
$extension = $file.Extension.ToLowerInvariant()

if ($extension -notin @(".iso", ".bin", ".chd")) {
    Write-Error "Formato não reconhecido. Use uma imagem .iso, .bin ou .chd."
    exit 1
}

$hash = Get-FileHash -LiteralPath $fullPath -Algorithm SHA256

Write-Host "Imagem encontrada: $($file.Name)"
Write-Host ("Tamanho: {0:N0} bytes" -f $file.Length)
Write-Host "SHA-256: $($hash.Hash)"
Write-Host "Verificação concluída. Nenhum arquivo foi enviado ou modificado."
