# Codex Hook Patterns

Use these patterns to choose a small implementation shape before writing scripts.

## Context Injection

Use for `SessionStart` or `UserPromptSubmit` when Codex needs short project context, warnings, or task state.

Good handler behavior:

- read only small, trusted files
- print concise context to stdout
- skip silently when context is missing

## Command Guard

Use for `PreToolUse` when a command needs dynamic checks that static rules cannot express.

Good handler behavior:

- parse the tool name and command input from stdin
- allow by default unless the policy clearly applies
- return a clear denial/escalation message only for matched risky actions
- log the decision without secrets

## Audit Or Formatter

Use for `PostToolUse` after shell or edit tools.

Good handler behavior:

- append JSONL audit evidence
- run only fast formatters or checks
- avoid mutating unrelated files
- report failures as concise follow-up context instead of hiding them

## Permission Notification

Use for `PermissionRequest` when a human or external system should be notified.

Good handler behavior:

- include cwd, requested tool, and short reason
- avoid including secrets from tool input
- write a local log even if network notification fails

## Stop Validator

Use for `Stop` when Codex should not finish until closeout drift is handled.

Good handler behavior:

- check `stop_hook_active` when present
- use a fingerprint or cooldown file to avoid repeated identical continuations
- output valid JSON to stdout
- only request continuation for actionable drift

## Fallback Gateway

Use a gateway when the official Codex event does not cover the path you need, but a repo-owned script or command wrapper does.

Good shape:

```text
real command -> gateway -> classifier -> policy -> log -> real implementation
```

State coverage honestly. A gateway covers only the paths that invoke it; it is not universal interception.

## Design Smells

- A script exists, but no host event invokes it.
- The hook cannot prove when it fired.
- The handler depends on hook execution order.
- The implementation reads or logs secrets unnecessarily.
- The docs call a gateway an official hook.
- The hook tries to enforce static command policy that belongs in Codex rules.
