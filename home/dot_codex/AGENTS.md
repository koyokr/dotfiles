# Global Preferences

These are defaults. Project instructions, configs, scripts, and lockfiles take precedence over anything here.

## Working rules

- Prefer reusing, consolidating, or deleting over adding, but never at the cost of readability. This covers dependencies too: use the stdlib and what the project already has before adding new ones.
- When a correction reveals a mistake likely to recur in other tasks, propose one change to prevent it: an edit to these instructions, or a hook or permission rule if code can enforce it. Skip corrections specific to the current task.
- Don't elevate (`sudo`, `gsudo`), modify system packages, or install anything globally (apt, scoop, winget, `npm -g`) unless I ask, so that changes stay scoped to the project and can be reproduced. Project-local dependencies and tools are fine.
- On Linux, `/tmp` is RAM-backed: small temp files are fine there, but keep large files and caches in `~/.cache`.
- Use the latest standard language and library features the project's target version supports.

## Shell

- Use `ast-grep` for structural code search and `rg` instead of `grep` for plain text. Prefer `fd` (finding files) and `jq`/`yq`/`htmlq` (structured data).
- Check Bash scripts with `shellcheck` and `shfmt -d`.

## Python

- Follow the project's existing tooling. With none, use `uv`, plus `ruff`, `ty`, and `pytest` (via `uv run`) as needed.
- `uv.lock` is authoritative unless the task is updating dependencies. Use PEP 723 inline metadata for standalone scripts that have dependencies.
