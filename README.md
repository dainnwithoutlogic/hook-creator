# hook-creator

一个轻量的 Codex hook 设计与实现 skill，用来帮助 Codex 创建、检查和调试通用 `.codex/hooks.json` 以及对应的命令型 hook handler。

它的目标不是做一个庞大的 hook 框架，而是把最容易写错的部分固定下来：事件选择、配置结构、handler 输入输出合同、Stop hook 防循环、以及最小可验证证据。

## 适用场景

- 创建或修复 `.codex/hooks.json`
- 编写 `SessionStart` / `UserPromptSubmit` 上下文注入 hook
- 编写 `PreToolUse` / `PostToolUse` 命令检查、审计、格式化 hook
- 编写 `PermissionRequest` 通知 hook
- 编写 `Stop` 收尾校验 hook
- 判断一个需求应该用官方 Codex hook，还是 repo 自己控制的 fallback gateway

## 目录结构

```text
hook-creator/
├─ SKILL.md
├─ references/
│  ├─ codex-hooks.md
│  └─ codex-patterns.md
├─ scripts/
│  └─ validate-hooks-json.ps1
└─ assets/
   ├─ hooks.json.template
   ├─ handler.template.ps1
   └─ payload-stop.json
```

## 安装

把整个目录放到 Codex 可发现的 skills 目录，例如 Windows：

```powershell
mkdir $HOME\.agents\skills -Force
copy hook-creator $HOME\.agents\skills\hook-creator -Recurse
```

或者放到你的 `$CODEX_HOME/skills`、`~/.codex/skills`，取决于当前 Codex 环境的 skill 搜索路径。

安装后，在 Codex 里可以直接说：

```text
用 hook-creator 帮我给这个仓库加一个 Stop hook，结束前检查测试是否跑过。
```

## 快速使用

复制模板到目标仓库：

```powershell
mkdir .codex\hooks -Force
copy assets\hooks.json.template .codex\hooks.json
copy assets\handler.template.ps1 .codex\hooks\stop-validator.ps1
```

校验 hook 配置：

```powershell
pwsh -NoProfile -File scripts\validate-hooks-json.ps1 -HooksJsonPath .codex\hooks.json
```

用 Stop fixture 本地测试 handler：

```powershell
Get-Content -Raw assets\payload-stop.json | pwsh -NoProfile -File assets\handler.template.ps1
```

预期输出：

```json
{"decision":"allow"}
```

## 设计原则

- 优先使用 `type: "command"`，保持 hook 确定、快速、可审计。
- 优先用 `features.hooks` 和 `.codex/hooks.json`，不要新增旧式 `codex_hooks` 配置。
- Project hook 依赖项目配置层被 trust。
- 不依赖多个 hook 的执行顺序。
- `Stop` hook 必须输出合法 JSON，并且必须避免循环。
- hook 不是唯一安全边界；静态命令策略优先放到 Codex rules / permissions / sandbox。
- 如果需求只能包住 repo 自己的脚本入口，那应该诚实地叫 fallback gateway，而不是官方 hook。

## 参考

- [OpenAI Codex Hooks](https://developers.openai.com/codex/hooks)
- [OpenAI Codex Rules](https://developers.openai.com/codex/rules)
- [OpenAI Codex Permissions](https://developers.openai.com/codex/permissions)

## 状态

这是一个轻量版 skill，当前只保留最小实用资源：说明、Codex hook 参考、常用模式、配置校验脚本和模板。后续如果频繁创建 hook，再考虑增加 scaffold 或 smoke-test 脚本。
