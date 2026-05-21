param(
  [Parameter(Mandatory=$true)]
  [string]$HooksJsonPath
)

$ErrorActionPreference = 'Stop'

$allowedEvents = @(
  'SessionStart',
  'UserPromptSubmit',
  'PreToolUse',
  'PostToolUse',
  'PermissionRequest',
  'Stop'
)

$warnings = New-Object System.Collections.Generic.List[string]
$errors = New-Object System.Collections.Generic.List[string]

function Add-Warn([string]$Message) { [void]$warnings.Add($Message) }
function Add-Err([string]$Message) { [void]$errors.Add($Message) }

if (-not (Test-Path -LiteralPath $HooksJsonPath)) {
  Add-Err "hooks.json not found: $HooksJsonPath"
} else {
  try {
    $raw = Get-Content -Raw -LiteralPath $HooksJsonPath
    $doc = $raw | ConvertFrom-Json -Depth 100
  } catch {
    Add-Err "invalid JSON: $($_.Exception.Message)"
  }
}

if ($errors.Count -eq 0) {
  $props = @($doc.PSObject.Properties.Name)

  if ($props -contains 'codex_hooks') {
    Add-Warn "uses codex_hooks; prefer features.hooks / hooks.json with top-level hooks"
  }

  if ($props -notcontains 'hooks') {
    Add-Err "missing top-level 'hooks' object"
  } else {
    $eventProps = @($doc.hooks.PSObject.Properties)
    if ($eventProps.Count -eq 0) {
      Add-Warn "top-level hooks object is empty"
    }

    foreach ($eventProp in $eventProps) {
      $eventName = [string]$eventProp.Name
      if ($allowedEvents -notcontains $eventName) {
        Add-Err "unknown hook event '$eventName'"
        continue
      }

      $groups = @($eventProp.Value)
      if ($null -eq $eventProp.Value) {
        Add-Err "event '$eventName' has null value"
        continue
      }
      if ($eventProp.Value -isnot [System.Array]) {
        Add-Warn "event '$eventName' should be an array of matcher groups"
      }

      foreach ($group in $groups) {
        $groupProps = @($group.PSObject.Properties.Name)
        if ($groupProps -notcontains 'hooks') {
          Add-Err "event '$eventName' group missing hooks array"
          continue
        }
        if ($groupProps -notcontains 'matcher') {
          Add-Warn "event '$eventName' group has no matcher; confirm this is intentional"
        }

        $handlers = @($group.hooks)
        if ($null -eq $group.hooks -or $handlers.Count -eq 0) {
          Add-Err "event '$eventName' group has empty hooks array"
          continue
        }

        foreach ($handler in $handlers) {
          $handlerProps = @($handler.PSObject.Properties.Name)
          $type = if ($handlerProps -contains 'type') { [string]$handler.type } else { '' }
          if ([string]::IsNullOrWhiteSpace($type)) {
            Add-Err "event '$eventName' handler missing type"
          } elseif ($type -ne 'command') {
            Add-Warn "event '$eventName' handler type '$type' may be parsed but not executed by current Codex; prefer command"
          }

          if ($type -eq 'command' -and $handlerProps -notcontains 'command') {
            Add-Err "event '$eventName' command handler missing command"
          }
          if ($handlerProps -contains 'command' -and [string]::IsNullOrWhiteSpace([string]$handler.command)) {
            Add-Err "event '$eventName' command handler has empty command"
          }
          if ($handlerProps -notcontains 'timeout_ms') {
            Add-Warn "event '$eventName' handler has no timeout_ms"
          } elseif ([int64]$handler.timeout_ms -le 0) {
            Add-Err "event '$eventName' handler timeout_ms must be positive"
          }
          if ($eventName -eq 'Stop' -and $type -eq 'command') {
            Add-Warn "Stop handlers must write valid JSON to stdout and avoid loops with stop_hook_active or a cooldown"
          }
        }
      }
    }
  }
}

$result = [ordered]@{
  ok = ($errors.Count -eq 0)
  errors = @($errors)
  warnings = @($warnings)
}

$result | ConvertTo-Json -Depth 10
if ($errors.Count -gt 0) { exit 1 }
exit 0
