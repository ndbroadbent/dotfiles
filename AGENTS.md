# Repository Guidelines

## Project Structure & Module Organization
- `setup/`: Mac bootstrap scripts (`setup.sh`, `mac_settings.sh`, `packages.sh`, `duti.sh`, `mas.sh`).
- `bashrc/main.sh`: the shell config (environment, PATH, mise, SCM Breeze and the alias/function modules in `bashrc/`, and a prompt that runs no programs). Keep the prompt free of forks: nothing may add to PROMPT_COMMAND or set a DEBUG trap. Unloaded old pieces (starship, direnv, bash-completion, auto-reload) are in `bashrc/disabled/`.
- `bin/`: Small utilities and helpers used interactively (e.g., `git-clean-branches`, `dropbox_backup`).
- `docs/`: Install script served at `dotfiles.ndbroadbent.com` (curl-to-install).
- Other: `starship.toml` (prompt), `.shellcheckrc`, `applescript/`, `karabiner-elements/`, `rails_shell/`.
- Checks: `ci.sh` (what CI runs), `lefthook.yml` (the same on staged files), `mise.toml` (their tools, pinned), `.betterleaks.toml` and `.betterleaksignore` (secret scanning's exceptions, each with its reason).

## Build, Test, and Development Commands
- Bootstrap locally: `./setup.sh` — installs tools, applies macOS defaults, sets Bash as shell, and opens key apps. Do not run with sudo.
- Run a single module: `bash setup/mac_settings.sh` or `bash setup/packages.sh`.
- Every check CI runs: `./ci.sh` (or one: `./ci.sh shellcheck`): actionlint, zizmor, ShellCheck (warnings and errors; `# shellcheck disable=SCxxxx # why` where a warning is wrong), typos, and Betterleaks over the whole history. `mise install && lefthook install` once per clone sets up the pre-commit hook, which runs them on staged files and fixes misspellings itself (`typos -w`).
- The repo is public, with GitHub secret scanning and push protection on: never commit a token, password or key. Local secrets live outside the repo (`~/.config/...`) or in gitignored files such as `.github-token`.
- Quick syntax check: `bash -n path/to/script.sh`.

## Coding Style & Naming Conventions
- Shell: target Bash, enable strictness (`set -eo pipefail`), prefer POSIX where easy.
- Indentation: 2 spaces; no tabs.
- Filenames: lowercase, hyphenated; executable scripts with `.sh` when run via `bash`.
- Env/paths: reference `"$DOTFILES_PATH"` and quote all variable expansions.
- Output: concise, actionable messages; avoid noisy `set -x` in committed code.

## Testing Guidelines
- Local verification: run target script in isolation first (e.g., `bash setup/duti.sh`).
- Linting is required for changes in `setup/`, `bashrc/`, or `bin/`.
- Manual smoke tests: open a new shell to ensure `bashrc/main.sh` loads without errors; verify expected tools on PATH and prompt shows correctly.
- Risky/macOS-defaults changes: test on a non-primary machine or VM snapshot.

## Commit & Pull Request Guidelines
- Commits: imperative, scoped messages (e.g., `setup: refine Homebrew casks`, `bashrc: fix prompt init`).
- PRs: include summary, rationale, affected scripts, manual test notes (commands run + observed results), and screenshots when UI settings change.
- Keep changes small and reversible; avoid committing machine-specific artifacts.

## Security & Configuration Tips
- Never run `setup.sh` as root; script enforces non-sudo.
- Prefer local clone for development over `curl | bash` from `docs/`.
- Avoid secrets in repo; use `direnv` and private env files instead.
