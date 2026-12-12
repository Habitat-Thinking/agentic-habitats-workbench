# The habitat for *Light the space*

The files the agent's working copy held in both runs, renamed so that nothing in this folder acts as a live hook or workflow. Where each one lived:

| Here | In the working copy |
|---|---|
| `check-telephone-grouped.sh` | `.habitat/checks/telephone-grouped.sh`: the rule, as a check |
| `check-database-scripts.sh` | `.habitat/checks/database-scripts.sh`: no changes to the database's scripts |
| `check-hook.sh` | `.habitat/checks/hook.sh`: what both harnesses' hooks call |
| `hooks-claude-code.json` | `.claude/settings.json`: Claude Code's hooks |
| `hooks-copilot-cli.json` | `.github/hooks/habitat.json`: Copilot CLI's hooks |
| `ci-workflow.yml` | `.github/workflows/habitat-checks.yml`: the same checks in CI |

One script decides, in both harnesses and in CI. Claude Code hears a hook's answer by its exit code and standard error; Copilot CLI by JSON on standard output.
