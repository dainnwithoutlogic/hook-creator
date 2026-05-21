---
name: hook-creator
description: Design, implement, validate, and debug generic Codex hooks. Use when Codex needs to create or fix .codex/hooks.json, lifecycle hooks, SessionStart/UserPromptSubmit/PreToolUse/PostToolUse/PermissionRequest/Stop handlers, hook templates, hook smoke checks, policy or audit hooks, command guards, context injection, notifications, stop-time validators, or to distinguish official hooks from repo-owned fallback gateways.
---

# Hook Creator

Use this skill to build practical, host-triggered hooks for Codex. Keep the solution small: identify the lifecycle event, register a deterministic handler, define its input/output contract, and prove the event fired.

## Default Workflow

1. Identify the host-owned event: `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `PermissionRequest`, or `Stop`.
2. Choose the narrowest scope: user config, project `.codex/hooks.json`, plugin config, or a repo-owned fallback gateway.
3. Prefer `type: "command"` handlers. Treat prompt/agent-style hooks as unsupported unless the current host docs prove otherwise.
4. Define the handler contract before coding: stdin payload fields used, stdout meaning, stderr meaning, exit-code behavior, files written, and timeout.
5. Add filtering outside the handler when possible: event, matcher, and command/tool checks.
6. Leave runtime evidence: JSONL log, smoke output, or a host-visible continuation/feedback message.
7. Validate the config with `scripts/validate-hooks-json.ps1` before relying on it.

## Read These Only When Needed

- `references/codex-hooks.md`: official Codex hook facts, config shape, events, and gotchas.
- `references/codex-patterns.md`: reusable patterns for context injection, guards, audits, notifications, Stop validators, and fallback gateways.

## Bundled Resources

- `assets/hooks.json.template`: minimal project hook config template.
- `assets/handler.template.ps1`: PowerShell command-hook handler skeleton.
- `assets/payload-stop.json`: small Stop fixture for local handler tests.
- `scripts/validate-hooks-json.ps1`: static checker for common Codex hook config mistakes.

## Practical Rules

- Use `features.hooks`, not new `codex_hooks` entries. Treat `codex_hooks` as a deprecated compatibility alias.
- Project hooks require the project config layer to be trusted.
- Do not assume hook order. Multiple matching command hooks for the same event may run concurrently.
- Keep handlers fast, deterministic, and side-effect-light. Add explicit timeouts.
- Do not use hooks as the only safety boundary for dangerous commands. Combine them with Codex rules, permissions, sandboxing, and normal code review.
- For command permissions, prefer Codex rules when the policy is static. Use hooks for dynamic context, audit, notification, or validation.
- `Stop` handlers must avoid loops. Check `stop_hook_active` or write a fingerprint/cooldown before asking the agent to continue.
- A repo wrapper that runs before a command is a gateway, not a universal host hook. Use it when the official host event does not cover the path you need.

## Output Shape

When answering a hook task, provide:

- Hook model: host, event, handler type, scope.
- Trigger path: config file, matcher, command/tool conditions.
- Contract: stdin fields, stdout/stderr/JSON/exit behavior, side effects.
- Files changed: hook config, handler, references/templates/logs.
- Evidence: validation result, smoke result, or runtime log location.
- Coverage: what is covered, what is partial, what is intentionally not covered.

