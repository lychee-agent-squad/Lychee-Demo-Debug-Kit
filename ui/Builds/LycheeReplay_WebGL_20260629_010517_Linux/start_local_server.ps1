$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 9091
$url = "http://127.0.0.1:$port/litchi_delivery_replay/"
$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add("http://127.0.0.1:$port/")
$mime = @{
  '.html'='text/html; charset=utf-8'; '.js'='application/javascript'; '.css'='text/css';
  '.wasm'='application/wasm'; '.unityweb'='application/octet-stream'; '.data'='application/octet-stream';
  '.json'='application/json'; '.txt'='text/plain; charset=utf-8'; '.png'='image/png'; '.jpg'='image/jpeg';
  '.jpeg'='image/jpeg'; '.ico'='image/x-icon'; '.mp4'='video/mp4'; '.md'='text/plain; charset=utf-8'
}
function Send-Status($ctx, $code, $text) {
  $bytes = [Text.Encoding]::UTF8.GetBytes($text)
  $ctx.Response.StatusCode = $code
  $ctx.Response.ContentType = 'text/plain; charset=utf-8'
  $ctx.Response.ContentLength64 = $bytes.Length
  $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
  $ctx.Response.Close()
}
function Get-ContentType($full) {
  if ($full.EndsWith('.wasm.unityweb', [StringComparison]::OrdinalIgnoreCase)) { return 'application/wasm' }
  if ($full.EndsWith('.framework.js.unityweb', [StringComparison]::OrdinalIgnoreCase)) { return 'application/javascript' }
  if ($full.EndsWith('.data.unityweb', [StringComparison]::OrdinalIgnoreCase)) { return 'application/octet-stream' }
  $ext = [IO.Path]::GetExtension($full).ToLowerInvariant()
  if ($mime.ContainsKey($ext)) { return $mime[$ext] }
  return 'application/octet-stream'
}
try { $listener.Start() } catch {
  Write-Host "Failed to start http://127.0.0.1:$port/"
  Write-Host $_.Exception.Message
  Read-Host 'Press Enter to close'
  exit 1
}
Write-Host "Serving $root at http://127.0.0.1:$port/"
Write-Host "Opening $url"
Start-Process $url
try {
  while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $requestPath = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath)
    $prefix = '/litchi_delivery_replay'
    if ($requestPath -eq $prefix -or $requestPath -eq ($prefix + '/')) { $requestPath = '/' }
    elseif ($requestPath.StartsWith($prefix + '/', [StringComparison]::OrdinalIgnoreCase)) { $requestPath = $requestPath.Substring($prefix.Length) }
    $rootFull = [IO.Path]::GetFullPath($root)
    if ([string]::IsNullOrWhiteSpace($requestPath) -or $requestPath -eq '/') {
      $full = [IO.Path]::GetFullPath([IO.Path]::Combine($root, 'index.html'))
    } elseif ($requestPath.StartsWith('/data/', [StringComparison]::OrdinalIgnoreCase)) {
      $full = [IO.Path]::GetFullPath($requestPath)
    } else {
      $relative = $requestPath.TrimStart('/') -replace '/', [IO.Path]::DirectorySeparatorChar
      $full = [IO.Path]::GetFullPath([IO.Path]::Combine($root, $relative))
      if (-not $full.StartsWith($rootFull, [StringComparison]::OrdinalIgnoreCase)) { Send-Status $ctx 403 'Forbidden'; continue }
    }
    if (-not [IO.File]::Exists($full)) { Send-Status $ctx 404 'Not Found'; continue }
    $ctx.Response.StatusCode = 200
    $ctx.Response.ContentType = Get-ContentType $full
    if ($full.EndsWith('.unityweb', [StringComparison]::OrdinalIgnoreCase)) { $ctx.Response.Headers['Content-Encoding'] = 'gzip' }
    $ctx.Response.Headers['Cache-Control'] = 'no-store'
    $stream = [IO.File]::OpenRead($full)
    try {
      $ctx.Response.ContentLength64 = $stream.Length
      $buffer = New-Object byte[] 65536
      while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) { $ctx.Response.OutputStream.Write($buffer, 0, $read) }
    } finally {
      $stream.Dispose()
      $ctx.Response.Close()
    }
  }
} finally { $listener.Stop(); $listener.Close() }
