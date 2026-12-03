param(
    [switch]$RemoveData
)

$ErrorActionPreference = "Stop"

$target = Join-Path $env:LOCALAPPDATA "Programs\Arbora"
$data = Join-Path $env:LOCALAPPDATA "Arbora"
$menu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Arbora.lnk"
$desktop = Join-Path ([Environment]::GetFolderPath("Desktop")) "Arbora.lnk"

foreach ($link in $menu, $desktop) {
    if (Test-Path $link) { Remove-Item $link -Force }
}

$self = $MyInvocation.MyCommand.Path
if ($self -and $self.StartsWith($target)) {
    $copy = Join-Path $env:TEMP "arbora-uninstall.ps1"
    Copy-Item $self $copy -Force
    $arguments = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $copy)
    if ($RemoveData) { $arguments += "-RemoveData" }
    Start-Process powershell -ArgumentList $arguments
    return
}

if (Test-Path $target) { Remove-Item $target -Recurse -Force }

if ($RemoveData) {
    if (Test-Path $data) { Remove-Item $data -Recurse -Force }
    Write-Host "Données supprimées."
} else {
    Write-Host "Vos arbres (profil Chrome d'Arbora) sont conservés. Utilisez -RemoveData pour les supprimer."
}

Write-Host "Arbora est désinstallé."
