#!/usr/bin/env bash
# Everything CI checks (.github/workflows/ci.yml runs this). The pre-commit hook (lefthook.yml) runs the same
# checks on staged files. Tools and versions: mise.toml.
#   ./ci.sh             every check
#   ./ci.sh shellcheck  one of them: actionlint, zizmor, shellcheck, typos, betterleaks
set -euo pipefail
cd "$(dirname "$0")"

# Every tracked shell script: *.sh, or a bash/sh #! line
shell_scripts() {
  git ls-files | while IFS= read -r f; do
    [ -f "$f" ] || continue
    case "$f" in
      *.sh) echo "$f" ;;
      *) if head -n 1 "$f" | grep -qE '^#!.*[/ ](bash|sh)( |$)'; then echo "$f"; fi ;;
    esac
  done
}

check_actionlint() { actionlint; }
check_zizmor() { zizmor .github/workflows; }
# Errors only for now: the sourced bashrc modules still have warnings (SC2034, SC2155, SC2139 and others)
check_shellcheck() { shell_scripts | xargs shellcheck -x -S error; }
check_typos() { typos; }
# The whole history, so a secret committed and then removed still fails. Exceptions, with reasons:
# .betterleaks.toml and .betterleaksignore
check_betterleaks() { betterleaks git --redact --no-banner -c .betterleaks.toml .; }

checks=("${@:-actionlint zizmor shellcheck typos betterleaks}")
for check in ${checks[*]}; do
  echo "== $check"
  "check_$check"
done
echo "All checks passed"
