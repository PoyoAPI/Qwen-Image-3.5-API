Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")

Write-Host "Checking Node.js syntax"
Get-ChildItem -LiteralPath $Root -Recurse -Filter *.mjs -File | Where-Object { $_.FullName -notmatch "[\\/](node_modules|\.git)[\\/]" } | ForEach-Object {
  & node --check $_.FullName
  if ($LASTEXITCODE -ne 0) { throw "Node syntax failed: $($_.FullName)" }
}

Write-Host "Checking Node.js missing-key behavior"
$oldKey = $env:POYO_API_KEY
Remove-Item Env:\POYO_API_KEY -ErrorAction SilentlyContinue
try {
  $previousErrorAction = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $output = (& node (Join-Path $Root "node/index.mjs") 2>&1 | Out-String)
  $nodeExitCode = $LASTEXITCODE
  $ErrorActionPreference = $previousErrorAction
  if ($nodeExitCode -eq 0 -or $output -notmatch "POYO_API_KEY") { throw "Node example must fail safely without POYO_API_KEY" }
} finally {
  $ErrorActionPreference = "Stop"
  if ($null -ne $oldKey) { $env:POYO_API_KEY = $oldKey }
}

Write-Host "Checking request payloads"
$allowedSizes = @("1:1", "4:3", "3:4", "16:9", "9:16", "3:2", "2:3", "21:9", "auto")
$allowedFormats = @("png", "jpeg", "webp")
$allowedExpansionModes = @("agent", "direct")

Get-ChildItem -LiteralPath (Join-Path $Root "payloads") -Recurse -Filter *.json -File | ForEach-Object {
  $payload = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
  $in = $payload.input
  if ($payload.model -ne "qwen-image-3.5") { throw "Unexpected model in $($_.Name): $($payload.model)" }
  if (-not $in.prompt -or $in.prompt.Trim().Length -lt 1 -or $in.prompt.Trim().Length -gt 5000) { throw "prompt must be 1-5000 characters in $($_.Name)" }
  $props = $in.PSObject.Properties.Name
  $hasImages = $props -contains "image_urls"
  if ($hasImages -and (@($in.image_urls).Count -lt 1 -or @($in.image_urls).Count -gt 10)) { throw "image_urls needs 1-10 URLs in $($_.Name)" }
  if ($props -contains "size" -and $allowedSizes -cnotcontains $in.size) { throw "Unexpected size in $($_.Name): $($in.size)" }
  $resolution = if ($props -contains "resolution") { $in.resolution } else { "1K" }
  if (@("1K", "2K") -cnotcontains $resolution) { throw "Unexpected resolution in $($_.Name): $resolution" }
  if ($props -contains "n" -and ($in.n -lt 1 -or $in.n -gt 6)) { throw "n must be 1-6 in $($_.Name)" }
  $fmt = if ($props -contains "output_format") { $in.output_format } else { "png" }
  if ($allowedFormats -cnotcontains $fmt) { throw "Unexpected output_format in $($_.Name): $fmt" }
  $bg = if ($props -contains "background") { $in.background } else { "auto" }
  if (@("auto", "transparent") -cnotcontains $bg) { throw "Unexpected background in $($_.Name): $bg" }
  if ($bg -eq "transparent" -and @("png", "webp") -cnotcontains $fmt) { throw "transparent background needs png or webp in $($_.Name)" }
  $consistent = if ($props -contains "consistent_edit") { [bool]$in.consistent_edit } else { $false }
  if ($consistent -and -not $hasImages) { throw "consistent_edit requires image_urls in $($_.Name)" }
  if ($consistent -and $bg -eq "transparent") { throw "consistent_edit cannot be combined with transparent background in $($_.Name)" }
  if ($props -contains "prompt_expansion_mode" -and $allowedExpansionModes -cnotcontains $in.prompt_expansion_mode) { throw "Unexpected prompt_expansion_mode in $($_.Name)" }
  if ($props -contains "seed" -and ($in.seed -lt 0 -or $in.seed -gt 2147483647)) { throw "seed out of range in $($_.Name)" }
}

Write-Host "Checking Python example"
& python -m py_compile (Join-Path $Root "python/generate.py")
if ($LASTEXITCODE -ne 0) { throw "Python syntax failed" }
$oldKey = $env:POYO_API_KEY
Remove-Item Env:\POYO_API_KEY -ErrorAction SilentlyContinue
try {
  $ErrorActionPreference = "Continue"
  $output = (& python (Join-Path $Root "python/generate.py") 2>&1 | Out-String)
  $pythonExitCode = $LASTEXITCODE
  $ErrorActionPreference = "Stop"
  if ($pythonExitCode -eq 0 -or $output -notmatch "POYO_API_KEY") { throw "Python example must fail safely without POYO_API_KEY" }
} finally {
  $ErrorActionPreference = "Stop"
  if ($null -ne $oldKey) { $env:POYO_API_KEY = $oldKey }
}

Write-Host "Scanning for committed secrets"
$files = Get-ChildItem -LiteralPath $Root -Recurse -File | Where-Object { $_.FullName -notmatch "[\\/](node_modules|\.git)[\\/]" }
foreach ($file in $files) {
  $text = [IO.File]::ReadAllText($file.FullName)
  if ($text -match "poyo_[A-Za-z0-9_-]{20,}") { throw "Possible API key in $($file.FullName)" }
}

Write-Host "All checks passed."
exit 0
