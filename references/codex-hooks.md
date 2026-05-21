# Codex Hooks Reference

Use this file as the current Codex-specific adaptation layer. Keep generic hook design in `SKILL.md`; use this reference for Codex event names, config shape, and runtime gotchas.

## Enablement And Locations

- Codex hooks are controlled by `features.hooks` in config. `codex_hooks` may exist as an older alias; prefer writing `features.hooks`.
- Hooks can be defined in a `hooks.json` file next to an active config layer or inline in config.
- Common locations are user-level config and project-level `<repo>/.codex/hooks.json`.
- Project-level hooks only run when the project config layer is trusted.
- Multiple matching hooks are additive; do not design behavior that depends on one file replacing another.

## Handler Type

- Treat `type: "command"` as the only production-ready handler type unless the current Codex docs say otherwise.
- A command hook receives an event payload on stdin.
- The command should be deterministic and bounded by a timeout.

## Core Events

- `SessionStart`: inject startup or resume context.
- `UserPromptSubmit`: inspect or enrich a submitted prompt.
- `PreToolUse`: run before a tool call. Common matchers include `Bash`, `apply_patch`, and MCP tool names when supported by the current host.
- `PostToolUse`: run after a tool call for audit, formatting, or follow-up context.
- `PermissionRequest`: react when Codex asks for approval.
- `Stop`: run when Codex is about to stop; can ask the loop to continue when validation finds closeout drift.

## Output Semantics

- Context-style events can use stdout to add concise context back to the loop.
- Guard-style events should use structured output or exit behavior exactly as the host expects; do not invent a private protocol without a gateway.
- `Stop` stdout must be JSON. Include a continuation reason only when the handler truly needs the agent to keep working.
- Stderr is for diagnostics. Keep it short and never leak secrets.

## Config Shape

A minimal project hook config generally looks like this:

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "*",
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -File .codex/hooks/stop-validator.ps1",
            "timeout_ms": 5000
          }
        ]
      }
    ]
  }
}
```

## Gotchas

- Same-event command hooks may start concurrently. Do not rely on shared mutable state without locking.
- `PreToolUse` is useful for dynamic checks but is not a complete security boundary.
- Matchers reduce noisy hook execution. Prefer filtering by event and tool before adding complex script logic.
- Handler paths should be stable from the expected working directory. In project hooks, prefer repo-relative commands that are tested from the repo root.
- Always test the real host event, not just the handler script in isolation.
