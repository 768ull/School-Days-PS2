param(
    [string]$ImagePath = "private/School Days - LXH.iso",
    [string]$PCSX2Path = '',
    [switch]$Fullscreen
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$resolvedImage = Join-Path $repoRoot $ImagePath

if (-not (Test-Path -LiteralPath $resolvedImage -PathType Leaf)) {
    throw "Imagem do jogo não encontrada: $resolvedImage. Consulte docs/LEGAL_GAME_IMAGE.md."
}

$extension = [IO.Path]::GetExtension($resolvedImage).ToLowerInvariant()
if ($extension -notin @(".iso", ".chd")) {
    throw "Este launcher aceita .iso ou .chd. Para outros formatos, use o PCSX2 diretamente."
}

if ([string]::IsNullOrWhiteSpace($PCSX2Path)) {
    $command = Get-Command 'pcsx2-qt.exe' -ErrorAction SilentlyContinue
    if (-not $command) { $command = Get-Command 'pcsx2.exe' -ErrorAction SilentlyContinue }
    if ($command) {
        $PCSX2Path = $command.Source
    } else {
        $candidates = @(
            (Join-Path $env:ProgramFiles 'PCSX2pcsx2-qt.exe'),
            (Join-Path $env:ProgramFiles 'PCSX2pcsx2.exe'),
            (Join-Path ${env:ProgramFiles(x86)} 'PCSX2pcsx2-qt.exe')
        )
        $PCSX2Path = $candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
    }
}

if ([string]::IsNullOrWhiteSpace($PCSX2Path) -or -not (Test-Path -LiteralPath $PCSX2Path -PathType Leaf)) {
    throw "PCSX2 não encontrado. Instale-o pelo site oficial ou informe -PCSX2Path com o caminho do executável."
}

$arguments = @()
if ($Fullscreen) { $arguments += '-fullscreen' }
$arguments += '--'
$arguments += $resolvedImage

Write-Host 'Iniciando School Days no PCSX2...'
Write-Host ('Emulador: {0}' -f $PCSX2Path)
Write-Host ('Imagem: {0}' -f $resolvedImage)
& $PCSX2Path @arguments
