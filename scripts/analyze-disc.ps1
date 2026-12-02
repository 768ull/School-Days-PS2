[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$IsoPath,
    [string]$Workspace = ".work/school-days",
    [string]$SevenZipPath = ''
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$isoFull = (Resolve-Path -LiteralPath $IsoPath).Path

if ([string]::IsNullOrWhiteSpace($SevenZipPath)) {
    $sevenZip = Get-Command '7z.exe' -ErrorAction SilentlyContinue
    if (-not $sevenZip) { $sevenZip = Get-Command '7zz.exe' -ErrorAction SilentlyContinue }
    if ($sevenZip) { $SevenZipPath = $sevenZip.Source }
}
if ([string]::IsNullOrWhiteSpace($SevenZipPath)) {
    $candidates = @(
        (Join-Path $env:ProgramFiles '7-Zip\7z.exe'),
        (Join-Path ${env:ProgramFiles(x86)} '7-Zip\7z.exe')
    )
    $SevenZipPath = $candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
}
if (-not $SevenZipPath -or -not (Test-Path -LiteralPath $SevenZipPath -PathType Leaf)) {
    throw '7-Zip não encontrado. Instale o 7-Zip e execute novamente, ou informe -SevenZipPath.'
}

$workspaceFull = Join-Path $repoRoot $Workspace
$extractDir = Join-Path $workspaceFull 'extracted'
$reportsDir = Join-Path $workspaceFull 'reports'
New-Item -ItemType Directory -Force -Path $extractDir, $reportsDir | Out-Null

Write-Host 'Calculando SHA-256 da imagem original...'
$isoHash = Get-FileHash -LiteralPath $isoFull -Algorithm SHA256
$isoInfo = Get-Item -LiteralPath $isoFull
$isoHash | Select-Object Algorithm, Hash, Path | Export-Csv -NoTypeInformation -Encoding utf8 -Path (Join-Path $reportsDir 'source-image-hash.csv')

Write-Host 'Extraindo o conteúdo para a pasta de trabalho local...'
& $SevenZipPath x $isoFull "-o$extractDir" -y
if ($LASTEXITCODE -ne 0) { throw "7-Zip falhou ao extrair a imagem (exit code $LASTEXITCODE)." }

$files = Get-ChildItem -LiteralPath $extractDir -File -Recurse | ForEach-Object {
    [pscustomobject]@{
        RelativePath = $_.FullName.Substring($extractDir.Length).TrimStart('\','/')
        Extension = $_.Extension.ToLowerInvariant()
        SizeBytes = $_.Length
        SHA256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
}
$files | Sort-Object RelativePath | Export-Csv -NoTypeInformation -Encoding utf8 -Path (Join-Path $reportsDir 'disc-file-inventory.csv')

$systemFiles = Get-ChildItem -LiteralPath $extractDir -Filter 'SYSTEM.CNF' -File -Recurse
$serials = @()
foreach ($systemFile in $systemFiles) {
    $content = Get-Content -LiteralPath $systemFile.FullName -Raw
    foreach ($match in [regex]::Matches($content, '(?i)(SLPM|INCH)[_\- ]?\d{3,5}(?:[._\-]\d{1,2})?')) {
        $serials += $match.Value.ToUpperInvariant()
    }
}
[pscustomobject]@{
    SourceFile = $isoFull
    SizeBytes = $isoInfo.Length
    SHA256 = $isoHash.Hash
    DetectedSerials = (($serials | Sort-Object -Unique) -join '; ')
    ExtractedFiles = @($files).Count
    ExtractedDirectory = $extractDir
} | ConvertTo-Json -Depth 4 | Set-Content -Encoding utf8 -Path (Join-Path $reportsDir 'disc-summary.json')

Write-Host 'Inventário concluído.'
Write-Host ('Arquivos extraídos: {0}' -f @($files).Count)
Write-Host ('Relatórios: {0}' -f $reportsDir)
Write-Host 'Próximo passo: examine os arquivos e rode find-text-candidates.py para localizar texto japonês não compactado.'
