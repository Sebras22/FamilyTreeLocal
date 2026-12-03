param(
    [switch]$SkipBuild,
    [switch]$Desktop
)

$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$target = Join-Path $env:LOCALAPPDATA "Programs\Arbora"
$menu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Arbora.lnk"

if (-not $SkipBuild) {
    Push-Location $root
    try {
        npm install
        if ($LASTEXITCODE -ne 0) { throw "npm install a échoué." }
        npm run build
        if ($LASTEXITCODE -ne 0) { throw "La compilation a échoué." }
    } finally {
        Pop-Location
    }
}

$dist = Join-Path $root "dist"
if (-not (Test-Path (Join-Path $dist "index.html"))) { throw "dist est introuvable : lancez sans -SkipBuild." }

if (Test-Path $target) { Remove-Item $target -Recurse -Force }
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item $dist (Join-Path $target "web") -Recurse
Copy-Item (Join-Path $PSScriptRoot "serve.ps1") $target
Copy-Item (Join-Path $PSScriptRoot "uninstall.ps1") $target
Copy-Item (Join-Path $PSScriptRoot "arbora.ico") (Join-Path $target "arbora.ico")

function New-Shortcut($path) {
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut($path)
    $link.TargetPath = "powershell.exe"
    $link.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$(Join-Path $target 'serve.ps1')`""
    $link.WorkingDirectory = $target
    $link.IconLocation = Join-Path $target "arbora.ico"
    $link.Description = "Arbora"
    $link.Save()
}

New-Shortcut $menu
if ($Desktop) { New-Shortcut (Join-Path ([Environment]::GetFolderPath("Desktop")) "Arbora.lnk") }

Write-Host "Arbora est installé dans $target"
Write-Host "Lancez-le depuis le menu Démarrer : il s'ouvre dans Chrome."
