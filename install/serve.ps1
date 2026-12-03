$ErrorActionPreference = "Stop"

$port = 3100
$url = "http://127.0.0.1:$port/"
$web = Join-Path $PSScriptRoot "web"
$profile = Join-Path $env:LOCALAPPDATA "Arbora\profile"

$candidates = @(
    (Join-Path $env:ProgramFiles "Google\Chrome\Application\chrome.exe"),
    (Join-Path ${env:ProgramFiles(x86)} "Google\Chrome\Application\chrome.exe"),
    (Join-Path $env:LOCALAPPDATA "Google\Chrome\Application\chrome.exe")
)
$chrome = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chrome) { throw "Google Chrome est introuvable." }

$types = @{
    ".html" = "text/html; charset=utf-8"; ".js" = "text/javascript; charset=utf-8"
    ".css" = "text/css; charset=utf-8"; ".json" = "application/json; charset=utf-8"
    ".svg" = "image/svg+xml"; ".png" = "image/png"; ".jpg" = "image/jpeg"; ".webp" = "image/webp"
    ".ico" = "image/x-icon"; ".woff" = "font/woff"; ".woff2" = "font/woff2"; ".txt" = "text/plain; charset=utf-8"
}
$csp = "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'none'; frame-ancestors 'none'"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($url)
$owner = $true
try { $listener.Start() } catch { $owner = $false }

$app = Start-Process $chrome -ArgumentList "--user-data-dir=`"$profile`"", "--app=$url", "--no-first-run", "--no-default-browser-check" -PassThru

if (-not $owner) { return }

$rootPath = [System.IO.Path]::GetFullPath($web)
try {
    while (-not $app.HasExited) {
        $pending = $listener.BeginGetContext($null, $null)
        while (-not $pending.AsyncWaitHandle.WaitOne(500)) {
            if ($app.HasExited) { return }
        }
        $context = $listener.EndGetContext($pending)
        try {
            $relative = [System.Uri]::UnescapeDataString($context.Request.Url.AbsolutePath).TrimStart("/")
            $file = [System.IO.Path]::GetFullPath((Join-Path $web $relative))
            if (-not $file.StartsWith($rootPath) -or -not (Test-Path $file -PathType Leaf)) {
                $file = Join-Path $web "index.html"
            }
            $bytes = [System.IO.File]::ReadAllBytes($file)
            $type = $types[[System.IO.Path]::GetExtension($file).ToLower()]
            if (-not $type) { $type = "application/octet-stream" }
            $response = $context.Response
            $response.ContentType = $type
            $response.Headers.Add("Content-Security-Policy", $csp)
            $response.Headers.Add("X-Content-Type-Options", "nosniff")
            $response.Headers.Add("Cache-Control", $(if ($file.EndsWith("index.html")) { "no-cache" } else { "public, max-age=31536000, immutable" }))
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } catch {
            $context.Response.StatusCode = 500
        } finally {
            $context.Response.Close()
        }
    }
} finally {
    $listener.Stop()
}
