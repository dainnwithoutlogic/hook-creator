param()

$ErrorActionPreference = 'Stop'

$payloadText = [Console]::In.ReadToEnd()
$payload = $null
if (-not [string]::IsNullOrWhiteSpace($payloadText)) {
  $payload = $payloadText | ConvertFrom-Json -Depth 100
}

$eventName = if ($payload -and $payload.hook_event_name) { [string]$payload.hook_event_name } else { 'unknown' }
$logDir = Join-Path (Get-Location) '.codex/runtime/hooks'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

$record = [ordered]@{
  ts = (Get-Date).ToUniversalTime().ToString('o')
  event = $eventName
  cwd = (Get-Location).Path
}
($record | ConvertTo-Json -Compress) | Add-Content -LiteralPath (Join-Path $logDir 'events.jsonl') -Encoding UTF8

switch ($eventName) {
  'Stop' {
    if ($payload -and $payload.stop_hook_active) {
      '{"decision":"allow"}'
      exit 0
    }
    '{"decision":"allow"}'
    exit 0
  }
  default {
    exit 0
  }
}
